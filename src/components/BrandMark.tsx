type BrandMarkProps = {
  size?: 'sm' | 'md' | 'lg'
  showWordmark?: boolean
  className?: string
  /** "dark" for navy backgrounds (sidebar, sign-in showcase), "light" for white cards. */
  tone?: 'dark' | 'light'
}

const AMBER = '#FCA311'
const NAVY = '#14213D'

/** The SellerHQ "stock box" mark, drawn inline so it stays sharp and its pixels can animate. */
export function SellerHQMark({ tone = 'dark' }: { tone?: 'dark' | 'light' }) {
  const box = tone === 'dark' ? '#FFFFFF' : NAVY
  return (
    <svg className="brand-mark-svg" viewBox="0 0 104 96" aria-hidden="true" focusable="false">
      <polygon points="12,46 52,46 40,26 2,32" fill={box} opacity=".72" />
      <polygon points="52,46 92,46 102,32 64,26" fill={box} opacity=".72" />
      <rect x="12" y="46" width="80" height="50" rx="5" fill={box} />
      <rect x="22" y="64" width="26" height="16" rx="2" fill={AMBER} />
      <rect className="brand-mark-px" x="47" y="11" width="11" height="11" fill={AMBER} />
      <rect className="brand-mark-px" x="62" y="0" width="7" height="7" fill={AMBER} />
    </svg>
  )
}

function BrandMark({
  size = 'md',
  showWordmark = true,
  className = '',
  tone = 'dark',
}: BrandMarkProps) {
  return (
    <div
      className={`brand-mark ${size} brand-mark--${tone} ${className}`.trim()}
      role="img"
      aria-label="SellerHQ"
    >
      <div className="brand-mark-icon" aria-hidden="true">
        <SellerHQMark tone={tone} />
      </div>

      {showWordmark && (
        <span className="brand-mark-wordmark" aria-hidden="true">
          Seller<span className="brand-mark-hq">HQ</span>
        </span>
      )}
    </div>
  )
}

export default BrandMark
