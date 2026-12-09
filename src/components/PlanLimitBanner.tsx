import { Link } from 'react-router-dom'
import { useFoundingOffer } from '../hooks/useFoundingOffer'
import { getPlan, type PlanId } from '../lib/plans'

const WARN_AT = 0.8

/**
 * Friendly upgrade prompt shown as a plan's product limit approaches and when it is reached.
 * Renders nothing on unlimited plans or while well under the limit.
 */
export default function PlanLimitBanner({
  plan,
  used,
  limit,
}: {
  plan: PlanId
  used: number
  limit: number
}) {
  const founding = useFoundingOffer()
  if (limit === Infinity || used < Math.floor(limit * WARN_AT)) return null

  const atLimit = used >= limit
  const planName = getPlan(plan).name
  const nextPlan = plan === 'basic' ? 'Growing' : plan === 'growing' ? 'Pro' : 'Business'
  const showFounding = founding?.active && founding.remaining > 0

  return (
    <div className={`plan-limit-banner ${atLimit ? 'at-limit' : ''}`} role="status">
      <div className="plan-limit-banner__text">
        <strong>
          {atLimit
            ? `You've filled all ${limit} product slots on ${planName}.`
            : `You've used ${used} of ${limit} products on ${planName}.`}
        </strong>
        <span>
          {atLimit
            ? `Your existing products and sales are safe. Upgrade to ${nextPlan} to keep adding stock.`
            : `Upgrade to ${nextPlan} before you run out of room.`}
          {showFounding &&
            ` Founding members get ${founding.percentOff}% off monthly plans for as long as they stay subscribed (${founding.remaining} of ${founding.total} spots left).`}
        </span>
      </div>
      <Link className="primary-button" to="/settings?view=billing">
        See plans
      </Link>
    </div>
  )
}
