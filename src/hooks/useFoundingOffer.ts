import { useEffect, useState } from 'react'
import { supabase } from '../lib/supabase'

export type FoundingOfferStatus = {
  active: boolean
  remaining: number
  total: number
  percentOff: number
}

/** Live status of the founding member offer (spots left). Null until loaded or if unavailable. */
export function useFoundingOffer(): FoundingOfferStatus | null {
  const [status, setStatus] = useState<FoundingOfferStatus | null>(null)

  useEffect(() => {
    let cancelled = false
    supabase.functions
      .invoke<FoundingOfferStatus>('founding-offer', { method: 'GET' })
      .then(({ data, error }) => {
        if (!cancelled && !error && data && typeof data.active === 'boolean') setStatus(data)
      })
      .catch(() => {
        // Offer status is a nice-to-have; checkout still applies it server-side.
      })
    return () => {
      cancelled = true
    }
  }, [])

  return status
}
