# Archived migrations

These were applied to production by hand between August and December 2026,
before migrations were tracked. They assume tables that were created in the
dashboard, so they cannot rebuild a database on their own.

Everything here is already reflected in
`supabase/migrations/20260801000000_baseline_from_production.sql`, which is
the starting point for any new database (staging, local, branches).
New migrations go in `supabase/migrations/` after the baseline.
