# 2026-11-20 | claude | rea | ui-payitem-restored

## Task
Owner: the kernel's PayItem database access is fixed — ui `develop` goes back to `GET /api/v1/PayItem`,
the DigitalOcean snapshot endpoint dropped; one commit.

## Done
- `develop` had moved: `origin/develop@e244b5b` over `b7a9839` — the add-on refurbish merge (`8a4c23e`),
  ClaimResult API (`90330a0`), nginx files into `nginx/`. `b7a9839` pushed, so revert, not rewrite.
- `git revert -n b7a9839`: five conflicts. Routing files auto-merged; template now identical to
  `e64940f`'s. Add-on page kept (HEAD); its `useOrderCodeSearch` port (8242685) undone back to
  `usePayItemSearch` + demo PayItem rows, as at `450dafe`; interceptor list ClaimResult + PayItem.
- vitest 52/991, lint 0 errors, build OK, nginx render + `nginx -t` OK. `REA_UI@bd068c8`, local.
- Plan ui-payitem-snapshot-fallback `Abandoned: — decided`; index, rea-ui, ui-deployment, payitem-api,
  add-on, rea-proto-payment-snapshot updated; `plan done` after the commit.

## Decisions & pitfalls
- A mechanical `git revert` was wrong here: the add-on refurbish had been ported onto the snapshot API
  after `b7a9839`. Grep HEAD for imports of what the revert deletes before resolving markers.
- `450dafe` (pre-port tip, unreachable from refs) still exists as an object — `git cat-file -t` — and
  gave the exact reverse port: `git diff 450dafe 8242685 -- <add-on files>`.
- `:8081` still answers PayItem 500 (probe, 2026-11-20 16:00): the deployed ui and kernel there predate
  the fix; the owner's push and the kernel's deploy decide, not this commit.
- Docs cite `ed8bf0c` for the nginx move but `develop` holds `e244b5b` — not this task's line; left.

## TODO
- Owner: push `develop@bd068c8`; check `:8081` `/api/v1/PayItem?$top=1` 200 and the 支付標準 views.
- README still documents `src/api/modules/payment` and `stores/payment` (stale since `8bab437`).
