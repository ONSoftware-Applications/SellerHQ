// Loaded first by main.tsx so Sentry is running before the rest of the app.
import { initMonitoring } from './lib/monitoring'

initMonitoring()
