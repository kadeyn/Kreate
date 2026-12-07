# 2026-12-07: Parent-first accounts

**Decision:** A parent or guardian creates and owns every Kreate account, gives consent, and controls the kid's settings. Defaults are the safest setting.

**Why:** To cut legal exposure and lawyer cost for an app with 14 to 18 year olds. See `docs/legal.md`.

**Means:** `families`, `consents` and `parent_controls` tables; posts and idea drops start `pending` when approval is on; parent can export, delete or revoke. Control names live in `spec/parent-controls.json`.
