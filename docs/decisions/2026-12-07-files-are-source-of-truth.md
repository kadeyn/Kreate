# 2026-12-07: Files are the source of truth

**Decision:** The organization of files and structured data runs the project. Product facts live in `spec/*.json`, reasoning in `docs/`, each decision in its own dated file here, and the data model in `supabase/migrations/`.

**Why:** So any person or tool can pick up the project from the repo alone, without digging through chats.
