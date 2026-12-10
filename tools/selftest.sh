#!/usr/bin/env bash
# selftest — the harness tried on a throwaway copy:  ./tools/selftest.sh
# Copies this tree (tracked files and what is neither tracked nor ignored) to a temporary directory, makes it a
# repository with the boilerplate branch and an organization's branch, and runs what a session runs: check, doc,
# plan, plan patch, ingest, prune, compare-ui-demo new, the two hooks. Nothing here is changed. Run it on the
# boilerplate branch before a change to workspace.sh or a hook is committed. Plain bash (macOS 3.2 ok).
set -u
cd "$(dirname "$0")/.." || exit 1
if grep -qE '^- id:' catalog/repos.yaml; then echo "selftest: run it on the boilerplate branch — this manifest declares a fleet" >&2; exit 1; fi
t="$(mktemp -d)"; trap 'rm -rf "$t"' EXIT
w="$t/w"; out="$t/out"; mkdir "$w"
{ git ls-files; git ls-files --others --exclude-standard; } | sort -u | while IFS= read -r f; do [ -f "$f" ] && printf '%s\n' "$f"; done > "$t/files"
tar -cf - -T "$t/files" | (cd "$w" && tar -xf -) || { echo "selftest: could not copy the tree" >&2; exit 1; }
cd "$w" || exit 1

pass=0; failed=0
show()   { sed 's/^/      /' "$out" >&2; }
expect() { what="$1"; shift; if "$@" > "$out" 2>&1; then pass=$((pass+1)); else failed=$((failed+1)); echo "FAIL: $what" >&2; show; fi; }          # the command succeeds
refuse() { what="$1"; shift; if "$@" > "$out" 2>&1; then failed=$((failed+1)); echo "FAIL: $what — it was let through" >&2; show; else pass=$((pass+1)); fi; }   # the command fails
says()   { if grep -qE -- "$2" "$out"; then pass=$((pass+1)); else failed=$((failed+1)); echo "FAIL: $1 — the output lacks /$2/" >&2; show; fi; }     # about the last command's output
lacks()  { if grep -qE -- "$2" "$out"; then failed=$((failed+1)); echo "FAIL: $1 — the output has /$2/" >&2; show; else pass=$((pass+1)); fi; }
is()     { what="$1"; shift; if "$@"; then pass=$((pass+1)); else failed=$((failed+1)); echo "FAIL: $what" >&2; fi; }                                   # a plain test
ws()     { ./workspace.sh "$@"; }
commit() { git add -A && git -c commit.gpgsign=false commit -q -m "$1"; }

git init -q -b main . && git config user.name selftest && git config user.email selftest@localhost || exit 1
commit "boilerplate" || { echo "selftest: could not commit the copy" >&2; exit 1; }

# 1 — the boilerplate branch
expect "check passes on the boilerplate" ws check
says   "check on the boilerplate" '^check: PASS \(0 repo'
if command -v gitleaks >/dev/null 2>&1; then lacks "gitleaks is installed" 'gitleaks is not installed'; else says "gitleaks is not installed" '^warn: gitleaks is not installed'; fi

