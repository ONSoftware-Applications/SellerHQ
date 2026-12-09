import Stripe from 'npm:stripe@22'
import { createClient } from 'npm:@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers':
    'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, GET, OPTIONS',
}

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

function canonicalAppUrl(): string {
  const url = Deno.env.get('APP_URL')
  if (!url) throw new Error('APP_URL is not configured')
  return url.replace(/\/+$/, '')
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

    let customerId: string | null = null

    // A business's subscription can be managed by its owner or an admin.
    if (businessId) {
      const { data: member } = await admin
        .from('business_members')
        .select('role')
        .eq('business_id', businessId)
        .eq('user_id', user.id)
        .eq('status', 'active')
        .maybeSingle()
      if (member && (member.role === 'owner' || member.role === 'admin')) {
        const { data } = await admin
          .from('subscriptions')
          .select('stripe_customer_id')
          .eq('business_id', businessId)
          .maybeSingle()
        customerId = data?.stripe_customer_id ?? null
      }
    }

    if (!customerId) {
      const { data } = await admin
        .from('subscriptions')
        .select('stripe_customer_id')
        .eq('user_id', user.id)
        .maybeSingle()
      customerId = data?.stripe_customer_id ?? null
    }

    if (!customerId) {
      return jsonResponse({ error: 'No billing customer found for this account' }, 400)
    }

    const stripe = new Stripe(stripeKey)
    const session = await stripe.billingPortal.sessions.create({
      customer: customerId,
      return_url: `${canonicalAppUrl()}/settings?view=billing`,
    })

    return jsonResponse({ url: session.url })
  } catch (err) {
    console.error('billing-portal error:', err)
    return jsonResponse({ error: 'Could not open billing portal' }, 500)
  }
})
