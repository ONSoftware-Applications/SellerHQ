import Stripe from 'npm:stripe@22'
import { createClient } from 'npm:@supabase/supabase-js@2'

// Stripe is the source of truth for subscriptions. Every subscription event
// re-reads the subscription from Stripe before writing, so out-of-order or
// duplicate deliveries always converge on Stripe's current state.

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

function asString(value: unknown): string | null {
  return typeof value === 'string' && value.length > 0 ? value : null
}

function idOf(value: unknown): string | null {
  if (typeof value === 'string') return asString(value)
  if (value && typeof value === 'object' && 'id' in value) {
    return asString((value as { id: unknown }).id)
  }
  return null
}

// Newer Stripe API versions moved the billing period onto subscription items.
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

// Newer Stripe API versions moved an invoice's subscription under `parent`.
function invoiceSubscriptionId(invoice: Stripe.Invoice): string | null {
  const parent = (invoice as unknown as {
    parent?: { subscription_details?: { subscription?: unknown } }
  }).parent
  return (
    idOf(parent?.subscription_details?.subscription) ??
    idOf((invoice as unknown as { subscription?: unknown }).subscription)
  )
}

async function isDuplicateEvent(supabase: Admin, eventId: string) {
  const { data, error } = await supabase
    .from('stripe_events')
    .select('id')
    .eq('id', eventId)
    .maybeSingle()
  if (error) throw new Error(`stripe_events select failed: ${error.message}`)
  return data !== null
}

async function recordEvent(supabase: Admin, eventId: string, type: string) {
  const { error } = await supabase
    .from('stripe_events')
    .insert({ id: eventId, type })
  // A concurrent delivery may have recorded it first; that is fine.
  if (error && error.code !== '23505') {
    throw new Error(`stripe_events insert failed: ${error.message}`)
  }
}

async function writeSubscription(
  supabase: Admin,
  subscription: Stripe.Subscription,
) {
  const userId = asString(subscription.metadata?.user_id)
  if (!userId) {
    console.warn('Subscription has no user_id metadata:', subscription.id)
    return
  }

  const patch: Record<string, unknown> = {
    user_id: userId,
    stripe_subscription_id: subscription.id,
    stripe_customer_id: idOf(subscription.customer),
    status: subscription.status,
    current_period_end: periodEnd(subscription),
    cancel_at_period_end: subscription.cancel_at_period_end,
    updated_at: new Date().toISOString(),
  }
  const plan = asString(subscription.metadata?.plan)
  if (plan) patch.plan = plan
  const billing = asString(subscription.metadata?.billing)
  if (billing) patch.billing = billing
  const businessId = asString(subscription.metadata?.business_id)
  if (businessId) patch.business_id = businessId

  // Never let an older subscription overwrite a newer active one.
  const { data: existing } = await supabase
    .from('subscriptions')
    .select('stripe_subscription_id, status')
    .eq('user_id', userId)
    .maybeSingle()
  const activeStatuses = ['active', 'trialing', 'past_due']
  if (
    existing &&
    existing.stripe_subscription_id &&
    existing.stripe_subscription_id !== subscription.id &&
    activeStatuses.includes(existing.status ?? '') &&
    !activeStatuses.includes(subscription.status)
  ) {
    return
  }

  const { error } = await supabase
    .from('subscriptions')
    .upsert(patch, { onConflict: 'user_id' })
  if (error) throw new Error(`subscriptions upsert failed: ${error.message}`)
}

Deno.serve(async (request: Request) => {
  const stripeKey = Deno.env.get('STRIPE_SECRET_KEY')
  const webhookSecret = Deno.env.get('STRIPE_WEBHOOK_SECRET')
  if (!stripeKey || !webhookSecret) {
    return new Response('Stripe is not configured', { status: 500 })
  }

  const signature = request.headers.get('stripe-signature')
  if (!signature) {
    return new Response('Missing stripe-signature header', { status: 400 })
  }

  const rawBody = await request.text()
  const stripe = new Stripe(stripeKey)

  let event: Stripe.Event
  try {
    event = await stripe.webhooks.constructEventAsync(
      rawBody,
      signature,
      webhookSecret,
    )
  } catch (err) {
    console.error('Webhook signature verification failed:', err)
    return new Response('Invalid signature', { status: 400 })
  }

  const supabase = createAdminClient()

  try {
    if (await isDuplicateEvent(supabase, event.id)) {
      return Response.json({ received: true, duplicate: true })
    }

    let subscriptionId: string | null = null
    switch (event.type) {
      case 'checkout.session.completed':
        subscriptionId = idOf(
          (event.data.object as Stripe.Checkout.Session).subscription,
        )
        break
      case 'customer.subscription.created':
      case 'customer.subscription.updated':
      case 'customer.subscription.deleted':
        subscriptionId = (event.data.object as Stripe.Subscription).id
        break
      case 'invoice.payment_failed':
      case 'invoice.paid':
        subscriptionId = invoiceSubscriptionId(
          event.data.object as Stripe.Invoice,
        )
        break
      default:
        break
    }

    if (subscriptionId) {
      const subscription = await stripe.subscriptions.retrieve(subscriptionId)
      await writeSubscription(supabase, subscription)
    }

    await recordEvent(supabase, event.id, event.type)
  } catch (err) {
    console.error('Webhook handling error:', event.type, event.id, err)
    return new Response(JSON.stringify({ error: 'Webhook handling failed' }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    })
  }

  return Response.json({ received: true })
})
