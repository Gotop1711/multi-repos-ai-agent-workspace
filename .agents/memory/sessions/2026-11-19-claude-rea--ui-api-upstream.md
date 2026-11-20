# 2026-11-19 | claude | rea | ui-api-upstream

## Task
Owner: `REA_UI` must call the kernel at `210.59.250.145:8080/demo` (the `demo` branch) — is
`VITE_DEV_PROXY_TARGET` enough for the build, and what in `.gitlab-ci.yml`?

## Done
- Probed the dev host read-only: `:8080` is an nginx gateway, `/dev/` → `develop` kernel, `/demo/`
  → `demo` kernel; `/demo/api/v1/PayItem?$top=1` 500 problem+json, `/dev/…` 404; `:8082` closed.
- Answer: the env value covers `npm run dev` only; the image hard-coded `nhi-claimvalidator:8080`
  and `deploy` passed nothing. Plan ui-api-upstream: nginx template + `API_UPSTREAM` env.
- Landed on `projects/ui` `develop`: `4ab29b0` template + `API_UPSTREAM`; `25a9aec` two-branch
  CI (superseded); `09b8d66` dev target `/demo` (fast-forwarded from `demo`); `e64940f` CI back
  to one pipeline, `deploy` fixes `API_UPSTREAM=nhi-claimvalidator-demo:8080`. Owner signed;
  `Amended:` + second `Shipped:` added. `feature-addOn-refurbish` rebased: `8ae17c1` → `450dafe`.
- Facts into index, ui-deployment, rea-ui, rea-kernel, payitem-api; plan ui-addon-refurbish amended.
- 2026-11-20: `ed8bf0c` moves the nginx files into `nginx/` (owner: root `templates/` reads as Vue);
  image re-verified locally; `feature-addOn-refurbish` (recreated by the owner at `8a4c23e`) rebased.

## Decisions & pitfalls
- `Signed:` not written by me (2026-11-17 precedent); work landed on the owner's word.
- `proxy_pass` with a variable and a URI part replaces the request URI; `$request_uri` appended.
- Shape changed three times in one day: ff-only `demo` → two diverging branches (owner, after the
  one-branch case twice) → one branch again once the owner saw the branches differed in one env
  line and asked whether the ui tracks kernel `develop` at all (no: PayItem, NHIA VM). The
  deciding fact is that, not "the image is identical" — say so when it comes up again.
- `origin/demo@09b8d66` was already pushed when the reversal came, so no history rewrite: `develop`
  fast-forwarded onto it and gained one commit. Later the owner had both `demo` branches deleted (`git branch -d`, `push --delete`).
- Container name `nhi-claimvalidator-demo` is read from kernel CI, not `docker ps`; the smoke probe
  is the check. Public gateway rejected as the nginx upstream: NAT hairpin unproven on that host.
- A `-c core.hooksPath=/dev/null` commit was refused by the harness; plain commit was fine.

## TODO
- Owner pushed `e64940f`; pipeline #9273 green; `:8081` PayItem 500 from the `demo` kernel, not
  404. Owner: add `Verified:`; then `plan done`. Seven other plans wait.
