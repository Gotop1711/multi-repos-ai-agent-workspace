# 2026-11-04 | claude | rea | payitem-api

## Task
Owner: `REA_kernel` has implemented the Payment API on `demo-feature-PayItemQueryAPI` — does `REA_UI`
need to change? Then: the branch merged into `demo`; swagger screenshots; the SA spec; the rulings;
the signature; the implementation (2026-11-05).

## Done
- Module payitem-api: `GET /api/v1/PayItem` at `REA_kernel@a7500b8` (`demo`) — limits, row key by key
  against the old `Detail/Get` field, versioning, mock, where served, the ui's five gaps, and now
  "The ui's reading"; screenshots and the SA spec ingested, the spec cited after the source.
- Plan ui-payitem-api signed (gotop1711) and shipped: seven commits on `REA_UI` `develop`
  (`0749173`…`6503895`, unpushed) — shared OData helper, PayItem client, filters and row mapping,
  remote-only dropdown, `usePayItemSearch` for the four views (RuleSet fold, prev/next on
  `pageCount`), snapshot routing removed and the smoke probe swapped, dev mock. 1,183 tests, lint,
  build green; the mock probed by curl. payment-local abandoned.
- rea-ui, ui-deployment, bff, add-on, rea-kernel, index lines updated. Owner's word: the three
  `feature-nhi-deployment*` branches deleted (`develop@8bab437` carries their one routing commit);
  the image is built from `develop` — ui-deployment, rea-ui, nhia-vm-ui-routing say so.

## Decisions & pitfalls
- Cite `demo@a7500b8` (PayItem blobs identical on the branch tip and on `demo` `fb209b7`); the
  squash `ecda604` silently kept `"Taipei Standard Time"` — compare blobs, not messages.
- `PayStartDate` is the old `startDate` (item period), not `ruleStartDate` — checked for ruling A.
- The old `payment/` client was deleted in step 5, not step 2, so every commit stays green.
- A `vitest … | grep … && git commit` chain commits on grep's exit code, not vitest's: step 7
  landed with a failing test and was amended — gate on `vitest` directly.
- zsh: `$B:src/…` is a history modifier; `g` / `gl` are aliases, so shell functions of those names
  fail to define — use a python helper. `'x''` in an OData string is unterminated, not an escape.
- The spec's `CONTEXT.md`, `docs/Features.md`, `.scratch/…` are not in the kernel tree.

## TODO
- Owner: build the VM image from `develop@6503895`, the browser flow on the demo site, then
  `Verified:`; push `rea` when told; `plan done rea payment-local`; the `$count` ask to the kernel team.
- The ui smoke test stays red until the kernel's `develop` carries PayItem.
