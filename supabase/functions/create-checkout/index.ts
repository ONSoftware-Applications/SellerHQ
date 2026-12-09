import Stripe from 'npm:stripe@22'
import { createClient } from 'npm:@supabase/supabase-js@2'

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

// Server-side allowlist: the browser chooses a plan and billing cycle only;
// the price is always resolved here. Must match src/lib/plans.ts.
// Annual prices charge 11 months for 12 (one month free).
const PRICE_ALLOWLIST: Record<string, Record<string, string>> = {
  growing: {
    monthly: 'price_1Tycu8LZEvUFW978bKkCw0RA',
    annual: 'price_1Ukg0kLZEvUFW978PCq504Vd',
  },
  pro: {
    monthly: 'price_1TycuoLZEvUFW978trVrtQku',
    annual: 'price_1Ukg0kLZEvUFW9784ormOLQ9',
  },
  business: {
    monthly: 'price_1TycvULZEvUFW9784K3Yl4X6',
    annual: 'price_1Ukg0lLZEvUFW978fcrRxogJ',
  },
}

// Founding member offer: 20% off monthly plans for the first 25 members.
// The Stripe coupon's max_redemptions enforces the 25 limit.
const FOUNDING_COUPON_ID = Deno.env.get('FOUNDING_COUPON_ID') ?? 'FOUNDING20'

async function foundingDiscount(stripe: Stripe, billing: string, subscribedBefore: boolean) {
  // Monthly plans only, and only for a first subscription (not a resubscribe).
  if (billing !== 'monthly' || subscribedBefore) return null
  try {
    const coupon = await stripe.coupons.retrieve(FOUNDING_COUPON_ID)
    const max = coupon.max_redemptions ?? Infinity
    if (!coupon.valid || coupon.times_redeemed >= max) return null
    return [{ coupon: coupon.id }]
  } catch (err) {
    console.error('founding coupon lookup failed:', err)
    return null
  }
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
    const plan = body?.plan as string | undefined
    const billing = body?.billing as string | undefined
    const businessId = body?.businessId as string | undefined

    const priceId = PRICE_ALLOWLIST[plan ?? '']?.[billing ?? '']
    if (!priceId) {
      return jsonResponse({ error: 'Invalid plan or billing cycle' }, 400)
    }

    if (typeof businessId !== 'string' || businessId.length === 0) {
      return jsonResponse({ error: 'A business is required to subscribe' }, 400)
    }

    const { data: member } = await admin
      .from('business_members')
      .select('role')
      .eq('business_id', businessId)
      .eq('user_id', user.id)
      .eq('status', 'active')
      .maybeSingle()
    if (!member) {
      return jsonResponse({ error: 'You are not a member of this business' }, 403)
    }
    if (member.role !== 'owner' && member.role !== 'admin') {
      return jsonResponse(
        { error: 'Only the business owner or an admin can manage the subscription' },
        403,
      )
    }

    const { data: existing } = await admin
      .from('subscriptions')
      .select('status, stripe_customer_id, stripe_subscription_id')
      .eq('user_id', user.id)
      .maybeSingle()

    // One subscription per account: plan changes go through the billing portal.
    if (existing && ACTIVE.has(existing.status ?? '')) {
      return jsonResponse(
        {
          error:
            'You already have an active subscription. Use Manage billing to change plan.',
          code: 'already_subscribed',
        },
        409,
      )
    }

    const stripe = new Stripe(stripeKey)
    const origin = canonicalAppUrl()
    const discounts = await foundingDiscount(
      stripe,
      billing ?? '',
      Boolean(existing?.stripe_subscription_id),
    )
    const metadata = {
      user_id: user.id,
      business_id: businessId,
      plan,
      billing,
      ...(discounts ? { founding_member: 'true' } : {}),
    }

    const session = await stripe.checkout.sessions.create({
      mode: 'subscription',
      // Reuse the customer we already have, so repeat checkouts don't create
      // duplicate Stripe customers.
      ...(existing?.stripe_customer_id
        ? { customer: existing.stripe_customer_id }
        : { customer_email: user.email ?? undefined }),
      line_items: [{ price: priceId, quantity: 1 }],
      // Stripe allows either an applied discount or a promo-code box, not both.
      ...(discounts ? { discounts } : { allow_promotion_codes: true }),
      success_url: `${origin}/settings?view=billing&success=true`,
      cancel_url: `${origin}/settings?view=billing&cancelled=true`,
      client_reference_id: user.id,
      metadata,
      subscription_data: { metadata },
    })

    if (!session.url) {
      return jsonResponse({ error: 'Could not create checkout session' }, 500)
    }
    return jsonResponse({ url: session.url })
  } catch (err) {
    console.error('create-checkout error:', err)
    return jsonResponse({ error: 'Could not start checkout' }, 500)
  }
})
