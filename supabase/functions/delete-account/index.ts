import Stripe from 'npm:stripe@22'
import { createClient } from 'npm:@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers':
    'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, GET, OPTIONS',
}

const CANCELLABLE = new Set(['active', 'trialing', 'past_due', 'unpaid', 'incomplete'])

function jsonResponse(data: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'Content-Type': 'application/json', ...corsHeaders },
  })
}

function createAdminClient() {
  const url = Deno.env.get('SUPABASE_URL')
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')
  if (!url || !serviceRoleKey) {
    throw new Error('Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY')
  }
  return createClient(url, serviceRoleKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  })
}

type Admin = ReturnType<typeof createAdminClient>

// Removes every file under a folder, including nested folders.
async function removeFolder(admin: Admin, bucket: string, folder: string) {
  const files: string[] = []
  const queue = [folder]
  try {
    while (queue.length > 0) {
      const current = queue.shift() as string
      for (let offset = 0; ; offset += 1000) {
        const { data, error } = await admin.storage
          .from(bucket)
          .list(current, { limit: 1000, offset })
        if (error || !data || data.length === 0) break
        for (const entry of data) {
          const path = `${current}/${entry.name}`
          if (entry.id) files.push(path)
          else queue.push(path)
        }
        if (data.length < 1000) break
      }
    }
    for (let i = 0; i < files.length; i += 100) {
      await admin.storage.from(bucket).remove(files.slice(i, i + 100))
    }
  } catch (err) {
    console.error(`Storage cleanup failed for ${bucket}/${folder}:`, err)
  }
}

// Cancels every live subscription on every Stripe customer tied to this user:
// the customer on record plus any customer created with the same email.
async function cancelStripeSubscriptions(
  admin: Admin,
  userId: string,
  email: string | undefined,
) {
  const stripeKey = Deno.env.get('STRIPE_SECRET_KEY')
  if (!stripeKey) return
  const stripe = new Stripe(stripeKey)

  const customerIds = new Set<string>()
  const { data: row } = await admin
    .from('subscriptions')
    .select('stripe_customer_id')
    .eq('user_id', userId)
    .maybeSingle()
  if (row?.stripe_customer_id) customerIds.add(row.stripe_customer_id)
  if (email) {
    const found = await stripe.customers.list({ email, limit: 100 })
    for (const customer of found.data) customerIds.add(customer.id)
  }

  for (const customer of customerIds) {
    const subs = await stripe.subscriptions.list({ customer, status: 'all', limit: 100 })
    for (const sub of subs.data) {
      if (sub.metadata?.user_id && sub.metadata.user_id !== userId) continue
      if (CANCELLABLE.has(sub.status)) {
        await stripe.subscriptions.cancel(sub.id)
      }
    }
  }
}

Deno.serve(async (request: Request) => {
  if (request.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const admin = createAdminClient()
    const token = (request.headers.get('Authorization') ?? '').replace(
      /^Bearer\s+/i,
      '',
    )
    const { data: auth } = token
      ? await admin.auth.getUser(token)
      : { data: { user: null } }
    const user = auth.user
    if (!user) return jsonResponse({ error: 'Unauthorized' }, 401)
    const userId = user.id

    // Stop billing first. If Stripe can't be reached, stop here rather than
    // delete an account that would carry on being charged.
    try {
      await cancelStripeSubscriptions(admin, userId, user.email)
    } catch (err) {
      console.error('Failed to cancel Stripe subscriptions:', err)
      return jsonResponse(
        { error: 'Could not cancel your subscription. Please try again or contact support.' },
        502,
      )
    }

    const { data: owned } = await admin
      .from('businesses')
      .select('id')
      .eq('owner_id', userId)
    const businessIds = (owned ?? []).map((business) => business.id as string)

    for (const id of businessIds) {
      await removeFolder(admin, 'product-photos', id)
      await removeFolder(admin, 'business-assets', id)
    }
    await removeFolder(admin, 'receipts', userId)

    // Owned businesses cascade to their products, sales, expenses, members,
    // events and audit logs.
    if (businessIds.length > 0) {
      const { error } = await admin.from('businesses').delete().eq('owner_id', userId)
      if (error) {
        console.error('Failed to delete businesses:', error)
        return jsonResponse({ error: 'Could not delete your businesses' }, 500)
      }
    }

    const { error: memberError } = await admin
      .from('business_members')
      .delete()
      .eq('user_id', userId)
    if (memberError) {
      console.error('Failed to delete memberships:', memberError)
      return jsonResponse({ error: 'Could not remove your team memberships' }, 500)
    }

    // Settings and subscription rows cascade; audit entries in other people's
    // businesses are kept with the user blanked.
    const { error: userError } = await admin.auth.admin.deleteUser(userId)
    if (userError) {
      console.error('Failed to delete user:', userError)
      return jsonResponse({ error: 'Could not delete your account' }, 500)
    }

    return jsonResponse({ deleted: true })
  } catch (err) {
    console.error('delete-account error:', err)
    return jsonResponse({ error: 'Could not delete your account' }, 500)
  }
})
