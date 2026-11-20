# 2026-11-20 | claude | rea | add-on-plans-abandoned

## Task
Owner: abandon the old drafts add-on-api and add-on-api-contract (the `localStorage`-shaped 加成 API),
superseded by plan ui-addon-refurbish's AddOnConfig contract.

## Done
- `Abandoned: 2026-11-20 — the owner's ruling …` appended to both headers; ruling written into
  add-on › Known limits; ui-addon-refurbish › Done when no longer waits on it; committed.
- `plan done` ×2: both plan files and the 2026-11-02 add-on-api log removed; index hooks gone.
- Answered the owner's question first: the page saves only under `VITE_USE_MOCK=true`; the kernel has
  no AddOn route (`grep -ri addon` empty), so against a real backend PUT 404s → 「儲存失敗」.

## Decisions & pitfalls
- `plan done` refuses while the plan, index or any log is uncommitted — and the first removal dirties
  index.md, so two plans need two commits between them (abandon-commit → done → commit → done).

## TODO
- Owner: a backend for 加成 is a new plan from add-on › API and mock; `Verified:` on ui-addon-refurbish.
