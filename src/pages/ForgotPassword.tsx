import { useState } from 'react'
import { Link, useLocation } from 'react-router-dom'

import AuthShell from '../components/AuthShell'
import { useAuth } from '../hooks/useAuth'

function ForgotPassword() {
  const location = useLocation()
  const { requestPasswordReset } = useAuth()

  const [email, setEmail] = useState(
    (location.state as { email?: string } | null)?.email ?? '',
  )
  const [error, setError] = useState('')
  const [loading, setLoading] = useState(false)
  const [sent, setSent] = useState(false)

  async function handleSubmit(event: React.FormEvent) {
    event.preventDefault()
    setError('')
    setLoading(true)

    const { error } = await requestPasswordReset(email.trim())
    setLoading(false)

    // Supabase answers the same way whether or not an account exists, so an
    // error here is a real failure (bad address, rate limit, outage).
    if (error) {
      setError(
        (error as { status?: number }).status === 429
          ? 'Too many reset requests. Please wait a few minutes and try again.'
          : error.message || 'We couldn’t send the reset email. Please try again.',
      )
      return
    }

    setSent(true)
  }

  if (sent) {
    return (
      <AuthShell
        eyebrow="Password reset"
        title="Check your email"
        subtitle={`If an account exists for ${email.trim()}, we’ve sent a link to reset your password. It expires in an hour.`}
      >
        <div className="auth-v2-success">
          Can’t see it? Check your spam folder, or wait a minute and try again.
        </div>

        <div className="auth-v2-footer">
          <Link to="/login">Back to sign in</Link>
        </div>
      </AuthShell>
    )
  }

  return (
    <AuthShell
      eyebrow="Password reset"
      title="Forgot your password?"
      subtitle="Enter the email you sign in with and we’ll send you a link to choose a new one."
    >
      <form onSubmit={handleSubmit}>
        <label>
          Email address
          <input
            type="email"
            value={email}
            onChange={(event) => setEmail(event.target.value)}
            placeholder="you@example.com"
            autoComplete="email"
            autoFocus
            required
          />
        </label>

        {error && <div className="auth-v2-error">{error}</div>}

        <button type="submit" className="auth-v2-submit" disabled={loading}>
          {loading ? 'Sending…' : 'Send reset link'}
        </button>
      </form>

      <div className="auth-v2-footer">
        <span>Remembered it?</span>
        <Link to="/login">Back to sign in</Link>
      </div>
    </AuthShell>
  )
}

export default ForgotPassword
