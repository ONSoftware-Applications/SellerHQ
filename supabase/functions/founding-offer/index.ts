// Public, read-only status of the founding member offer (spots left).
// No user data; safe to call without a signed-in user.
import Stripe from 'npm:stripe@22'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'GET, OPTIONS',
}

const FOUNDING_COUPON_ID = Deno.env.get('FOUNDING_COUPON_ID') ?? 'FOUNDING20'

function json(data: Record<string, unknown>, status = 200, cacheSeconds = 60): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      'Content-Type': 'application/json',
      'Cache-Control': `public, max-age=${cacheSeconds}`,
      ...corsHeaders,
    },
  })
}

Deno.serve(async (request: Request) => {
  if (request.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders })

  const inactive = { active: false, remaining: 0, total: 25, percentOff: 20 }
  const stripeKey = Deno.env.get('STRIPE_SECRET_KEY')
  if (!stripeKey) return json(inactive, 200, 30)

  try {
    const stripe = new Stripe(stripeKey)
    const coupon = await stripe.coupons.retrieve(FOUNDING_COUPON_ID)
    const total = coupon.max_redemptions ?? 25
    const remaining = Math.max(0, total - coupon.times_redeemed)
    return json({
      active: coupon.valid && remaining > 0,
      remaining,
      total,
      percentOff: coupon.percent_off ?? 20,
    })
  } catch (err) {
    console.error('founding-offer error:', err)
    return json(inactive, 200, 30)
  }
})
