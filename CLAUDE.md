# Rules for working in this repo

- Files are the source of truth. Before building, read `spec/` and `docs/decisions/`. After any decision, add a dated file in `docs/decisions/` and update `spec/` if the product changed.
- `spec/*.json` names (fields, enums, control keys) must match the database and the app. Change the spec first, then the migration, then the code.
- Never edit an applied migration. Add a new timestamped file in `supabase/migrations/`.
- Every new table holding kid data needs row level security: only the kid and their parent can read it, unless the parent's controls allow more. Add a check to `supabase/tests/rls_check.sql`.
- Kids are 14 to 18. Collect the minimum: no location, no addresses, no school names, no direct messages, no ads.
- The parent owns the account. Anything a kid shares with others goes through the parent's approval setting.
