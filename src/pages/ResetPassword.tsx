import { useMemo, useState } from 'react'
import { Link, useNavigate } from 'react-router-dom'

import AuthShell from '../components/AuthShell'
import LoadingState from '../components/LoadingState'
import { useAuth } from '../hooks/useAuth'

// Supabase returns link problems (expired or already used) in the URL hash.
function linkErrorFromUrl(): string | null {
  const params = new URLSearchParams(window.location.hash.replace(/^#/, ''))
  const code = params.get('error_code')
  if (!code && !params.get('error')) return null
  if (code === 'otp_expired') {
    return 'This reset link has expired or has already been used.'
  }
  return params.get('error_description')?.replace(/\+/g, ' ')
    ?? 'This reset link isn’t valid.'
}

function ResetPassword() {
  const navigate = useNavigate()
  const { user, loading, updatePassword } = useAuth()

  const linkError = useMemo(linkErrorFromUrl, [])
  const [password, setPassword] = useState('')
  const [confirmPassword, setConfirmPassword] = useState('')
  const [error, setError] = useState('')
  const [saving, setSaving] = useState(false)
  const [done, setDone] = useState(false)

  async function handleSubmit(event: React.FormEvent) {
    event.preventDefault()
    setError('')

    if (password.length < 8) {
      setError('Your password must be at least 8 characters.')
      return
    }
    if (password !== confirmPassword) {
      setError('Your passwords do not match.')
      return
    }

    setSaving(true)
    const { error } = await updatePassword(password)
    setSaving(false)

    if (error) {
      setError(
        /different from the old/i.test(error.message)
          ? 'Choose a password that’s different from your current one.'
          : error.message,
      )
      return
    }

    setDone(true)
  }

  if (loading) {
    return <LoadingState />
  }

  // The link signs the user in for this one purpose. Without that session
  // (expired, used, or opened in another browser) there's nothing to update.
  if (linkError || !user) {
    return (
      <AuthShell
        eyebrow="Password reset"
        title="Link not valid"
        subtitle={
          linkError
            ?? 'Open the reset link from your email in this browser, or request a new one.'
        }
      >
        <button
          type="button"
          className="auth-v2-submit"
          onClick={() => navigate('/forgot-password')}
        >
          Send a new reset link
        </button>

        <div className="auth-v2-footer">
          <Link to="/login">Back to sign in</Link>
        </div>
      </AuthShell>
    )
  }

  if (done) {
    return (
      <AuthShell
        eyebrow="Password reset"
        title="Password updated"
        subtitle="Your new password is set. You’re signed in and can carry on where you left off."
      >
        <button
          type="button"
          className="auth-v2-submit"
          onClick={() => navigate('/dashboard', { replace: true })}
        >
          Go to dashboard
        </button>
      </AuthShell>
    )
  }

  return (
    <AuthShell
      eyebrow="Password reset"
      title="Choose a new password"
      subtitle={`Set a new password for ${user.email ?? 'your account'}.`}
    >
      <form onSubmit={handleSubmit}>
        <label>
          New password
          <input
            type="password"
            value={password}
            onChange={(event) => setPassword(event.target.value)}
            placeholder="At least 8 characters"
            autoComplete="new-password"
            minLength={8}
            autoFocus
            required
          />
        </label>

        <label>
          Confirm new password
          <input
            type="password"
            value={confirmPassword}
            onChange={(event) => setConfirmPassword(event.target.value)}
            placeholder="Repeat your new password"
            autoComplete="new-password"
            minLength={8}
            required
          />
        </label>

        {error && <div className="auth-v2-error">{error}</div>}

        <button type="submit" className="auth-v2-submit" disabled={saving}>
          {saving ? 'Saving…' : 'Save new password'}
        </button>
      </form>
    </AuthShell>
  )
}

export default ResetPassword
