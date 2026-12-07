# Kreate

A parent-owned app for kids 14 to 18 who are starting side hustles. Kids post real moments in three lines (My situation, What I did, What happened), scroll local business day-in-the-life videos and drop spin-off ideas, track their dreams on a private Journey, log sales, and talk to Mr. Kreate. A parent sets it up, gives consent and controls every setting.

## Where things live

Files are the source of truth. Chat is not. If a decision is made, it gets written here.

| Folder | What it holds | Change it when |
| --- | --- | --- |
| `spec/` | What the product is, as structured data (`product.json`, `parent-controls.json`) | The product changes. Change this first. |
| `docs/` | Why: legal model, roadmap, setup steps | The reasoning or plan changes |
| `docs/decisions/` | One dated file per decision (`YYYY-MM-DD-short-name.md`) | Any decision is made |
| `supabase/migrations/` | Database schema and privacy rules, one timestamped file per change | The data model changes. Never edit an applied migration; add a new one. |
| `supabase/tests/` | SQL checks that the privacy rules hold | A rule is added or changed |

## Status

- Prototype: published privately on claude.ai (kept out of this repo because the repo is public). Saves on one device only.
- Database schema: written and tested locally. Not yet applied to the Supabase project.
- Real app: not started. See `docs/roadmap.md`.
