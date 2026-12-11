#!/usr/bin/env bash
# selftest — the harness tried on a throwaway copy:  ./tools/selftest.sh
# Copies this tree (tracked files and what is neither tracked nor ignored) to a temporary directory, makes it a
# repository with the boilerplate branch and an organization's branch, and runs what a session runs: check, doc,
# plan, plan list, plan patch, plan apply, ingest, prune, scratch, compare-ui-demo new, the two hooks. Nothing here is changed.
# Run it on the boilerplate branch before a change to workspace.sh or a hook is committed. Plain bash (macOS 3.2 ok).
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
gc()     { git -c commit.gpgsign=false commit -q "$@"; }
commit() { git add -A && gc -m "$1"; }
lines()  { i=0; while [ "$i" -lt "$1" ]; do echo "line $i"; i=$((i+1)); done; }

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

# 3 — an organization's branch: a fleet, a product, its documents, a log
git checkout -q -b org
printf -- '- id: SHOP_API\n  path: projects/shop-api\n  remote: none\n  default_branch: main\n  access: write\n  product: shop\n' >> catalog/repos.yaml
git init -q --bare "$t/empty.git"
printf -- '- id: SHOP_WEB\n  path: projects/shop-web\n  remote: %s\n  default_branch: main\n  access: write\n  product: shop\n' "$t/empty.git" >> catalog/repos.yaml
expect "setup wires the hooks" ws setup
expect "clone creates a write child without upstream" ws clone
says   "clone" 'created empty at projects/shop-api'
says   "clone of an upstream that exists and is empty" '^\[SHOP_WEB\] upstream is empty — created at projects/shop-web on main, origin set'
is "the empty upstream is the child's origin" test "$(git -C projects/shop-web remote get-url origin 2>/dev/null)" = "$t/empty.git"
is "a browser tool's folder at the root is ignored" git check-ignore -q .playwright-mcp/page.yml
child=projects/shop-api
git -C "$child" config user.name selftest; git -C "$child" config user.email selftest@localhost
printf 'one\n' > "$child/a.txt"; git -C "$child" add -A; git -C "$child" -c commit.gpgsign=false commit -q -m first
expect "cite" ws cite
says   "cite names the child" '^SHOP_API@[0-9a-f]{7}'
expect "doc init" ws doc init shop
expect "doc add (a module)" ws doc add shop core
expect "doc add (a repository)" ws doc add shop shop-api
is "the module is linked in the index" grep -q '(core.md)' docs/shop/index.md
is "the repository doc exists" test -f docs/shop/shop-api/index.md
log=.agents/memory/sessions/2026-01-06-agent-shop--feat.md
printf '# 2026-01-06 | agent | shop | feat\n\n## TODO\n- `[workspace]` a defect in the harness\n' > "$log"
expect "check passes on the organization's branch" ws check
says   "check counts the fleet" '^check: PASS \(2 repo'
says   "check lists what a log proposes for the boilerplate" '^info: \[workspace\] 2026-01-06-agent-shop--feat: a defect in the harness'

# 4 — caps
cp docs/shop/core.md "$t/core.md"
lines 500 >> docs/shop/core.md
refuse "a module over its cap" ws check
says   "the cap" 'the module cap is'
cp "$t/core.md" docs/shop/core.md
lines 365 >> docs/shop/core.md
expect "a module that has used nine tenths of its cap" ws check
says   "the room left" '^info: near its cap — docs/shop/core.md: 36[0-9] of 400 lines \(module\)'
cp "$t/core.md" docs/shop/core.md
: > docs/shop/shop-api/page.html
refuse "a file that is not a document in a repository folder" ws check
says   "the repository folder" 'page.html — a repository folder holds index.md and sources/ only'
rm docs/shop/shop-api/page.html; : > docs/shop/notes.txt
refuse "a file that is not a document under a product" ws check
says   "the product folder" 'notes.txt — docs/shop/ holds index.md, its modules and folders only'
rm docs/shop/notes.txt

