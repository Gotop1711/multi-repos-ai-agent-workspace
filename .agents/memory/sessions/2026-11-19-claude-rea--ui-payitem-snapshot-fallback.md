# 2026-11-19 | claude | rea | ui-payitem-snapshot-fallback

## Task
Owner: ui `develop`'s 支付標準 must temporarily go back to the DigitalOcean `REA_PROTO_PAYMENT_SNAPSHOT`
endpoint — one commit.

## Done
- Read as "the old reading": the snapshot serves only `POST /api/v1/Payment/Item/Get` / `Detail/Get`,
  so the route alone cannot carry `GET /api/v1/PayItem`; the ui code of the swap goes with it.
- `git cherry-pick -n 6f42060` (`develop_revert-old-payment`, the 2026-11-17 revert) onto
  `develop@e64940f`; template auto-merged (rename followed), `.env.development` and `mock/index.js`
  resolved keeping develop's `/demo` target and VPN mocks; comments re-pointed to the template.
- vitest 56/1203 green, lint 0 errors, `nginx:alpine` envsubst render + `nginx -t` OK.
- Landed `REA_UI@b7a9839` on `develop`, local, unpushed. Plan ui-payitem-snapshot-fallback (draft,
  shas in Steps; `Signed:` is the owner's). index, rea-ui, ui-deployment, payitem-api,
  rea-proto-payment-snapshot updated; index and rea-ui trimmed back under their caps.

## Decisions & pitfalls
- Not a build-time or env switch: the owner asked for the old endpoint, which is a different API
  shape; one revertible commit is the smallest honest change. Undo = `git revert b7a9839`.
- `git apply --check` of the old patch fails (2-way); cherry-pick's 3-way merge resolves all but
  two files and follows `frontend.conf` → `templates/default.conf.template`.
- Caps are `fold -w 100`, display columns: a 101-column line counts double. Reflowing my paragraphs
  at ≤ 98 columns (CJK = 2) freed the lines; cutting prose came second.
- `feature-addOn-refurbish` (450dafe over e64940f) does not carry b7a9839; its `AddOn.vue` changes
  will conflict with the revert's add-on board edits if rebased — flag before any rebase.

## TODO
- Owner: push `develop`, check `:8081` 支付標準 rows (`Payment/Item/Get` 200), `Signed:` the plan.
- When PayItem works on the deployed host: `git revert b7a9839` (owner's word), then plan done.