# 2 — every "<FILE>.md › <heading>" the live texts point at is a heading of that file (the changelog and the logs are history)
git ls-files | grep -vE '^(CHANGELOG[.]md|[.]agents/memory/sessions/[0-9].*|tools/selftest[.]sh|.*package-lock[.]json)$' > "$t/texts"
: > "$t/dead"
xargs grep -noE '(README|AGENTS|CHANGELOG)[.]md[`)]* › .*' < "$t/texts" 2>/dev/null | while IFS= read -r hit; do
  m="${hit#*:}"; m="${m#*:}"; target="${m%%.md*}.md"
  ref="$(printf '%s' "${m#* › }" | sed -E 's/[]),;:.`"(].*//; s/[[:space:]]+$//')"
  sed -n 's/^##* //p' "$target" | awk -v r="$ref" 'r != "" && (index($0, r) == 1 || index(r, $0) == 1) { found = 1 } END { exit !found }' \
    || printf '%s → %s › %s\n' "${hit%%:*}:$(printf '%s' "${hit#*:}" | cut -d: -f1)" "$target" "$ref" >> "$t/dead"
done
cp "$t/dead" "$out"; is "a reference names a heading that does not exist: $(tr '\n' ';' < "$t/dead")" test ! -s "$t/dead"

# 3 — an organization's branch: a fleet, a product, its documents
git checkout -q -b org
printf -- '- id: SHOP_API\n  path: projects/shop-api\n  remote: none\n  default_branch: main\n  access: write\n  product: shop\n' >> catalog/repos.yaml
expect "setup wires the hooks" ws setup
expect "clone creates a write child without upstream" ws clone
says   "clone" 'created empty at projects/shop-api'
child=projects/shop-api
git -C "$child" config user.name selftest; git -C "$child" config user.email selftest@localhost
printf 'one\n' > "$child/a.txt"; git -C "$child" add -A; git -C "$child" -c commit.gpgsign=false commit -q -m first
expect "cite" ws cite
says   "cite names the child" '^SHOP_API@[0-9a-f]{7}'
expect "doc init" ws doc init shop
expect "doc add (a module)" ws doc add shop core
expect "doc add (a repository)" ws doc add shop shop-api
is "the module and the repository doc are linked in the index" grep -q '(core.md)' docs/shop/index.md
is "the repository doc exists" test -f docs/shop/shop-api/index.md
expect "check passes on the organization's branch" ws check
says   "check counts the fleet" '^check: PASS \(1 repo'

# 4 — caps
cp docs/shop/core.md "$t/core.md"
i=0; while [ "$i" -lt 500 ]; do echo "line $i"; i=$((i+1)); done >> docs/shop/core.md
refuse "a module over its cap" ws check
says   "the cap" 'the module cap is'
cp "$t/core.md" docs/shop/core.md

# 5 — a plan's header is its lifecycle
plan=docs/shop/plans/feat.md; body=""
write_plan() { st="$1"; shift; { printf '# shop — feat\n\n'; for l in "$@"; do printf '%s\n' "$l"; done; printf 'Status: %s\n\n## Goal\nA line.\n\n## Steps\n%s\n' "$st" "$body"; } > "$plan"; }
expect "plan new" ws plan new shop feat
is "the plan is linked in the index" grep -q '(plans/feat.md)' docs/shop/index.md
expect "check with a draft plan" ws check
write_plan draft "Signed: Dana — 2026-01-01"
refuse "Status: draft beside a Signed: line" ws check
says   "the status" 'contradicts the lifecycle lines'
write_plan signed "Signed: Dana — 2026-01-01"
refuse "a signed plan without Writes:" ws check
says   "the write set" "needs a 'Writes:' line"
write_plan signed "Writes: NOPE (main)" "Signed: Dana — 2026-01-01"
refuse "a write set outside the manifest" ws check
write_plan signed "Writes: SHOP_API (main)" "Signed: Dana — 2026-01-01"
expect "a signed plan with its write set" ws check

# 6 — the exact change is a patch the plan cites by blob
mkdir "$t/tried"; git -C "$child" archive HEAD | tar -x -C "$t/tried"
refuse "plan patch from a copy equal to HEAD" ws plan patch shop feat SHOP_API "$t/tried"
printf 'two\n' >> "$t/tried/a.txt"; printf 'new\n' > "$t/tried/b.txt"
expect "plan patch" ws plan patch shop feat SHOP_API "$t/tried"
patch=docs/shop/plans/feat.shop-api.patch
is "the patch is written" test -f "$patch"
refuse "a patch its plan does not cite" ws check
says   "the citation" 'does not cite it as it is now'
body="\`feat.shop-api.patch@$(git hash-object "$patch" | cut -c1-12)\`"
write_plan signed "Writes: SHOP_API (main)" "Signed: Dana — 2026-01-01"
expect "a cited patch" ws check
expect "the patch applies to the child's HEAD" git -C "$child" apply --check "$PWD/$patch"

# 7 — documents in: text under sources/, kept while a live document or a comparison cites it — never by a run
printf 'a specification\n' > "$t/2026-01-02-spec.txt"
expect "ingest" ws ingest shop "$t/2026-01-02-spec.txt"
src=docs/shop/sources/2026-01-02-spec.txt.md
is "the derivative is written" test -f "$src"
expect "check with an uncited derivative" ws check
says   "an uncited derivative" "^warn: no live document cites $src"
printf '\nSee sources/2026-01-02-spec.txt.md L9.\n' >> docs/shop/core.md
expect "check with a cited derivative" ws check
lacks  "a cited derivative" 'no live document cites'
expect "prune reports" ws prune
says   "what keeps the derivative" "^kept:    $src — by docs/shop/core.md"
cp "$t/core.md" docs/shop/core.md
expect "compare-ui-demo new" ws compare-ui-demo new shop screen
mkdir -p compare-ui-demo/shop/screen/runs/base; printf 'measured against 2026-01-02-spec.txt\n' > compare-ui-demo/shop/screen/runs/base/report.md
expect "prune with the name only in a run" ws prune
says   "a run keeps nothing" "^remove:  $src"
printf '// the design: docs/assets/shop/2026-01-02-spec.txt\n' >> compare-ui-demo/shop/screen/config.ts
expect "prune with the name in the comparison's config" ws prune
says   "a comparison keeps its design" "^kept:    $src — by compare-ui-demo/shop/screen/config.ts"
is "a run is ignored by git" git check-ignore -q compare-ui-demo/shop/screen/runs/base/report.md
printf '%s = %s\n' password "$(printf 'x%.0s' 1 2 3 4 5 6 7 8 9 10)" > "$t/2026-01-05-notes.txt"
refuse "ingest of credential-shaped text" ws ingest shop "$t/2026-01-05-notes.txt"
is "a refused original is not kept" test ! -e docs/assets/shop/2026-01-05-notes.txt

# 8 — the hooks: check before a commit; no AI attribution in its message, a subject of at most 72 characters
expect "a commit of a passing tree" commit "org: a fleet, a product, a signed plan"
refuse "a commit whose trailer names an AI" git -c commit.gpgsign=false commit -q --allow-empty -m "try" -m "Co-Authored-By: Claude <noreply@example.com>"
expect "a commit with a person as co-author" git -c commit.gpgsign=false commit -q --allow-empty -m "try" -m "Co-Authored-By: Dana Lee <dana@example.com>"
s73="$(i=0; while [ "$i" -lt 73 ]; do printf x; i=$((i+1)); done)"
refuse "a subject of 73 characters" git -c commit.gpgsign=false commit -q --allow-empty -m "$s73"
says   "the subject cap" 'the subject is 73 characters'
expect "a subject of 72 characters" git -c commit.gpgsign=false commit -q --allow-empty -m "${s73%x}"
expect "a subject of 30 characters in 90 bytes" git -c commit.gpgsign=false commit -q --allow-empty -m "$(printf '字%.0s' 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30)"
expect "a subject git writes itself (a revert) may be longer" git -c commit.gpgsign=false commit -q --allow-empty -m "Revert \"$s73\""
i=0; while [ "$i" -lt 500 ]; do echo "line $i"; i=$((i+1)); done >> docs/shop/core.md
refuse "a commit of a tree check fails" commit "org: over the cap"
git reset -q; cp "$t/core.md" docs/shop/core.md

# 9 — the plan's end: plan done follows Verified:, and takes the patch along
refuse "plan done on a signed plan" ws plan done shop feat
write_plan verified "Writes: SHOP_API (main)" "Signed: Dana — 2026-01-01" "Shipped: 2026-01-03 — SHOP_API@0000000" "Verified: Dana — 2026-01-04"
expect "a verified plan" ws check
expect "the commit that records Verified:" commit "org: verified"
expect "plan done" ws plan done shop feat
is "the plan is gone" test ! -e "$plan"
is "its patch is gone" test ! -e "$patch"
is "its index link is gone" test -z "$(grep -F '(plans/feat.md)' docs/shop/index.md)"
expect "check after plan done" ws check

if [ "$failed" -eq 0 ]; then echo "selftest: PASS ($pass checks)"; else echo "selftest: FAIL ($failed of $((pass+failed)) checks)" >&2; exit 1; fi
