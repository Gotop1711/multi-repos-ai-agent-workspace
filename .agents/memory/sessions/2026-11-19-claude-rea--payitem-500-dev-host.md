# 2026-11-19 | claude | rea | payitem-500-dev-host

## Task
Owner: help the kernel team's backend colleague find why `GET /api/v1/PayItem` on
`210.59.250.145:8080/demo/` (kernel `demo`) answers 500 (UI shows 取得診療代碼列表失敗).

## Done
- Probed read-only: every PayItem form 500 problem+json in ~90-140 ms; `Options/PxxtCode` 200 (4 s
  cold, real `PXXT_CODE`), `RuleSet` 200, OData validation 400s; demo swagger lists `ClaimResult`
  (MR !80 `623250f`, merged 16:48) — the tip is deployed.
- Fetched kernel; `git diff a7895fd origin/demo` on all PayItem files, `MHCT_PAY*` mapping, csproj,
  Dockerfile: no change. So the fault is the host's Oracle (table/columns/grant, NULL dates, or
  pre-12c `FETCH FIRST`), not code, UI, gateway, DI or connection.
- Write-up for the colleague (Chinese; checks, SQL, traceIds) published as a private artifact
  「demo 站 GET /api/v1/PayItem 回 500 — 排查紀錄 2026-11-19」; facts into payitem-api › Not the
  dev host and rea-kernel › Pipeline and hosts.

## Decisions & pitfalls
- No `dotnet` locally and the child is read-only, so the EF SQL was hand-written as an equivalent
  and marked so; the real SQL is in the container log (EF logs `Failed executing DbCommand`).
- Advised against `ASPNETCORE_ENVIRONMENT=Development` to see the message: it loads
  `appsettings.Development.json` (Mongo → localhost).
- zsh: `$R:src/...` applies the `:s` history modifier — quote as `"${R}:${F}"`.

## TODO
- Colleague: `docker logs nhi-claimvalidator-demo` by traceId → ORA code; `all_tables` /
  `all_tab_columns` / grants for `MHCT_PAYITEMS`, `MHCT_PAYMENT`; report back so payitem-api can
  state the cause instead of the inference.
