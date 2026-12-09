import Stripe from 'npm:stripe@22'
import { createClient } from 'npm:@supabase/supabase-js@2'

// Reconciles the caller's subscription row with Stripe. Writes inactive states
// too, so a cancelled subscription can never keep granting a paid plan.

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers':
    'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, GET, OPTIONS',
}

const ACTIVE = new Set(['active', 'trialing', 'past_due'])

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

function periodEnd(subscription: Stripe.Subscription): string | null {
  const item = subscription.items?.data?.[0] as
    | (Stripe.SubscriptionItem & { current_period_end?: number })
    | undefined
  const seconds =
    item?.current_period_end ??
    (subscription as unknown as { current_period_end?: number })
      .current_period_end
  return typeof seconds === 'number'
    ? new Date(seconds * 1000).toISOString()
    : null
}

Deno.serve(async (request: Request) => {
  if (request.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  const stripeKey = Deno.env.get('STRIPE_SECRET_KEY')
  if (!stripeKey) {
    return jsonResponse({ error: 'Billing is not configured' }, 500)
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

    const body = await request.json().catch(() => ({}))
    const businessId =
      typeof body?.businessId === 'string' && body.businessId.length > 0
        ? body.businessId
        : null

    if (businessId) {
      const { data: member } = await admin
        .from('business_members')
        .select('user_id')
        .eq('business_id', businessId)
        .eq('user_id', user.id)
        .eq('status', 'active')
        .maybeSingle()
      if (!member) {
        return jsonResponse(
          { error: 'You are not a member of this business' },
          403,
        )
      }
    }

    const { data: row } = await admin
      .from('subscriptions')
      .select('*')
      .eq('user_id', user.id)
      .maybeSingle()

    // Candidate customers: the one on record first, then any with this email.
    const stripe = new Stripe(stripeKey)
    const customerIds = new Set<string>()
    if (row?.stripe_customer_id) customerIds.add(row.stripe_customer_id)
    if (user.email) {
      const found = await stripe.customers.list({ email: user.email, limit: 20 })
      for (const customer of found.data) customerIds.add(customer.id)
    }

    let active: Stripe.Subscription | null = null
    let latest: Stripe.Subscription | null = null
    for (const customer of customerIds) {
      const subs = await stripe.subscriptions.list({
        customer,
        status: 'all',
        limit: 20,
      })
      for (const sub of subs.data) {
        // Only subscriptions this SellerHQ account created.
        if (sub.metadata?.user_id && sub.metadata.user_id !== user.id) continue
        if (!latest || sub.created > latest.created) latest = sub
        if (ACTIVE.has(sub.status) && (!active || sub.created > active.created)) {
          active = sub
        }
      }
    }

    const subscription = active ?? latest
    if (!subscription) {
      if (row && ACTIVE.has(row.status ?? '')) {
        await admin
          .from('subscriptions')
          .update({ status: 'canceled', updated_at: new Date().toISOString() })
          .eq('user_id', user.id)
      }
      return jsonResponse({ plan: 'basic', billing: 'monthly', status: 'none' })
    }

    const isActive = ACTIVE.has(subscription.status)
    const plan = (subscription.metadata?.plan as string | undefined) ?? 'basic'
    const billing =
      (subscription.metadata?.billing as string | undefined) ?? 'monthly'

    const patch: Record<string, unknown> = {
      user_id: user.id,
      plan,
      billing,
      stripe_customer_id:
        typeof subscription.customer === 'string'
          ? subscription.customer
          : subscription.customer.id,
      stripe_subscription_id: subscription.id,
      status: subscription.status,
      current_period_end: periodEnd(subscription),
      cancel_at_period_end: subscription.cancel_at_period_end,
      updated_at: new Date().toISOString(),
    }
    const metadataBusiness = subscription.metadata?.business_id
    if (metadataBusiness) patch.business_id = metadataBusiness
    else if (businessId && !row?.business_id) patch.business_id = businessId

    const { error } = await admin
      .from('subscriptions')
      .upsert(patch, { onConflict: 'user_id' })
    if (error) {
      console.error('sync-subscription upsert failed:', error)
      return jsonResponse({ error: 'Could not update subscription' }, 500)
    }

    return isActive
      ? jsonResponse({ plan, billing, status: subscription.status })
      : jsonResponse({ plan: 'basic', billing: 'monthly', status: subscription.status })
  } catch (err) {
    console.error('sync-subscription error:', err)
    return jsonResponse({ error: 'Could not check subscription' }, 500)
  }
})
