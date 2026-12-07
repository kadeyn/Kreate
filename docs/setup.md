# Setup

## Supabase

1. Rename the Supabase project from "Create" to "Kreate": Project Settings, General, Project name.
2. Apply the schema. Either:
   - **Dashboard:** SQL Editor, paste `supabase/migrations/20261207000000_init.sql`, Run. Optionally run `supabase/seed.sql`.
   - **CLI:** `supabase link --project-ref <ref>` then `supabase db push`.
3. Authentication, Providers: turn on Email.
4. Storage: create private buckets `post-photos` and `voice-drops` (policies come with step 3 of the roadmap).

## Testing the privacy rules locally

With any Postgres 15+:

```
psql -f supabase/tests/auth_stub.sql -f supabase/migrations/20261207000000_init.sql -f supabase/tests/rls_check.sql
```

`auth_stub.sql` fakes Supabase's `auth` schema. Do not run it on the real project.
