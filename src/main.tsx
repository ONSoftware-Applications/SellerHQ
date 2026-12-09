// Sentry must start before anything else so it can capture start-up errors.
import './instrument'
import * as Sentry from '@sentry/react'
import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import './index.css'
import App from './App.tsx'
import { captureError } from './lib/errorLog'

// Sentry's own global handlers report these; we only keep the local session log.
window.addEventListener('error', (event) => {
  captureError(event.error ?? event.message, 'window.onerror', { report: false })
})

window.addEventListener('unhandledrejection', (event) => {
  captureError(event.reason, 'unhandledrejection', { report: false })
})

createRoot(document.getElementById('root')!, {
  // Thrown and not caught by any error boundary
  onUncaughtError: Sentry.reactErrorHandler((error, errorInfo) => {
    console.warn('Uncaught error', error, errorInfo.componentStack)
  }),
  // Caught by an error boundary (ours shows the fallback screen)
  onCaughtError: Sentry.reactErrorHandler(),
  // React recovered on its own (e.g. hydration mismatches)
  onRecoverableError: Sentry.reactErrorHandler(),
}).render(
  <StrictMode>
    <App />
  </StrictMode>,
)