# 5 — a plan's header is its lifecycle
plan=docs/shop/plans/feat.md; body=""; W="Writes: SHOP_API (main)"; SIG="Signed: Dana — 2026-01-01"
write_plan() { st="$1"; shift; { printf '# shop — feat\n\n'; for l in "$@"; do printf '%s\n' "$l"; done; printf 'Status: %s\n\n## Goal\nA line.\n\n## Steps\n%s\n' "$st" "$body"; } > "$plan"; }
expect "plan new" ws plan new shop feat
is "the plan is linked in the index" grep -q '(plans/feat.md)' docs/shop/index.md
expect "check with a draft plan" ws check
expect "plan list" ws plan list shop
says   "a draft in the list" '^draft +- +feat$'
says   "the list's count" '^plans: 1 draft$'
hook() { awk -v h="$1" '{ if (index($0, "(plans/feat.md)")) print "- [feat](plans/feat.md) — " h; else print }' docs/shop/index.md > "$t/index" && cp "$t/index" docs/shop/index.md; }
hook "shipped SHOP_API@0000000: a first feature; awaits the owner's check"
refuse "a plan's index line that opens with a state" ws check
says   "the state" 'the line of plan feat opens with a state'
hook "a first feature, $(lines 30 | tr '\n' ' ')"
refuse "a plan's index line of three wrapped lines" ws check
says   "the length" 'the line of plan feat is [0-9]+ lines wrapped at 100 columns, at most 2'
hook "a first feature"
expect "a plan's index line: its link and what it is for" ws check
write_plan draft "$SIG"
refuse "Status: draft beside a Signed: line" ws check
says   "the status" 'contradicts the lifecycle lines'
write_plan signed "$SIG"
refuse "a signed plan without Writes:" ws check
says   "the write set" "needs a 'Writes:' line"
write_plan signed "Writes: NOPE (main)" "$SIG"
refuse "a write set outside the manifest" ws check
write_plan signed "$W" "$SIG"
expect "a signed plan with its write set" ws check
expect "plan list of a signed plan" ws plan list shop
says   "a signed plan in the list, with its date and what it is for" '^signed +2026-01-01 +feat — a first feature$'

# 6 — the exact change is a patch the plan cites by blob, and plan apply is the one way it reaches the child
mkdir "$t/tried"; git -C "$child" archive HEAD | tar -x -C "$t/tried"
refuse "plan patch from a copy equal to HEAD" ws plan patch shop feat SHOP_API "$t/tried"
printf 'two\n' >> "$t/tried/a.txt"; printf 'new\n' > "$t/tried/b.txt"
expect "plan patch" ws plan patch shop feat SHOP_API "$t/tried"
patch=docs/shop/plans/feat.shop-api.patch
is "the patch is written" test -f "$patch"
refuse "a patch its plan does not cite" ws check
says   "the citation" 'does not cite it as it is now'
cite() { at="feat.shop-api.patch@$(git hash-object "$patch" | cut -c1-12)"; body="\`$at\`"; }
untouched() { test -z "$(git -C "$child" status --porcelain)"; }
apply() { ws plan apply shop feat SHOP_API; }
cite; write_plan signed "$W" "$SIG"
expect "a cited patch" ws check
write_plan draft
refuse "plan apply before Signed:" apply
says   "the gate" "no 'Signed:' line"
write_plan signed "Writes: OTHER (main)" "$SIG"
refuse "plan apply outside the write set" apply
says   "the write set" "is not in the plan's 'Writes:' line"
write_plan signed "Writes: SHOP_API (release)" "$SIG"
refuse "plan apply on another branch than the write set names" apply
says   "the branch" "is on 'main', the write set names 'release'"
write_plan signed "$W" "$SIG"
cp "$patch" "$t/patch.keep"; printf '# touched\n' >> "$patch"
refuse "plan apply of a patch changed after it was cited" apply
says   "the blob" 'does not cite'
cp "$t/patch.keep" "$patch"
printf 'stray\n' > "$child/stray.txt"
refuse "plan apply onto uncommitted changes" apply
rm "$child/stray.txt"
is "every refusal left the child as it was" untouched
expect "plan apply" apply
says   "what was applied" '^applied: feat.shop-api.patch@'
is "the change is staged in the child" test "$(git -C "$child" diff --cached --name-only | tr '\n' ' ')" = "a.txt b.txt "
git -C "$child" -c commit.gpgsign=false commit -q -m second
refuse "plan apply of a patch made from an earlier commit" apply
says   "the commit the patch was made from" 'the patch was made from SHOP_API@'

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
printf '// the design: docs/assets/shop/2026-01-02-spec.txt — tried in .agents/scratch/named-copy\n' >> compare-ui-demo/shop/screen/config.ts
expect "prune with the name in the comparison's config" ws prune
says   "a comparison keeps its design" "^kept:    $src — by compare-ui-demo/shop/screen/config.ts"
is "a run is ignored by git" git check-ignore -q compare-ui-demo/shop/screen/runs/base/report.md
if command -v swift >/dev/null 2>&1 && command -v sips >/dev/null 2>&1 && command -v python3 >/dev/null 2>&1; then   # extract's pictures are macOS's
  python3 - "$t/2026-01-07-tall.png" <<'PY'
import sys, zlib, struct
w, h = 300, 1800   # six times as tall as wide: four parts
rows = b''.join(b'\x00' + b'\xff' * (3 * w) for _ in range(h))
def chunk(t, d): return struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
open(sys.argv[1], 'wb').write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0)) + chunk(b'IDAT', zlib.compress(rows)) + chunk(b'IEND', b''))
PY
  expect "ingest of a capture far taller than wide" ws ingest shop "$t/2026-01-07-tall.png"
  says   "the capture is cut, not shrunk" 'cut top to bottom into 4 parts'
  is "each part is a picture" test -f docs/shop/sources/2026-01-07-tall.png.p4.jpg -a ! -e docs/shop/sources/2026-01-07-tall.png.p5.jpg
  expect "check with the cut capture" ws check
