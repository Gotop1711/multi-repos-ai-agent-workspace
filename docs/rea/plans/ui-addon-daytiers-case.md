# rea — ui-addon-daytiers-case: drop the `dayTiers` key exception once the kernel's 試算 ignores case

Status: draft

## Goal
Plan ui-addon-kernel-api (ruling 3, owner 2026-11-25) sends the keys of `dayTiers` to the kernel
unchanged — `{ weekend: 20 }` stays `{ "weekend": 20 }` — while every other key of the add-on payload
goes PascalCase, so the stored `DayTiers` key equals the `Day` value it prices. That is the ui's one
exception to the F1 pass (`src/api/interceptors.js` `VERBATIM_KEYS`, `caseTransform.js` `verbatimKeys`,
written there with this condition). It exists only so the kernel's future 試算 (AddOnEvaluate, 「不做」
this phase: `docs/rea/sources/2026-11-25-addon-config-spec.md.md@6bd4e8c34496` L31) need not remember
to match `DayTiers` keys ignoring case. When that 試算 exists, read how it looks a day up: if it
compares ignoring case, the exception has no reason left and goes; if it compares exactly, the exception
stays and this plan ends `Abandoned: — decided: keep`. Either way the ruling is written into add-on ›
The kernel contract.

Blocked until: a kernel branch has AddOnEvaluate code (`git log --all -- '*AddOnEvaluate*'` in
`REA_kernel`, empty 2026-11-25). The owner, or the architect, says when.

## Writes
`REA_UI` — the branch the owner names at signing. Nothing in `REA_kernel` (read-only).

## Style
A removal only: the parameter, the list, the two comments and the two tests go; nothing is added. The
AddOnConfig interceptor test then asserts `DayTiers: { Weekend: 20 }`, the plain F1 form.

## Steps
1. Read the kernel's 試算 at its sha: the `DayTiers` lookup (`Dictionary` comparer or key
   normalisation); cite it in add-on › The kernel contract. If it is an exact match, add
   `Abandoned: — decided: keep` and stop.
2. `refactor(add-on): kernel 試算比對 DayTiers 已忽略大小寫，移除 dayTiers key 不轉換的例外` —
   `src/api/caseTransform.js` loses the `verbatimKeys` parameter and its header line;
   `src/api/interceptors.js` loses `VERBATIM_KEYS`, its comment and the argument;
   `tests/unit/api/caseTransform.test.js` loses the `verbatimKeys` case; `tests/unit/api/interceptors.test.js`
   AddOnConfig case expects `DayTiers: { Weekend: 20 }`. Existing stored sets keep `weekend` keys, which
   the ui's camelize pass leaves as they are: nothing to migrate.
3. `npx vitest run`, `npm run lint`; `Shipped:`; add-on › The kernel contract re-cited.

## Done when
- Tests and lint pass.
- Owner, against a kernel build with 試算: a set whose `DayTiers` key is stored `Weekend` (saved after
  step 2) and one stored `weekend` (saved before it) both price a weekend case.
