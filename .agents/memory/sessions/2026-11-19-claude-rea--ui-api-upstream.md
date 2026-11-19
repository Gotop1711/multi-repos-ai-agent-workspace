# 2026-11-19 | claude | rea | ui-api-upstream

## Task
Owner: `REA_UI` must call the kernel at `210.59.250.145:8080/demo` (the `demo` branch) — is
`VITE_DEV_PROXY_TARGET` enough for the build, and what in `.gitlab-ci.yml`?

## Done
- Probed the dev host read-only: `:8080` is an nginx gateway, `/dev/` → `develop` kernel, `/demo/`
  → `demo` kernel; `/demo/api/v1/PayItem?$top=1` 500 problem+json, `/dev/…` 404; `:8082` closed.
- Answer: the env value covers `npm run dev` only (Vite prepends the target path); the image
  hard-codes `nhi-claimvalidator:8080`, `deploy` passes nothing. Plan ui-api-upstream: nginx
  template + `API_UPSTREAM` env, `proxy_pass $backend_upstream$request_uri`, set per branch.
- Facts into index, ui-deployment, rea-ui, rea-kernel, payitem-api.
- Landed on `projects/ui` (owner: "write Writes and Signed"): `develop` `4ab29b0` nginx template,
  `API_UPSTREAM`, dev target `/dev`, `.env*.local`; `25a9aec` CI for both branches; `demo`
  `09b8d66` dev target `/demo`. Step 5 verified locally on the first cut. All unpushed.
- Owner signed in the IDE; `Shipped:` added with the three shas.

## Decisions & pitfalls
- `Signed:` not written by me (2026-11-17 precedent); Writes: added, work landed, owner signed.
- `proxy_pass` with a variable and a URI part replaces the request URI; appending `$request_uri`
  works with and without `/demo`. Container name over public IP (NAT hairpin unproven).
- Owner wanted a `demo` branch beside `develop`; advised ff-only first, then (owner's final word,
  after the one-build alternative twice) two diverging branches, like the kernel, one site `:8081`,
  last push wins. The ff-only commits were rewritten in place (unpushed): `check-branch-name`
  takes the kernel's `demo` rule, dev target per branch. No feature branch (owner).
- Owner force-pushed `develop` back to `298d56c` (dropping `1f70b6f`) and recreated local `demo`
  there mid-session; docs corrected each time. Log and index caps hit repeatedly: cut history.

## TODO
- Owner: push `develop`, then `demo` (new remote branch); watch the first `demo` pipeline for
  `rules:variables` (GitLab ≥ 13.7 unverified); then `Verified:`. Seven other plans await it.