fi
if command -v textutil >/dev/null 2>&1; then   # a page whose words a script draws: no text to extract, and still a document
  printf '<!doctype html><html><body><div id="app"></div><script>var spec = {};</script></body></html>\n' > "$t/2026-01-08-page.html"
  expect "ingest of a page with no text of its own" ws ingest shop "$t/2026-01-08-page.html"
  says   "its status" 'textutil, no-text'
fi
printf '%s = %s\n' password "$(printf 'x%.0s' 1 2 3 4 5 6 7 8 9 10)" > "$t/2026-01-05-notes.txt"
refuse "ingest of credential-shaped text" ws ingest shop "$t/2026-01-05-notes.txt"
is "a refused original is not kept" test ! -e docs/assets/shop/2026-01-05-notes.txt

# 8 — scratch: named by a live document, touched lately, or neither — only the last is removed
for e in old-copy new-copy named-copy; do mkdir -p ".agents/scratch/$e"; : > ".agents/scratch/$e/f"; done
touch -t 202001010000 .agents/scratch/old-copy/f .agents/scratch/old-copy .agents/scratch/named-copy/f .agents/scratch/named-copy
expect "scratch reports" ws scratch
says   "an old copy nothing names" '^remove:  old-copy '
says   "a copy touched lately" '^recent:  new-copy '
says   "a copy a comparison names" '^kept:    named-copy .* named by compare-ui-demo/shop/screen/config.ts'
is "a report removes nothing" test -d .agents/scratch/old-copy
expect "scratch --apply" ws scratch --apply
is "the old copy is gone" test ! -e .agents/scratch/old-copy
is "the others stay" test -d .agents/scratch/new-copy -a -d .agents/scratch/named-copy

# 9 — the hooks: check on what the commit holds; no AI attribution in its message, a subject of at most 72 characters
expect "a commit of a passing tree" commit "org: a fleet, a product, a signed plan"
refuse "a commit whose trailer names an AI" gc --allow-empty -m "try" -m "Co-Authored-By: Claude <noreply@example.com>"
expect "a commit with a person as co-author" gc --allow-empty -m "try" -m "Co-Authored-By: Dana Lee <dana@example.com>"
s73="$(i=0; while [ "$i" -lt 73 ]; do printf x; i=$((i+1)); done)"
refuse "a subject of 73 characters" gc --allow-empty -m "$s73"
says   "the subject cap" 'the subject is 73 characters'
expect "a subject of 72 characters" gc --allow-empty -m "${s73%x}"
expect "a subject of 30 characters in 90 bytes" gc --allow-empty -m "$(printf '字%.0s' 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30)"
expect "a subject git writes itself (a revert) may be longer" gc --allow-empty -m "Revert \"$s73\""
lines 500 >> docs/shop/core.md
refuse "a commit of a tree check fails" commit "org: over the cap"
git reset -q
printf '\nRun: make.\n' >> docs/shop/shop-api/index.md
refuse "check on a working tree with a half-written document" ws check
expect "a commit by path beside another session's half-written document" gc -m "org: the repository doc" -- docs/shop/shop-api/index.md
cp "$t/core.md" docs/shop/core.md
printf 'three\n' >> "$t/tried/a.txt"
expect "plan patch, a second stage" ws plan patch shop feat SHOP_API "$t/tried"
cite; write_plan signed "$W" "$SIG" "Amended: 2026-01-02 — stage 2: feat.shop-api.patch@000000000000"
refuse "plan apply when the newest Amended: names another blob" apply
says   "the amendment" "newest 'Amended:' line"
write_plan signed "$W" "$SIG" "Amended: 2026-01-02 — stage 2: $at"
expect "check with the amended patch" ws check
refuse "a commit by path that leaves the citing plan out" gc -m "org: stage 2" -- "$patch"
says   "what the commit would hold" 'does not cite it as it is now'
expect "the same commit with the plan" gc -m "org: stage 2" -- "$patch" "$plan"
expect "plan apply, the second stage" apply
git -C "$child" -c commit.gpgsign=false commit -q -m third

# 10 — the plan's end: plan done follows Verified:, and takes the patch and the log along
refuse "plan done on a signed plan" ws plan done shop feat
write_plan verified "$W" "$SIG" "Amended: 2026-01-02 — stage 2: $at" "Shipped: 2026-01-03 — SHOP_API@0000000" "Verified: Dana — 2026-01-04"
expect "a verified plan" ws check
expect "the commit that records Verified:" commit "org: verified"
refuse "plan apply for a closed plan" apply
expect "plan done" ws plan done shop feat
is "the plan is gone" test ! -e "$plan"
is "its patch is gone" test ! -e "$patch"
is "its log is gone" test ! -e "$log"
is "its index link is gone" test -z "$(grep -F '(plans/feat.md)' docs/shop/index.md)"
expect "check after plan done" ws check

if [ "$failed" -eq 0 ]; then echo "selftest: PASS ($pass checks)"; else echo "selftest: FAIL ($failed of $((pass+failed)) checks)" >&2; exit 1; fi
