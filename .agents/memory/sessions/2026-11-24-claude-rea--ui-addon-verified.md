# 2026-11-24 | claude | rea | ui-addon-verified

## Task
Owner: plan ui-addon-refurbish is verified — close it out.

## Done
- The owner's `Verified: gotop1711 - 2026-11-24` line was already in the plan header (uncommitted);
  `check` failed on `Status: shipped` against it — header `Status:` set to `verified`, nothing else in
  the plan touched.
- What the plan delivered is in add-on (the page, state, API and mock, known limits; cited at
  `REA_UI@8242685`, merged as `develop@8a4c23e`) and rea-ui (branches); add-on's intro now says the
  plan was verified and removed.
- Committed the Verified line and this log, then `plan done rea ui-addon-refurbish` (plan, index link
  and its own session log removed; git keeps them), `check`, closeout commit. Not pushed: `rea` is
  pushed only on the owner's word.

## Decisions & pitfalls
- `plan done` refuses while the plan, the index or the session logs have uncommitted changes — the
  owner's Verified line has to be committed first.
- The owner's Verified line uses `-` where the template shows `—`; `check` accepts it.
- Plain-text mentions of the plan in ui-api-upstream, ui-layout-routing and rea-ui › index stay: they
  are history in other documents, not links.

## TODO
- Owner: push `rea` when ready. Other shipped plans still await `Verified:` (see `check`).
