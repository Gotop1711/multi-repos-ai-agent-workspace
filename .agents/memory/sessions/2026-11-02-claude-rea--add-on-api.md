# 2026-11-02 | claude | rea | add-on-api

## Task
Owner: the 加成 (add-on) feature in `REA_UI` is still a `localStorage` prototype; the owner and the
SA start designing its REST API. Analyse the code and both repos' design, propose a simple API
(DRY, YAGNI, SRP); then the wire shapes of its three endpoints, as one standalone plan, each
endpoint's schemas and example written out in full rather than referenced.

## Done
- Module add-on: the board at `REA_UI@4ae7291` — port, `localStorage` adapter, stored document,
  the rules the browser enforces; the kernel at `REA_kernel@e1a33b9` has nothing add-on.
- Plan add-on-api (draft): home in the kernel beside `RuleSet`; `AddOnDefinition` registry +
  `AddOnConfiguration` per `(OrderCode, RuleStartDate)`; OData `GET` ×2 and a whole-document `PUT`
  with `Revision` → `409`; what is deliberately not built.
- Plan add-on-api-contract (draft): every request and response body as a TypeScript schema plus a
  full JSON example, one story across all three; the `PUT`'s server steps; `400`/`409` rows; four
  open points. It owns the ui's `types.ts` and mock; add-on-api now points to it.
- `main` `e497dc3`: plan cap 80 → 450 (the contract is 432 lines); `rea` rebased onto it. Not pushed.

## Decisions & pitfalls
- Kernel, not BFF or a new service; not a field on `RuleSet` (separate tabs and saves would collide).
- Names resolve inside the `PUT`: sent `DefinitionId` / `Code` are ignored, as the local store
  overwrites them today (`database.js:354-355`) — simpler than refusing a mismatch.
- Found while deriving shapes: the kernel omits `null` keys, which the ui validator rejects for
  `MedicalUnderserviceTourPercent`; rate ids are `rate-<UUID>`, not bare UUIDs; any `CONFLICT`
  code, the name conflict included, marks the board stale today.
- The cap was raised, not the contract cut: the owner's standing preference, and the owner asked
  for the repetition. 300 (the module cap) would have forced cross-references back in.

## TODO
- Owner: confirm the plan cap on `main`, then push `main`. `rea` is unpushed.
- The SA's answers: the error-row class, `ScopeMode`, an empty `RuleStartDate`, the naming split.
- Ten shipped plans await `Verified:`.
