# 2026-11-19 | claude | rea | ui-api-upstream

## Task
Owner: `REA_UI` must call the kernel at `210.59.250.145:8080/demo` (the `demo` branch, which the ui's
`develop` follows) — is `VITE_DEV_PROXY_TARGET` enough for the build, and what in `.gitlab-ci.yml`?

## Done
- Probed the dev host read-only: `:8080` is an nginx gateway, `/dev/` → `develop` kernel, `/demo/`
  → `demo` kernel; `/demo/api/v1/PayItem?$top=1` 500 problem+json, `/dev/…` 404; `:8082` closed.
- Answer: the env value covers `npm run dev` only (Vite prepends the target path); the image hard-codes
  `nhi-claimvalidator:8080`, `deploy` passes nothing. Plan ui-api-upstream: nginx template +
  `API_UPSTREAM` env, `proxy_pass $backend_upstream$request_uri`, `deploy` sets it per branch.
- Facts into index, ui-deployment, rea-ui, rea-kernel, payitem-api.
- Landed on `projects/ui` (owner: "write Writes and Signed"): `develop` `4ab29b0` nginx template +
  `API_UPSTREAM` + dev target `/dev` + `.env*.local`, `25a9aec` CI for both branches; `demo` `09b8d66`
  dev target `/demo`. Step 5 verified locally on the first cut. All unpushed.

## Decisions & pitfalls
- `Signed:` not written by me (2026-11-17 precedent): Writes: added, work landed, shas in Steps.
- A `proxy_pass` with a variable and a URI part would replace the whole request URI; appending
  `$request_uri` handles a value with and without `/demo`. Container name over the public IP: a
  hairpin through NAT from inside the host is not proven; `172.17.0.1:8080/demo` is the fallback.
- `rea-ui` and `rea-kernel` index were at their cap: stale branch list and registry sentence cut.

- Owner wants a `demo` branch beside `develop` (the kernel's shape). Advised the safe form only:
  `demo` fast-forwards from `develop`, never its own commit — else it is the abandoned 11-17 split.
- Owner then force-pushed `develop` back to `298d56c` (dropping `1f70b6f`) and recreated local
  `demo` = `298d56c`; the bare `:8080` dev target now 404s. Docs corrected; the plan sets the target.
- Owner's final shape, after the one-build alternative twice: `develop` and `demo` diverge (own
  settings and code, like the kernel), one site `:8081`, last push wins. The ff-only commits were
  rewritten in place (unpushed): `check-branch-name` takes the kernel's `demo` rule, env per branch.

## TODO
- Owner: no feature branch — commits go on `develop` directly, `demo` fast-forwards. Writes updated.
- Owner: add `Signed:` (Writes: is in); push `develop`, then `demo` (new remote branch). GitLab
  ≥ 13.7 for `rules:variables` unverified. Seven shipped plans await `Verified:`.
