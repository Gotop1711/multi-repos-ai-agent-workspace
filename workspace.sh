#!/usr/bin/env bash
# workspace.sh — the whole harness in one script.
#   ./workspace.sh setup                            one-time: wire the safety hook
#   ./workspace.sh clone                            rebuild the fleet from catalog/repos.yaml (a `remote: none` child with write access is created empty)
#   ./workspace.sh import <repo> <folder>           a `remote: none` child as a local reference: copy the folder (minus .git, .DS_Store), one import commit
#   ./workspace.sh cite                             the fleet as one citation line — paste it into a claim
#   ./workspace.sh restore <repo>@<sha>…            check cited commits out (bare <repo> returns to its branch)
#   ./workspace.sh doc init <product>               docs/<product>/index.md
#   ./workspace.sh doc add <product> <name>         a module docs/<product>/<name>.md — or, when <name> is a manifest repo id lowercased, docs/<product>/<name>/index.md
#   ./workspace.sh doc rm <product> <name>          remove it and its link in index.md
#   ./workspace.sh plan new <product> <feature>     docs/<product>/plans/<feature>.md (draft), linked in index.md
#   ./workspace.sh plan list <product>              every plan's state and date, read from its header — the index says what a plan is for, never where it stands
#   ./workspace.sh plan patch <product> <feature> <repo> <dir>   the plan's exact change to one repository: the child's HEAD against the tried copy <dir>, as docs/<product>/plans/<feature>.<repo>.patch
#   ./workspace.sh plan apply <product> <feature> <repo>   write that change to the child — the one way a child is written: refused without Signed:, outside Writes: and its branch, or when the patch is not the blob the plan cites
#   ./workspace.sh plan done <product> <feature>    remove a verified or abandoned plan with its patches, its session logs and the sources only it used
#   ./workspace.sh plan rm <product> <feature> [--force]   the same for a plan in any state (--force for a signed or shipped one)
#   ./workspace.sh compare-ui-demo new <product> <feature>  compare-ui-demo/<product>/<feature>/: config.ts, demo-tokens.md, acceptance.md — a built page against its runnable design, apart from docs/
#   ./workspace.sh compare-ui-demo run <product> <feature> [<run> [<earlier run>]] [--demo <html|url>]   measure it with tools/compare-ui-demo (needs node) into its gitignored runs/<run>/ — --demo: another design than config.ts names, a path from here or a URL; rm removes the comparison
#   ./workspace.sh ingest <product> <file>…         REPO=<id>: copy a document to docs/assets/<product>/[<repo>/] (gitignored), extract its text — and a capped picture of each image page — to docs/<product>/[<repo>/]sources/
#   ./workspace.sh extract <product> docs/assets/<product>/[<repo>/]<file>…   re-extract a stored original (OCR_LANGS=<bcp47,…>, default zh-Hant,en-US; a page with a figure or little text keeps a picture and its OCR; IMAGES=<file>:<pages> adds pages)
#   ./workspace.sh prune [--apply]                  derivatives nothing cites and orphan originals; --apply removes them
#   ./workspace.sh scratch [--apply]                what .agents/scratch/ holds: named by an open plan or a comparison, touched lately, or neither; --apply removes the last kind
#   ./workspace.sh check                            structure, caps, plans, comparisons, derivatives, parties (session-init / pre-commit)
# Plain bash (macOS 3.2 ok), zero dependencies — extract alone uses macOS textutil, swift (PDFKit, Vision) and python3; compare-ui-demo run, node.
set -u
cd "$(dirname "$0")" || exit 1
MANIFEST="catalog/repos.yaml"
ASSETS="docs/assets"        # originals: docs/assets/<product>/[<repo>/]<YYYY-MM-DD-slug.ext>, gitignored, never committed
CAP_INDEX=180; CAP_MODULE=400; CAP_REPO=100; CAP_PLAN=450; CAP_LOG=40; CAP_CHANGELOG=60; CAP_COMPARE=400   # line caps check enforces, counted wrapped at 100 columns (AGENTS.md › Documents)
IMG_BYTES=204800; IMG_PX=1600   # a picture derivative sources/<name>.p<N>.jpg: the one binary git keeps — at most 200 KiB, 1600 px on the long side
tmp=""; ocr=""; pdfimg=""; ocrmerge=""; render=""; ooxml=""; pats=""; slice=""; cutdir=""; trap 'rm -f "$tmp" "$ocr" "$pdfimg" "$ocrmerge" "$render" "$ooxml" "$pats" "$slice"; [ -z "$cutdir" ] || rm -rf "$cutdir"' EXIT

entries() { # one line per repo: id|path|remote|branch|access|product
  awk '
    function flush() { if (id != "") print id "|" path "|" remote "|" branch "|" access "|" product }
    /^- id:/                       { flush(); id=$3; path=""; remote=""; branch=""; access=""; product="" }
    /^[[:space:]]+path:/           { path=$2 }
    /^[[:space:]]+remote:/         { remote=$2 }
    /^[[:space:]]+default_branch:/ { branch=$2 }
    /^[[:space:]]+access:/         { access=$2 }
    /^[[:space:]]+product:/        { product=$2 }
    END                            { flush() }
  ' "$MANIFEST"
}
repo_sub()  { printf '%s' "$1" | tr 'A-Z_' 'a-z-'; }          # manifest id → its folder name: lowercase, '_' → '-' (MY_API → my-api)
repo_subs() { entries | cut -d'|' -f1 | tr 'A-Z_' 'a-z-'; }   # every permitted repository folder below docs/<product>/, one per line
ID_RE='^[a-z0-9]+(-[a-z0-9]+)*$'

# parties (AGENTS.md › Boilerplate and organizations): an organization's content is this closed list; every other path is boilerplate
ORG_RE='^(catalog/[^/]*[.]yaml|docs/.*|compare-ui-demo/.*|[.]agents/memory/sessions/[^/]*)$'
BOILERPLATE_RE='^[.]agents/memory/sessions/(TEMPLATE[.]md|[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-[a-z0-9]*-workspace--.*)$'
party() { awk -v want="$1" -v o="$ORG_RE" -v b="$BOILERPLATE_RE" '{ p = ($0 ~ o && $0 !~ b) ? "org" : "boilerplate" } p == want'; }   # paths on stdin → those of one party

# document layer: a derivative docs/<product>/[<repo>/]sources/<name>.md is needed only while a LIVE document under docs/ outside
# sources/ names it — logs are journey; a plan carrying Verified:/Abandoned: is history, a shipped one still waits for its owner. Shared by check, prune and plan done.
# No `case` inside these: under bash 3.2 a case pattern's ')' closes an enclosing $( ).
derivatives() { find docs -type f -path '*/sources/*' -name '*.md' 2>/dev/null | grep -v '^docs/assets/' | sort; }
images_of() { for i in "${1%.md}".p[0-9]*.jpg; do [ -f "$i" ] && echo "$i"; done; }   # derivative → its picture files (sources/<name>.p<N>.jpg)
pictures() { find docs -type f -path '*/sources/*' ! -name '*.md' 2>/dev/null | grep -v '^docs/assets/' | sort; }   # everything under sources/ that is not text
orig_of() { r="${1#docs/}"; r="${r%.md}"; printf '%s/%s\n' "$ASSETS" "$(printf '%s' "$r" | sed 's|/sources/|/|')"; }   # derivative → its original
keepers() { # $1 = derivative → one "<document> › <nearest heading above the citation>" per live citing document; a comparison (compare-ui-demo/) cites it by its name or by its original's
  name="$(basename "$1")"
  # sources/, the originals and a comparison's runs/ cite nothing: skipped, not read and then dropped — check asks this once per derivative
  { grep -rlF --include='*.md' --exclude-dir=sources --exclude-dir=assets "$name" docs 2>/dev/null | grep -v '/sources/'; grep -rlF --exclude-dir=runs "${name%.md}" compare-ui-demo 2>/dev/null | grep -v '/runs/'; } | sort | while read -r d; do
    if [ "${d%/plans/*}" != "$d" ] && grep -qE '^(Verified|Abandoned):' "$d"; then continue; fi
    pat="$name"; [ "${d#compare-ui-demo/}" = "$d" ] || pat="${name%.md}"
    awk -v pat="$pat" -v d="$d" '/^#+ /{h=$0} index($0,pat){print d " › " (h==""?"(before the first heading)":substr(h,1,72))}' "$d" | awk '!seen[$0]++'
  done
}
unref_derivatives() { derivatives | while read -r f; do keepers "$f" | grep -q . || echo "$f"; done; }
orphan_originals() { # an original no derivative names; a product with no docs/<product>/ on this branch is another branch's — left alone
  [ -d "$ASSETS" ] || return 0
  find "$ASSETS" -type f ! -name .DS_Store | sort | while read -r o; do
    r="${o#$ASSETS/}"; p="${r%%/*}"; [ -d "docs/$p" ] || continue; rest="${r#*/}"
    if [ "${rest#*/}" != "$rest" ]; then d="docs/$p/${rest%%/*}/sources/${rest#*/}.md"; else d="docs/$p/sources/$rest.md"; fi
    [ -f "$d" ] || echo "$o"
  done
}
prune_run() { # $1 = 1 to remove (git rm the derivative — rm if never committed — and rm its original; rm orphans), 0 to report
  derivatives | while read -r f; do
    k="$(keepers "$f")"
    if [ -n "$k" ]; then
      [ "$1" -eq 1 ] || printf '%s\n' "$k" | sed "s|^|kept:    $f — by |"
    else
      o="$(orig_of "$f")"
      if [ "$1" -eq 1 ]; then
        images_of "$f" | while read -r i; do rm_tracked "$i" >/dev/null && echo "removed: $i"; done
        if git ls-files --error-unmatch -- "$f" >/dev/null 2>&1; then git rm -q -- "$f" && echo "removed: $f"; else rm -- "$f" && echo "removed: $f (never committed)"; fi
        [ -e "$o" ] && rm -- "$o" && echo "removed: $o"
      else
        echo "remove:  $f — no live document cites it (with its original $o)"
      fi
    fi
  done
  orphan_originals | while read -r o; do
    if [ "$1" -eq 1 ]; then rm -- "$o" && echo "removed: $o (orphan)"; else echo "remove:  $o — an orphan (no derivative)"; fi
  done
}

# index.md links: one line per module / repository / plan under its '## ' section, kept by doc add/rm and plan new/done
index_link() { # $1 index, $2 section title, $3 line — appended after the section's last non-blank line (section created at the end if absent)
  grep -qxF -- "$3" "$1" && return 0
  n="$(awk -v sec="## $2" '$0==sec{insec=1; last=NR; next} insec && /^## /{exit} insec && NF{last=NR} END{print last+0}' "$1")"
  if [ "$n" -eq 0 ]; then printf '\n## %s\n%s\n' "$2" "$3" >> "$1"; else awk -v n="$n" -v line="$3" '{print} NR==n{print line}' "$1" > "$1.tmp" && mv "$1.tmp" "$1"; fi
}
index_unlink() { awk -v t="($2)" 'index($0,t)==0' "$1" > "$1.tmp" && mv "$1.tmp" "$1"; }   # $1 index, $2 link target
plan_remove() { # $1 product, $2 feature, $3 plan file — the plan, its index link, its patches, its session logs, then the sources only it used; reports what stays
  used="$(derivatives | while read -r d; do grep -qF "$(basename "$d")" "$3" && echo "$d"; done)"
  rm_tracked "$3" || exit 1; index_unlink "docs/$1/index.md" "plans/$2.md"
  for x in "docs/$1/plans/$2".*.patch; do [ -f "$x" ] && { rm_tracked "$x" || exit 1; }; done
  for l in .agents/memory/sessions/*-"$1--$2".md; do [ -f "$l" ] && { rm_tracked "$l" || exit 1; }; done
  prune_run 1
  printf '%s\n' "$used" | while read -r d; do [ -n "$d" ] && [ -f "$d" ] && keepers "$d" | sed "s|^|kept:    $d — still cited by |"; done
  echo "plan $2 removed; git keeps everything (git log -- docs/$1/plans/$2.md); commit with the closeout"
}
rm_tracked() { # a tracked path must be committed as it stands before it goes: git rm refuses local modifications, and so do we — nothing is printed as removed that was not
  if git ls-files --error-unmatch -- "$1" >/dev/null 2>&1; then git rm -q -r -- "$1" || { echo "FAIL: $1 not removed — commit it first (the closeout commit), then retry" >&2; return 1; }
  else rm -r -- "$1" || return 1; fi
  echo "removed: $1"
}

cmd="${1:-help}"
case "$cmd" in clone|import|cite|restore|check|extract|ingest|doc|plan)
  [ -f "$MANIFEST" ] || { echo "FAIL: $MANIFEST missing" >&2; exit 1; }
esac

case "$cmd" in

setup)
  git config core.hooksPath .githooks
  echo "hooks wired: every commit now runs './workspace.sh check' first, and one whose message attributes the work to an AI, or whose subject is over 72 characters, is refused."
  bash "$0" check || true
  echo
  echo "next steps:"
  if grep -qE '^- id:' "$MANIFEST" 2>/dev/null; then
    echo "  1. ./workspace.sh clone                 # fleet appears under projects/"
  else
    echo "  1. edit catalog/repos.yaml              # declare your child repos, access levels and products"
    echo "  2. ./workspace.sh clone                 # fleet appears under projects/"
  fi
  echo "  3. ./workspace.sh doc init <product>    # docs/<product>/index.md — then doc add <product> <module|repo>"
  echo "  •  ./workspace.sh ingest <product> <files>   # documents become agent-readable text (and small pictures of image pages) under docs/<product>/[<repo>/]sources/"
  git remote | grep -q . \
    || echo "  •  add a PRIVATE remote for this repo and push — its memory must survive a dead disk"
  ;;
clone)
  tmp="$(mktemp)"; entries > "$tmp"
  if [ ! -s "$tmp" ]; then
    echo "nothing to clone yet — add your repos to catalog/repos.yaml first."
    exit 0
  fi
  fail=0
  while IFS='|' read -r id path remote branch access product; do   # all six fields, or the last one swallows the rest
    [ -n "$id" ] || continue
    if [ "$remote" = none ]; then   # no upstream: this disk holds the only copy (AGENTS.md, first section)
      if [ -d "$path/.git" ]; then echo "[$id] present — no upstream, this disk holds the only copy"
      elif [ "$access" = write ]; then
        git init --quiet -b "$branch" "$path" && echo "[$id] created empty at $path on $branch — no upstream; its first commit is a signed plan's" \
          || { echo "[$id] INIT FAILED" >&2; fail=$((fail+1)); }
      else echo "[$id] MISSING — a local reference cannot be rebuilt: ./workspace.sh import $id <folder>" >&2; fail=$((fail+1)); fi
      continue
    fi
    if [ -d "$path/.git" ]; then echo "[$id] already cloned"
    elif refs="$(git ls-remote "$remote" 2>/dev/null </dev/null)" && [ -z "$refs" ]; then   # an upstream that exists and holds nothing has no branch to clone
      git init --quiet -b "$branch" "$path" && git -C "$path" remote add origin "$remote" \
        && echo "[$id] upstream is empty — created at $path on $branch, origin set; its first commit is a signed plan's" \
        || { echo "[$id] INIT FAILED — continuing with the rest" >&2; fail=$((fail+1)); continue; }
    else
      echo "[$id] cloning $remote → $path"
      git clone --quiet --branch "$branch" "$remote" "$path" \
        || { echo "[$id] CLONE FAILED — continuing with the rest" >&2; fail=$((fail+1)); continue; }
    fi
    if [ "$access" = "read-only" ]; then
      git -C "$path" remote set-url --push origin DISALLOWED_READ_ONLY
      echo "[$id] read-only → push disabled"
    elif [ "$(git -C "$path" remote get-url --push origin 2>/dev/null)" = "DISALLOWED_READ_ONLY" ]; then
      git -C "$path" remote set-url --push origin "$remote"
      echo "[$id] access upgraded → push re-enabled"
    fi
  done < "$tmp"
  [ "$fail" -eq 0 ] && echo "fleet complete." || { echo "$fail repo(s) failed to clone." >&2; exit 1; }
  ;;

import)   # a folder becomes a local reference child: the one commit a read-only child without upstream ever gets — run it on the owner's word
  id="${2:-}"; src="${3:-}"
  [ -n "$id" ] && [ -d "$src" ] || { echo "usage: workspace.sh import <repo> <folder>   # <repo> = a manifest id with remote: none; the folder is copied as it is, minus .git and .DS_Store" >&2; exit 1; }
  tmp="$(mktemp)"; entries > "$tmp"
  path="$(awk -F'|' -v id="$id" '$1==id{print $2; exit}' "$tmp")"; remote="$(awk -F'|' -v id="$id" '$1==id{print $3; exit}' "$tmp")"
  branch="$(awk -F'|' -v id="$id" '$1==id{print $4; exit}' "$tmp")"
  [ -n "$path" ] || { echo "[$id] not in the manifest" >&2; exit 1; }
  [ "$remote" = none ] || { echo "[$id] has an upstream ($remote) — ./workspace.sh clone rebuilds it; import is for remote: none" >&2; exit 1; }
  [ ! -e "$path" ] || { echo "[$id] $path exists — import fills an empty path only (move it away first)" >&2; exit 1; }
  mkdir -p "$path" && (cd "$src" && tar --exclude .git --exclude .DS_Store -cf - .) | (cd "$path" && tar -xf -) \
    || { echo "[$id] COPY FAILED" >&2; rm -rf "$path"; exit 1; }
  git init --quiet -b "$branch" "$path" && git -C "$path" add -A || { echo "[$id] INIT FAILED" >&2; exit 1; }
  n="$(git -C "$path" diff --cached --name-only | wc -l | tr -d ' ')"
  hits="$(git -C "$path" grep --cached -I -i -l -E '(password|passwd|secret|api[_-]?key|access[_-]?token|bearer)[[:space:]]*[:=][[:space:]]*[^[:space:]<[]{8,}' 2>/dev/null | head -5 | tr '\n' ' ')"
  [ -z "$hits" ] || echo "warn: [$id] credential-shaped text in: ${hits}— the child's own file, gitignored here; report its location, never its value" >&2
  git -C "$path" commit --quiet -m "import: $(basename "$src") — $n files, no upstream" \
    && echo "[$id] imported $n file(s) as $id@$(git -C "$path" rev-parse --short HEAD) on $branch — no upstream, this disk and the source folder hold the only copies" \
    || { echo "[$id] COMMIT FAILED (git identity set?)" >&2; exit 1; }
  ;;

cite)
  tmp="$(mktemp)"; entries > "$tmp"
  [ -s "$tmp" ] || { echo "manifest has no repos — edit catalog/repos.yaml first" >&2; exit 1; }
  line=""
  while IFS='|' read -r id path remote branch access product; do   # all six fields, or the last one swallows the rest
    [ -n "$id" ] || continue
    [ -d "$path/.git" ] || { echo "[$id] not cloned — run ./workspace.sh clone" >&2; exit 1; }
    [ -z "$(git -C "$path" status --porcelain)" ] \
      || echo "warn: [$id] has local changes — its HEAD does not describe what you are reading" >&2
    line="$line $id@$(git -C "$path" rev-parse --short HEAD 2>/dev/null || echo unborn)"   # unborn: created empty, no commit yet
  done < "$tmp"
  echo "${line# }"
  ;;

restore)
  shift
  if [ "$#" -eq 0 ]; then
    echo "usage: workspace.sh restore <repo>@<sha> [...]   # paste a finding's citations" >&2
    echo "       workspace.sh restore <repo> [...]         # back to the manifest branch" >&2
    exit 1
  fi
  tmp="$(mktemp)"; entries > "$tmp"
  fail=0
  # $* unquoted on purpose: a whole citation line pasted as ONE argument
  # (quotes, or a zsh variable) still splits into tokens
  for token in $*; do
    case "$token" in
      *sources/*@*) echo "[$token] is a document citation — read it with: git show ${token#*@}" >&2; continue ;;
      */*|p.[0-9]*|L[0-9]*) continue ;;   # file / symbol locators on a pasted finding line
    esac
    id="${token%%@*}"; sha=""; [ "$token" != "$id" ] && sha="${token#*@}"
    path="$(awk -F'|' -v id="$id" '$1==id{print $2; exit}' "$tmp")"
    branch="$(awk -F'|' -v id="$id" '$1==id{print $4; exit}' "$tmp")"
    [ -n "$path" ] || { echo "[$id] not in the manifest" >&2; fail=$((fail+1)); continue; }
    [ -d "$path/.git" ] || { echo "[$id] not cloned — run ./workspace.sh clone" >&2; fail=$((fail+1)); continue; }
    git -C "$path" rev-parse --verify --quiet HEAD >/dev/null || { echo "[$id] has no commits yet — nothing to restore"; continue; }
    if [ -n "$(git -C "$path" status --porcelain)" ]; then
      echo "[$id] has local changes — NOT touching it" >&2; fail=$((fail+1)); continue
    fi
    if [ -n "$sha" ]; then
      git -C "$path" checkout --quiet --detach "$sha" 2>/dev/null \
        && echo "[$id] → $sha (detached; './workspace.sh restore $id' returns to $branch)" \
        || { echo "[$id] RESTORE FAILED (sha $sha unreachable — history rewritten upstream?)" >&2; fail=$((fail+1)); }
    else
      git -C "$path" checkout --quiet "$branch" && echo "[$id] → $branch" \
        || { echo "[$id] RESTORE FAILED (branch $branch)" >&2; fail=$((fail+1)); }
    fi
  done
  [ "$fail" -eq 0 ] || { echo "restore: $fail repo(s) not restored." >&2; exit 1; }
  ;;

doc)
  sub="${2:-}"; p="${3:-}"; name="${4:-}"
  usage="usage: workspace.sh doc init <product> | doc add <product> <module|repo> | doc rm <product> <module|repo>"
  printf '%s' "$p" | grep -qE "$ID_RE" || { echo "$usage" >&2; exit 1; }
  idx="docs/$p/index.md"
  case "$sub" in
  init)
    [ "$#" -eq 3 ] || { echo "$usage" >&2; exit 1; }
    [ ! -f "$idx" ] || { echo "$idx exists"; exit 0; }
    mkdir -p "docs/$p"
    { printf '# %s\n\n<!-- one paragraph: what the product is and does; every fact cites <repo>@<sha> path:line — ./workspace.sh cite -->\n\n## Modules\n\n## Repositories\n\n## Plans\n' "$p"; } > "$idx"
    echo "created: $idx — next: './workspace.sh doc add $p <module>' and './workspace.sh doc add $p <repo>' (a manifest id lowercased: $(repo_subs | tr '\n' ' '))"
    ;;
  add)
    [ "$#" -eq 4 ] && printf '%s' "$name" | grep -qE "$ID_RE" || { echo "$usage" >&2; exit 1; }
    [ -f "$idx" ] || { echo "FAIL: $idx missing — './workspace.sh doc init $p' first" >&2; exit 1; }
    case "$name" in index|plans|sources|assets) echo "FAIL: '$name' is reserved" >&2; exit 1 ;; esac
    if repo_subs | grep -qxF "$name"; then
      f="docs/$p/$name/index.md"; [ ! -f "$f" ] || { echo "$f exists"; exit 0; }
      id="$(entries | cut -d'|' -f1 | while read -r i; do [ "$(repo_sub "$i")" = "$name" ] && echo "$i"; done | head -1)"
      mkdir -p "docs/$p/$name"
      printf '# %s / %s\n\nRepository `%s` (catalog/repos.yaml). <!-- run · test · entry points · storage · integration with the other repositories; cite %s@<sha> path:line -->\n' "$p" "$name" "$id" "$id" > "$f"
      index_link "$idx" Repositories "- [$name]($name/index.md) — "
    else
      f="docs/$p/$name.md"; [ ! -f "$f" ] || { echo "$f exists"; exit 0; }
      printf '# %s / %s\n\n<!-- one subsystem: what it is and how it works; facts only, each cited <repo>@<sha> path:line; ≤ %s lines -->\n' "$p" "$name" "$CAP_MODULE" > "$f"
      index_link "$idx" Modules "- [$name]($name.md) — "
    fi
    echo "created: $f — linked in $idx (write the one-line summary after the dash)"
    ;;
  rm)
    [ "$#" -eq 4 ] && printf '%s' "$name" | grep -qE "$ID_RE" || { echo "$usage" >&2; exit 1; }
    if [ -d "docs/$p/$name" ]; then
      [ -z "$(find "docs/$p/$name/sources" -type f 2>/dev/null)" ] || { echo "FAIL: docs/$p/$name/sources/ still holds documents — cite them elsewhere or './workspace.sh prune --apply' first" >&2; exit 1; }
      rm_tracked "docs/$p/$name"; index_unlink "$idx" "$name/index.md"
    elif [ -f "docs/$p/$name.md" ]; then
      rm_tracked "docs/$p/$name.md"; index_unlink "$idx" "$name.md"
    else echo "FAIL: neither docs/$p/$name.md nor docs/$p/$name/" >&2; exit 1; fi
    echo "unlinked in $idx — commit with the closeout (git keeps the text)"
    ;;
  *) echo "$usage" >&2; exit 1 ;;
  esac
  ;;

plan)
  sub="${2:-}"; p="${3:-}"; feat="${4:-}"
  usage="usage: workspace.sh plan new <product> <feature> | plan list <product> | plan patch <product> <feature> <repo> <dir> | plan apply <product> <feature> <repo> | plan done <product> <feature> | plan rm <product> <feature> [--force]"
  if [ "$sub" = list ]; then   # where every plan stands, from its header: the index holds a plan's link and what it is for, written once
    { [ "$#" -eq 3 ] && printf '%s' "$p" | grep -qE "$ID_RE"; } || { echo "usage: workspace.sh plan list <product>" >&2; exit 1; }
    [ -f "docs/$p/index.md" ] || { echo "FAIL: docs/$p/index.md missing — './workspace.sh doc init $p' first" >&2; exit 1; }
    for pl in "docs/$p/plans/"*.md; do
      [ -f "$pl" ] || continue; feat="$(basename "$pl" .md)"
      hdr="$(awk 'NR>1 && /^## /{exit} {print}' "$pl")"; st="$(printf '%s\n' "$hdr" | sed -n 's/^Status: //p' | head -1)"
      o=9; key=Signed
      [ "$st" = draft ] && o=1; [ "$st" = signed ] && o=2
      [ "$st" = shipped ] && { o=3; key=Shipped; }; [ "$st" = verified ] && { o=4; key=Verified; }; [ "$st" = abandoned ] && { o=5; key=Abandoned; }
      since="$(printf '%s\n' "$hdr" | grep "^$key: " | tail -1 | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' | head -1)"
      what="$(grep -F "(plans/$feat.md)" "docs/$p/index.md" | head -1 | awk '{ i = index($0, ") — "); print (i ? substr($0, i + length(") — ")) : "") }')"
      printf '%s|%s|%s|%s|%s\n' "$o" "${st:-?}" "${since:--}" "$feat" "$what"
    done | sort -t'|' -k1,1n -k3,3 -k4,4 | awk -F'|' '
      { printf "%-9s %-10s  %s%s\n", $2, $3, $4, ($5 == "" ? "" : " — " $5); n[$2]++; if (!($2 in seen)) { seen[$2]; order[++k] = $2 } }
      END { if (!k) { print "plans: none"; exit } line = "plans:"; for (i = 1; i <= k; i++) line = line (i > 1 ? "," : "") " " n[order[i]] " " order[i]; print line (("shipped" in n) ? " — shipped ones await the owner'"'"'s Verified:" : "") }'
    exit 0
  fi
  force=0; [ "${5:-}" = "--force" ] && [ "$sub" = rm ] && force=1
  { [ "$#" -eq 4 ] || { [ "$#" -eq 5 ] && [ "$force" -eq 1 ]; } || { [ "$#" -eq 6 ] && [ "$sub" = patch ]; } || { [ "$#" -eq 5 ] && [ "$sub" = apply ]; }; } && printf '%s' "$p" | grep -qE "$ID_RE" && printf '%s' "$feat" | grep -qE "$ID_RE" || { echo "$usage" >&2; exit 1; }
  idx="docs/$p/index.md"; f="docs/$p/plans/$feat.md"
  [ -f "$idx" ] || { echo "FAIL: $idx missing — './workspace.sh doc init $p' first" >&2; exit 1; }
  case "$sub" in
  new)
    [ ! -f "$f" ] || { echo "$f exists"; exit 0; }
    mkdir -p "docs/$p/plans"
    { printf '# %s — %s\n\nStatus: draft\n\n' "$p" "$feat"
      printf '## Goal\n<!-- what will be true when this ships, in one paragraph; cite what it rests on -->\n\n'
      printf '## Writes\n<!-- the repositories and branches it changes; at signing the owner adds, in the header above: "Writes: <REPO> (<branch>)" and "Signed: <name> — <YYYY-MM-DD>" -->\n\n'
      printf '## Steps\n<!-- the commits, in order; tests -->\n\n## Done when\n<!-- what the owner checks before writing "Verified: <name>" -->\n'; } > "$f"
    index_link "$idx" Plans "- [$feat](plans/$feat.md) — "
    echo "created: $f (draft) — linked in $idx; ≤ $CAP_PLAN lines"
    ;;
  patch)   # what a plan will write to one repository, exactly: the child's HEAD against a copy where the change was made and tried — the plan cites the file's blob, and after Signed: the child is written by `git apply` of it
    id="${5:-}"; dir="${6:-}"
    [ "$#" -eq 6 ] && [ -d "$dir" ] || { echo "$usage   (<repo> = a manifest id; <dir> = the tried copy, the repository's tree as it will be, its .gitignore included)" >&2; exit 1; }
    [ -f "$f" ] || { echo "FAIL: no plan $f — './workspace.sh plan new $p $feat' first" >&2; exit 1; }
    path="$(entries | awk -F'|' -v id="$id" '$1==id{print $2}')"
    [ -n "$path" ] && git -C "$path" rev-parse --git-dir >/dev/null 2>&1 || { echo "FAIL: '$id' is not a cloned repository of $MANIFEST" >&2; exit 1; }
    [ -z "$(git -C "$path" status --porcelain 2>/dev/null)" ] || echo "warn: [$id] has uncommitted changes — the patch is against its HEAD commit, not its working tree" >&2
    sha="$(git -C "$path" rev-parse --short HEAD)" || exit 1
    out="docs/$p/plans/$feat.$(repo_sub "$id").patch"; work="$(mktemp -d)"
    tg() { git --git-dir="$work/.git" -c user.name=workspace -c user.email=workspace@localhost -c commit.gpgsign=false -c core.hooksPath=/dev/null -c core.autocrlf=false "$@"; }
    die() { echo "FAIL: $*" >&2; rm -rf "$work"; exit 1; }
    # a throwaway repository: HEAD's tree as its one commit, then the copy staged over it — the copy's own .gitignore keeps dependencies and build output out; the child is only read
    git init -q "$work" && git -C "$path" archive HEAD | tar -x -C "$work" || die "could not read $id@$sha"
    ( cd "$work" && tg add -A -f . && tg commit -q -m base ) || die "could not stage $id@$sha"
    ( cd "$dir" && tg --work-tree=. add -A . ) || die "could not stage $dir"
    want="$(tg write-tree)"
    [ -n "$(tg diff --cached --name-only HEAD)" ] || die "$dir equals $id@$sha — nothing to patch"
    bin="$(tg diff --cached --numstat HEAD | awk -F'\t' '$1=="-"{print $3}' | tr '\n' ' ')"
    [ -z "$bin" ] || die "binary file(s) in the change: $bin— a patch is text"
    { printf '# %s/%s — %s@%s → the tried copy. Made by ./workspace.sh plan patch; never edited by hand.\n' "$p" "$feat" "$id" "$sha"
      printf '# After Signed:  ./workspace.sh plan apply %s %s %s\n' "$p" "$feat" "$id"
      tg diff --cached --no-color --no-ext-diff -M HEAD; } > "$out.tmp"
    # the file must rebuild the copy from HEAD, or it is not the exact change
    tg read-tree HEAD && tg apply --cached "$out.tmp" 2>/dev/null && [ "$(tg write-tree)" = "$want" ] || { rm -f "$out.tmp"; die "the patch does not rebuild $dir from $id@$sha"; }
    [ "$(wc -c < "$out.tmp" | tr -d ' ')" -le 1048576 ] || { rm -f "$out.tmp"; die "the patch is over 1 MiB — is $dir's .gitignore there, and its build output left out?"; }
    mv "$out.tmp" "$out"
    echo "written: $out — $id@$sha → $dir:$(tg diff --shortstat HEAD "$want")"
    tg diff --no-color --stat=100 HEAD "$want" | sed '$d; s/^/  /'
    rm -rf "$work"
    echo "cite it where the plan's Steps name the change: \`$(basename "$out")@$(git hash-object "$out" | cut -c1-12)\`"
    ;;
  apply)   # the one way a child is written (AGENTS.md › Plans and the signature gate): the plan's patch, after the gate is checked rather than remembered
    id="${5:-}"
    [ -f "$f" ] || { echo "FAIL: no plan $f" >&2; exit 1; }
    no() { echo "FAIL: plan apply $p $feat $id — $*; nothing was written" >&2; exit 1; }
    hdr="$(awk 'NR>1 && /^## /{exit} {print}' "$f")"
    printf '%s\n' "$hdr" | grep -q '^Signed: [^[:space:]]' || no "the plan has no 'Signed:' line: its owner signs it first"
    printf '%s\n' "$hdr" | grep -qE '^(Verified|Abandoned): ' && no "the plan is closed (Verified: or Abandoned:): a further change is a new plan"
    row="$(entries | awk -F'|' -v id="$id" '$1==id')"; path="$(printf '%s' "$row" | cut -d'|' -f2)"
    [ -n "$path" ] || no "'$id' is not a manifest repo id"
    [ "$(printf '%s' "$row" | cut -d'|' -f5)" != read-only ] || no "$id is read-only in $MANIFEST"
    w="$(printf '%s\n' "$hdr" | sed -n 's/^Writes: //p' | head -1 | tr ',' '\n' | awk -v id="$id" '$1==id { b=$2; gsub(/[()]/,"",b); print "in " b; exit }')"
    [ -n "$w" ] || no "$id is not in the plan's 'Writes:' line: a change outside the write set is a new plan"
    branch="${w#in }"; [ -n "$branch" ] || no "the plan's 'Writes:' names no branch for $id: 'Writes: $id (<branch>)'"
    git -C "$path" rev-parse --git-dir >/dev/null 2>&1 || no "$path is not a repository ('./workspace.sh clone')"
    here="$(git -C "$path" symbolic-ref --quiet --short HEAD 2>/dev/null || echo "a detached HEAD")"
    [ "$here" = "$branch" ] || no "$path is on '$here', the write set names '$branch': a branch is made or switched on the owner's word"
    [ -z "$(git -C "$path" status --porcelain)" ] || no "$path has uncommitted changes: the patch is the whole change, onto a clean tree"
    pt="docs/$p/plans/$feat.$(repo_sub "$id").patch"; b="$(basename "$pt")"
    [ -f "$pt" ] || no "no $pt ('./workspace.sh plan patch $p $feat $id <tried copy>' makes it)"
    blob="$(git hash-object "$pt" | cut -c1-12)"
    grep -qF "$b@$blob" "$f" || no "the plan does not cite $b@$blob: the patch changed after it was cited"
    last="$(printf '%s\n' "$hdr" | grep '^Amended: ' | grep -F "$b@" | tail -1)"
    [ -z "$last" ] || printf '%s' "$last" | grep -qF "$b@$blob" || no "the newest 'Amended:' line that names $b is for another blob: a later patch is cited anew under its own 'Amended:' line"
    from="$(sed -n '1s/^#[^@]*@\([0-9a-f]\{4,\}\) .*/\1/p' "$pt")"
    [ -n "$from" ] && [ "$(git -C "$path" rev-parse --verify --quiet "$from^{commit}" 2>/dev/null)" = "$(git -C "$path" rev-parse --verify --quiet HEAD 2>/dev/null)" ] \
      || no "the patch was made from $id@${from:-?} and $path is at $(git -C "$path" rev-parse --short HEAD 2>/dev/null || echo unborn): make it again from the tried copy ('plan patch')"
    tmp="$(mktemp)"
    git -C "$path" apply --check --index "$PWD/$pt" 2>"$tmp" || no "git apply refused it ($(head -2 "$tmp" | tr '\n' ' '))"
    git -C "$path" apply --index "$PWD/$pt" || no "git apply failed"
    echo "applied: $b@$blob → $path on $branch, staged and not committed:$(git -C "$path" diff --cached --shortstat)"
    echo "the commit in $path waits for the owner's word; then the plan's 'Shipped: <YYYY-MM-DD> — $id@<sha>' line"
    ;;
  done)
    [ -f "$f" ] || { echo "FAIL: no plan $f" >&2; exit 1; }
    st="$(awk 'NR>1 && /^## /{exit} {print}' "$f" | sed -n 's/^Status: //p' | head -1)"
    [ "$st" = verified ] || [ "$st" = abandoned ] || { echo "FAIL: $f is '$st' — 'plan done' follows the owner's Verified: (or an Abandoned:) line; 'plan rm' removes a plan in any state" >&2; exit 1; }
    [ -z "$(git status --porcelain -- "$f" "$idx" .agents/memory/sessions)" ] || { echo "FAIL: uncommitted changes in $f, $idx or the session logs — commit them first (your Verified: line is part of the record), then 'plan done'" >&2; exit 1; }
    echo "plan done: $p--$feat ($st) — its result must already be in docs/$p/ (modules, repo docs)"
    plan_remove "$p" "$feat" "$f"
    ;;
  rm)
    [ -f "$f" ] || { echo "FAIL: no plan $f" >&2; exit 1; }
    st="$(awk 'NR>1 && /^## /{exit} {print}' "$f" | sed -n 's/^Status: //p' | head -1)"
    if [ "$st" = signed ] || [ "$st" = shipped ]; then
      [ "$force" -eq 1 ] || { echo "FAIL: $f is '$st' — child-repo work may exist under its signature; prefer an Abandoned: line and 'plan done' (keeps the record), or --force to remove it anyway" >&2; exit 1; }
    fi
    [ -z "$(git status --porcelain -- "$f" "$idx" .agents/memory/sessions)" ] || { echo "FAIL: uncommitted changes in $f, $idx or the session logs — commit them first, then 'plan rm'" >&2; exit 1; }
    echo "plan rm: $p--$feat ($st$([ "$force" -eq 1 ] && echo ", forced"))"
    plan_remove "$p" "$feat" "$f"
    ;;
  *) echo "$usage" >&2; exit 1 ;;
  esac
  ;;

compare-ui-demo)
  # a built page against the runnable design it was built from (AGENTS.md › A design that runs): its working papers live apart from docs/
  sub="${2:-}"; p="${3:-}"; feat="${4:-}"; d="compare-ui-demo/$p/$feat"
  usage="usage: workspace.sh compare-ui-demo new <product> <feature> | compare-ui-demo run <product> <feature> [<run> [<earlier run>]] [--demo <html|url>] | compare-ui-demo rm <product> <feature>"
  [ "$#" -ge 4 ] && printf '%s' "$p" | grep -qE "$ID_RE" && printf '%s' "$feat" | grep -qE "$ID_RE" || { echo "$usage" >&2; exit 1; }
  case "$sub" in
  new)
    [ "$#" -eq 4 ] || { echo "$usage" >&2; exit 1; }
    [ -f "docs/$p/index.md" ] || { echo "FAIL: docs/$p/index.md missing — './workspace.sh doc init $p' first" >&2; exit 1; }
    [ ! -d "$d" ] || { echo "$d/ exists"; exit 0; }
    mkdir -p "$d"
    sed -e "1s|.*|// $p / $feat — the design against the built page: './workspace.sh compare-ui-demo run $p $feat <run>'|" -e "s|'[.]/compare-ui-demo[.]ts'.*|'../../../tools/compare-ui-demo/compare-ui-demo.ts';|" \
        -e "s|'[.][.]/[.][.]/docs/assets/<product>/|'../../../docs/assets/$p/|" tools/compare-ui-demo/example.config.ts > "$d/config.ts"
    printf '# %s / %s — demo tokens\n\n<!-- the design'\''s CSS as tokens (families, type scale, weights, line heights, spacing, colours, radii, shadows, control heights), each beside what the child has today and where that comes from, cited; read only, nothing changed; ≤ %s lines -->\n' "$p" "$feat" "$CAP_COMPARE" > "$d/demo-tokens.md"
    printf '# %s / %s — acceptance\n\n<!-- every interaction and rule of the design'\''s script and the spec, acted out on the design and on the built page: same / differs / missing / not tried, with the steps and the file that decides it; ≤ %s lines -->\n' "$p" "$feat" "$CAP_COMPARE" > "$d/acceptance.md"
    echo "created: $d/ — config.ts (edit the design's path, the views and the pairs), demo-tokens.md, acceptance.md; runs go to its gitignored runs/. Name the folder in the plan it serves."
    ;;
  run)
    shift 4; run=""; prev=""; demo=""
    while [ "$#" -gt 0 ]; do
      case "$1" in
        --demo) [ "$#" -ge 2 ] || { echo "$usage" >&2; exit 1; }; demo="$2"; shift 2 ;;
        --*) echo "$usage" >&2; exit 1 ;;
        *) if [ -z "$run" ]; then run="$1"; elif [ -z "$prev" ]; then prev="$1"; else echo "$usage" >&2; exit 1; fi; shift ;;
      esac
    done
    case "$demo" in ''|http://*|https://*|/*) ;; *) demo="$PWD/$demo" ;; esac   # the tool reads a path from the config's folder; here it is from the workspace root
    [ -f "$d/config.ts" ] || { echo "FAIL: no $d/config.ts — './workspace.sh compare-ui-demo new $p $feat' first" >&2; exit 1; }
    [ -d tools/compare-ui-demo/node_modules ] || { echo "FAIL: once — (cd tools/compare-ui-demo && npm install && npm run browser)" >&2; exit 1; }
    cd tools/compare-ui-demo && exec npm run --silent compare -- "../../$d/config.ts" --out "${run:-last}" ${prev:+--against "$prev"} ${demo:+--demo "$demo"}   # APP_URL=<the copy's dev server> picks the code measured
    ;;
  rm)
    [ "$#" -eq 4 ] || { echo "$usage" >&2; exit 1; }
    [ -d "$d" ] || { echo "FAIL: no $d/" >&2; exit 1; }
    kept="nothing of it was ever committed"
    if git ls-files --error-unmatch -- "$d" >/dev/null 2>&1; then   # a comparison never committed goes as it is; a committed one must be committed as it stands, so git keeps what is removed
      [ -z "$(git status --porcelain -- "$d")" ] || { echo "FAIL: uncommitted changes in $d/ — commit them first, then 'compare-ui-demo rm'" >&2; exit 1; }
      kept="git keeps its config and papers (git log -- $d), not its runs; commit with the closeout"
    fi
    rm_tracked "$d" || exit 1
    [ ! -d "$d" ] || { rm -rf -- "$d" && echo "removed: $d/runs/ (never committed)"; }
    rmdir "compare-ui-demo/$p" compare-ui-demo 2>/dev/null
    echo "comparison $p/$feat removed; $kept"
    ;;
  *) echo "$usage" >&2; exit 1 ;;
  esac
  ;;

extract)
  # reads an original already under docs/assets/<product>/[<repo>/] (dated name) and writes docs/<product>/[<repo>/]sources/<name>.md
  shift; scope="${1:-}"; shift || true
  usage="usage: workspace.sh extract <product> docs/assets/<product>/[<repo>/]<file>…   (<repo> = a manifest id lowercased; RESTRICTED=<file> header only; OCR=<file> force OCR; OCR_LANGS=<bcp47,…> recognition languages, default zh-Hant,en-US; IMAGES=<file>:<pages> keep pictures of these pages too, e.g. 14-21,24; SECRET_OK=<file> waive a false positive)"
  printf '%s' "$scope" | grep -qE '^[a-z0-9]+(-[a-z0-9]+)*$' || { echo "$usage" >&2; exit 1; }
  [ "$#" -gt 0 ] || { echo "$usage" >&2; exit 1; }
  [ -d "$ASSETS/$scope" ] || { echo "FAIL: $ASSETS/$scope/ missing — './workspace.sh ingest $scope <file>' copies a document there first" >&2; exit 1; }
  tmp="$(mktemp)"; cat > "$tmp" <<'SWIFT'
import Foundation
import PDFKit
guard CommandLine.arguments.count > 1, let d = PDFDocument(url: URL(fileURLWithPath: CommandLine.arguments[1])) else { exit(2) }
if d.isLocked { exit(3) }
for i in 0..<d.pageCount { print("<!-- page \(i+1) -->"); print(d.page(at: i)?.string ?? "") }
SWIFT
  ocr="$(mktemp)"; cat > "$ocr" <<'SWIFT'
import Foundation
import PDFKit
import Vision
import AppKit
let args = CommandLine.arguments
guard args.count > 1 else { exit(2) }
let langs = (args.count > 2 ? args[2] : "zh-Hant,en-US").split(separator: ",").map { String($0) }   // OCR_LANGS; Vision's default is en-US only
func ocr(_ cg: CGImage) -> [String] {
    let req = VNRecognizeTextRequest(); req.recognitionLevel = .accurate; req.recognitionLanguages = langs
    try? VNImageRequestHandler(cgImage: cg, options: [:]).perform([req])
    return (req.results ?? []).sorted { $0.boundingBox.minY > $1.boundingBox.minY }.compactMap { $0.topCandidates(1).first?.string }
}
let only: Set<Int>? = args.count > 3 ? Set(args[3].split(separator: ",").compactMap { Int($0) }) : nil   // pages to read; all when absent
if let doc = PDFDocument(url: URL(fileURLWithPath: args[1])) {
    for i in 0..<doc.pageCount {
        if let o = only, !o.contains(i + 1) { continue }
        guard let page = doc.page(at: i) else { continue }
        let box = page.bounds(for: .mediaBox); let s: CGFloat = 200.0 / 72.0
        let img = page.thumbnail(of: CGSize(width: box.width * s, height: box.height * s), for: .mediaBox)
        print(only == nil ? "<!-- page \(i+1) (ocr) -->" : "<!-- ocr of page \(i+1) -->")
        if let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) { ocr(cg).forEach { print($0) } }
    }
} else if let img = NSImage(contentsOfFile: args[1]), let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) {
    print("<!-- page 1 (ocr) -->"); ocr(cg).forEach { print($0) }
} else { exit(2) }
SWIFT
  pdfimg="$(mktemp)"; cat > "$pdfimg" <<'SWIFT'
import Foundation
import PDFKit
// prints "<page> <width>x<height>" for every embedded image of at least 40000 px (a figure, a screenshot) - the text layer cannot say so
guard CommandLine.arguments.count > 1, let d = PDFDocument(url: URL(fileURLWithPath: CommandLine.arguments[1])) else { exit(2) }
for i in 0..<d.pageCount {
    guard let ref = d.page(at: i)?.pageRef, var node = ref.dictionary else { continue }
    var res: CGPDFDictionaryRef? = nil
    for _ in 0..<8 {   // Resources may be inherited from a parent Pages node
        if CGPDFDictionaryGetDictionary(node, "Resources", &res) { break }
        var parent: CGPDFDictionaryRef? = nil
        guard CGPDFDictionaryGetDictionary(node, "Parent", &parent), let up = parent else { break }
        node = up
    }
    var xo: CGPDFDictionaryRef? = nil
    guard let r = res, CGPDFDictionaryGetDictionary(r, "XObject", &xo), let x = xo else { continue }
    var sizes: [String] = []
    CGPDFDictionaryApplyBlock(x, { _, obj, _ in
        var st: CGPDFStreamRef? = nil
        if CGPDFObjectGetValue(obj, .stream, &st), let s = st, let sd = CGPDFStreamGetDictionary(s) {
            var name: UnsafePointer<Int8>? = nil; var w: CGPDFInteger = 0; var h: CGPDFInteger = 0
            if CGPDFDictionaryGetName(sd, "Subtype", &name), let n = name, String(cString: n) == "Image",
               CGPDFDictionaryGetInteger(sd, "Width", &w), CGPDFDictionaryGetInteger(sd, "Height", &h), w * h >= 40000 { sizes.append("\(w)x\(h)") }
        }
        return true
    }, nil)
    for z in Set(sizes) { print("\(i + 1) \(z)") }
}
SWIFT
  ocrmerge="$(mktemp)"; cat > "$ocrmerge" <<'PY'
# ocr-merge: append to a text-layer body what OCR read from the pictured pages and the text layer lacks - python3 stdlib only
import sys, re, unicodedata, difflib
body_path, ocr_path = sys.argv[1], sys.argv[2]
def squash(t): return re.sub(r'\s+', "", unicodedata.normalize('NFKC', t))
layer, cur = {}, None
for line in open(body_path, encoding='utf-8').read().split('\n'):
    m = re.match(r'^<!-- page (\d+)', line)
    if m: cur = int(m.group(1)); layer[cur] = []; continue
    if cur is not None: layer[cur].append(line)
cjk = re.compile(r'[⺀-鿿豈-﫿]')
half = {c: c - 0xFEE0 for c in range(0xFF01, 0xFF5F)}   # a line without CJK is code or Latin: its full-width punctuation is an OCR artefact
blocks, cur = [], None
for line in open(ocr_path, encoding='utf-8').read().split('\n'):
    m = re.match(r'^<!-- ocr of page (\d+) -->$', line)
    if m: cur = (int(m.group(1)), []); blocks.append(cur); continue
    if cur is None or not line.strip(): continue
    have = layer.get(cur[0], []); whole = squash("".join(have)); key = squash(line)
    if not key or key in whole: continue
    if len(key) >= 4 and any(difflib.SequenceMatcher(None, key, squash(h)).ratio() >= 0.75 for h in have if h.strip()): continue
    cur[1].append(line if cjk.search(line) else line.translate(half))
blocks = [b for b in blocks if b[1]]
if blocks:
    with open(body_path, 'a', encoding='utf-8') as f:
        f.write('<!-- ocr: read by machine from the pictures of %d page(s); lines the text layer already holds are left out. An index for searching, with misreadings - a claim cites the picture, never these lines. -->\n' % len(blocks))
        for n, lines in blocks:
            f.write('<!-- ocr of page %d -->\n' % n); f.write('\n'.join(lines) + '\n')
print(len(blocks))
PY
  render="$(mktemp)"; cat > "$render" <<'SWIFT'
import Foundation
import PDFKit
import AppKit
let a = CommandLine.arguments   // <pdf> <page 1-based> <max px> <out.jpg>
guard a.count > 4, let d = PDFDocument(url: URL(fileURLWithPath: a[1])), let n = Int(a[2]), let p = d.page(at: n - 1), let px = Double(a[3]) else { exit(2) }
let box = p.bounds(for: .mediaBox); let s = CGFloat(px) / max(box.width, box.height)
let img = p.thumbnail(of: CGSize(width: box.width * s, height: box.height * s), for: .mediaBox)
guard let t = img.tiffRepresentation, let rep = NSBitmapImageRep(data: t), let jpg = rep.representation(using: .jpeg, properties: [.compressionFactor: 0.9]) else { exit(3) }
do { try jpg.write(to: URL(fileURLWithPath: a[4])) } catch { exit(4) }
SWIFT
  slice="$(mktemp)"; cat > "$slice" <<'SWIFT'
import Foundation
import ImageIO
import AppKit
// <image> <out dir>: an image more than 2.5 times as tall as it is wide is cut top to bottom into parts about 1.5 times as tall as wide,
// each beginning a twentieth of the width above the cut so no line of text is lost to it; prints the number of parts, 0 for an image left whole
let a = CommandLine.arguments
guard a.count > 2, let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: a[1]) as CFURL, nil), let cg = CGImageSourceCreateImageAtIndex(src, 0, nil) else { exit(2) }
let w = cg.width, h = cg.height
if h * 10 <= w * 25 { print(0); exit(0) }
let k = (h * 2 + w * 3 - 1) / (w * 3), step = (h + k - 1) / k, lap = w / 20
for i in 0..<k {
    let top = max(0, i * step - (i > 0 ? lap : 0)), bottom = min(h, (i + 1) * step)
    guard let part = cg.cropping(to: CGRect(x: 0, y: top, width: w, height: bottom - top)),
          let png = NSBitmapImageRep(cgImage: part).representation(using: .png, properties: [:]) else { exit(3) }
    do { try png.write(to: URL(fileURLWithPath: "\(a[2])/\(i + 1).png")) } catch { exit(4) }
}
print(k)
SWIFT
  page_list() { printf '%s\n' "$1" | tr ',' '\n' | while read -r r; do case "$r" in '') ;; *-*) seq "${r%-*}" "${r#*-}" ;; *) echo "$r" ;; esac; done; }   # 14-21,24 → one page per line
  page_chars() { awk '/^<!-- page [0-9]+/{if(p)print p, c; p=$3; c=0; next}{gsub(/[[:space:]]/,""); c+=length($0)}END{if(p)print p, c}' "$1"; }   # text-layer characters per page
  to_jpeg() { # $1 image or rendered page → $2: at most IMG_PX on the long side and IMG_BYTES bytes, shrinking until it fits
    for px in "$IMG_PX" 1200 800; do for q in 60 45 30; do
      sips -Z "$px" -s format jpeg -s formatOptions "$q" "$1" --out "$2" >/dev/null 2>&1 || return 1
      [ "$(wc -c < "$2" | tr -d ' ')" -le "$IMG_BYTES" ] && return 0
    done; done; rm -f "$2"; return 1
  }
  ooxml="$(mktemp)"; cat > "$ooxml" <<'PY'
# ooxml-text: print the text of a .pptx (per slide) or .xlsx (per sheet, tab-separated) - python3 stdlib only
import sys, re, zipfile, xml.etree.ElementTree as ET
p = sys.argv[1]; z = zipfile.ZipFile(p)
A = '{http://schemas.openxmlformats.org/drawingml/2006/main}'
S = '{http://schemas.openxmlformats.org/spreadsheetml/2006/main}'
R = '{http://schemas.openxmlformats.org/officeDocument/2006/relationships}'
if p.lower().endswith('.pptx'):
    slides = sorted((n for n in z.namelist() if re.match(r'ppt/slides/slide\d+\.xml$', n)), key=lambda n: int(re.search(r'\d+', n).group()))
    for i, n in enumerate(slides, 1):
        print(f'<!-- slide {i} -->')
        for para in ET.fromstring(z.read(n)).iter(A + 'p'):
            t = ''.join(x.text or '' for x in para.iter(A + 't'))
            if t.strip(): print(t)
else:
    ss = []
    if 'xl/sharedStrings.xml' in z.namelist():
        for si in ET.fromstring(z.read('xl/sharedStrings.xml')).iter(S + 'si'):
            ss.append(''.join(x.text or '' for x in si.iter(S + 't')))
    rels = {r.get('Id'): r.get('Target') for r in ET.fromstring(z.read('xl/_rels/workbook.xml.rels'))}
    for sh in ET.fromstring(z.read('xl/workbook.xml')).iter(S + 'sheet'):
        target = rels[sh.get(R + 'id')].lstrip('/'); path = target if target.startswith('xl/') else 'xl/' + target
        print(f"<!-- sheet {sh.get('name')} -->")
        for row in ET.fromstring(z.read(path)).iter(S + 'row'):
            cells = []
            for c in row.iter(S + 'c'):
                v = c.find(S + 'v'); t = c.get('t')
                if t == 's' and v is not None: cells.append(ss[int(v.text)])
                elif t == 'inlineStr': cells.append(''.join(x.text or '' for x in c.iter(S + 't')))
                else: cells.append(v.text if v is not None else '')
            if any(x.strip() for x in cells): print('\t'.join(cells))
PY
  fail=0
  for src in "$@"; do
    name="$(basename "$src")"
    [ -d "$src" ] && { echo "[$name] SKIP: a bundle (rtfd/key/pages/numbers) — export it from its app (PDF, txt or CSV) and ingest the export" >&2; fail=$((fail+1)); continue; }
    # the original sits directly under docs/assets/<product>/, or one folder down in a folder named for a manifest repo (MY_API → my-api)
    d="$(cd "$(dirname "$src")" 2>/dev/null && pwd -P)"; root="$(cd "$ASSETS/$scope" 2>/dev/null && pwd -P)"; sub=""
    if [ -n "$d" ] && [ "$d" = "$root" ]; then :
    elif [ -n "$d" ] && [ "$(dirname "$d")" = "$root" ] && repo_subs | grep -qxF "$(basename "$d")"; then sub="$(basename "$d")"
    else echo "[$name] SKIP: not under $ASSETS/$scope/ or $ASSETS/$scope/<repo>/ (<repo> = a manifest id lowercased) — './workspace.sh ingest $scope <file>' copies it there first" >&2; fail=$((fail+1)); continue; fi
    rel="${sub:+$sub/}$name"; orig="$ASSETS/$scope/$rel"; out="docs/$scope/${sub:+$sub/}sources/$name.md"
    [ -f "$orig" ] || { echo "[$name] SKIP: $orig is not a file" >&2; fail=$((fail+1)); continue; }
    received="${RECEIVED:-}"; [ -n "$received" ] || { [ -f "$out" ] && received="$(sed -n 's/^received: //p' "$out" | head -1)"; }   # a re-extract keeps the as-received name ingest recorded
    printf '%s' "$name" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}-[a-z0-9-]+\.[a-z0-9]+$' || { echo "[$name] SKIP: name must be YYYY-MM-DD-<slug>.<ext>" >&2; fail=$((fail+1)); continue; }
    sha="$(shasum -a 256 "$orig" | cut -c1-64)"; [ -n "$sha" ] || { echo "[$name] REFUSED: cannot hash $orig" >&2; fail=$((fail+1)); continue; }
    ext="$(printf '%s' "${name##*.}" | tr 'A-Z' 'a-z')"; body="$(mktemp)"; extractor=none; status=ok; parts=0
    if [ "${RESTRICTED:-}" = "$name" ]; then status=restricted; : > "$body"; else
      case "$ext" in
        md|txt|csv|tsv|json|yaml|yml|xml|log|eml|emlx|ics) extractor=verbatim; cat "$orig" > "$body" ;;
        docx|doc|rtf|odt|html|htm|webarchive) extractor=textutil; textutil -convert txt -stdout "$orig" > "$body" ;;
        pdf) extractor=pdfkit; swift "$tmp" "$orig" > "$body" 2>/dev/null || { extractor="none (pdf unreadable or encrypted)"; : > "$body"; }
             pages="$(grep -c '^<!-- page' "$body")"; chars="$(grep -v '^<!-- page' "$body" | tr -d '[:space:]' | wc -c | tr -d ' ')"
             layer="$(page_chars "$body")"   # the text layer, page by page, before OCR replaces it: a page with under 200 characters is a picture
             # pictured pages: a thin text layer, an embedded figure (an image size found on over half the pages of a 6+ page file is a letterhead, not a figure), or IMAGES=<name>:<pages>
             pdfwant="$(printf '%s\n' "$layer" | awk '$2<200{print $1}')"
             figs="$(swift "$pdfimg" "$orig" 2>/dev/null | awk -v n="$pages" '{c[$2]++; l[NR]=$0} END{for(i=1;i<=NR;i++){split(l[i],a," "); if(n<6 || c[a[2]]*2<=n) print a[1]}}')"; pdfwant="$pdfwant $figs"
             spec="${IMAGES:-}"; [ "${spec%%:*}" = "$name" ] && pdfwant="$pdfwant $(page_list "${spec#*:}")"
             pdfwant="$(printf '%s\n' $pdfwant | grep -E '^[0-9]+$' | sort -nu | tr '\n' ' ')"
             if [ "${OCR:-}" = "$name" ] || { [ "$pages" -gt 0 ] && [ "$chars" -lt $((20 * pages)) ]; }; then
               extractor=vision-ocr; swift "$ocr" "$orig" "${OCR_LANGS:-zh-Hant,en-US}" > "$body" 2>/dev/null || { extractor="none (ocr failed)"; : > "$body"; }
             elif [ -n "${pdfwant// /}" ]; then   # a text PDF: what only its pictures say is OCR'd and appended, marked, after the text layer - earlier lines never move
               ocrout="$(mktemp)"; swift "$ocr" "$orig" "${OCR_LANGS:-zh-Hant,en-US}" "$(printf '%s' "$pdfwant" | tr -s ' ' ',' | sed 's/,$//')" > "$ocrout" 2>/dev/null \
                 && nocr="$(python3 "$ocrmerge" "$body" "$ocrout" 2>/dev/null)" && [ "${nocr:-0}" -gt 0 ] && extractor="pdfkit, vision-ocr of $nocr pictured page(s) appended"
               rm -f "$ocrout"; fi ;;
        png|jpg|jpeg|tif|tiff|heic|gif)
             [ -z "$cutdir" ] || rm -rf "$cutdir"; cutdir="$(mktemp -d)"; parts="$(swift "$slice" "$orig" "$cutdir" 2>/dev/null)"; parts="${parts:-0}"
             if [ "$parts" -gt 1 ]; then   # a capture far taller than wide: shrunk whole it is a ribbon nobody can read — each part is read and kept as a page
               extractor="vision-ocr, cut top to bottom into $parts parts"; : > "$body"; i=1
               while [ "$i" -le "$parts" ]; do swift "$ocr" "$cutdir/$i.png" "${OCR_LANGS:-zh-Hant,en-US}" 2>/dev/null | sed "1s/page 1 (ocr)/page $i (ocr)/" >> "$body"; i=$((i+1)); done
             else extractor=vision-ocr; swift "$ocr" "$orig" "${OCR_LANGS:-zh-Hant,en-US}" > "$body" 2>/dev/null || { extractor="none (ocr failed)"; : > "$body"; }; fi ;;
        pptx|xlsx) extractor=ooxml; python3 "$ooxml" "$orig" > "$body" 2>/dev/null || { extractor="none (ooxml unreadable)"; : > "$body"; } ;;
        *) [ "$(file -b --mime-encoding "$orig")" = binary ] || { extractor=verbatim; cat "$orig" > "$body"; } ;;
      esac
      grep -q '[^[:space:]]' "$body" 2>/dev/null || : > "$body"   # white space alone is no text: `file` calls a lone newline binary, and a page whose words a script draws was refused as "not text"
      enc="$(file -b --mime-encoding "$body")"
      case "$enc" in
        utf-16*|utf-32*) iconv -f "$(printf %s "$enc" | tr a-z A-Z | sed 's/BE$//;s/LE$//')" -t UTF-8 "$body" > "$body.u8" && mv "$body.u8" "$body" ;;
        binary) if [ -s "$body" ]; then echo "[$name] REFUSED: extracted text is not text (encoding $enc)" >&2; rm -f "$body"; fail=$((fail+1)); continue; fi ;;
      esac
      perl -pi -e 's/^\xEF\xBB\xBF// if $. == 1' "$body"
      hits="$(grep -nE -e '-----BEGIN [A-Z ]*PRIVATE KEY' -e 'AKIA[0-9A-Z]{16}' -e 'gh[pousr]_[A-Za-z0-9]{30,}' -e 'xox[abp]-[A-Za-z0-9-]{10,}' -e 'sk-[A-Za-z0-9_-]{20,}' -e 'AIza[0-9A-Za-z_-]{30,}' -e 'eyJ[A-Za-z0-9_-]{20,}\.' -e '://[^/[:space:]:]+:[^@/[:space:]]+@' "$body" | cut -d: -f1 | tr '\n' ',' | sed 's/,$//')"
      hits2="$(grep -inE '(password|passwd|secret|api[_-]?key|access[_-]?token|bearer)[[:space:]]*[:=][[:space:]]*[^[:space:]<[]{8,}' "$body" | cut -d: -f1 | tr '\n' ',' | sed 's/,$//')"
      if [ -n "$hits$hits2" ] && [ "${SECRET_OK:-}" != "$name" ]; then
        echo "[$name] REFUSED: credential-shaped text at line(s) ${hits}${hits:+,}${hits2} — vault the value, ingest a redacted copy under a new name (SECRET_OK=$name waives a false positive)" >&2
        rm -f "$body"; fail=$((fail+1)); continue
      fi
      [ "$(wc -c < "$body")" -le 1000000 ] || { echo "[$name] REFUSED: extracted text over 1 MB — split the original and ingest the parts" >&2; rm -f "$body"; fail=$((fail+1)); continue; }
      grep -v -E '^<!-- (page|slide|sheet|ocr)[ :][^>]*-->$' "$body" | grep -q '[^[:space:]]' \
        || { status="no-text"; [ "$extractor" = none ] && echo "[$name] no extractor for .$ext — export from the app and ingest the export" >&2; }   # page/slide/sheet markers alone are not text
    fi
    mkdir -p "$(dirname "$out")"
    # pictures: an image original whole; a PDF's pages that are pictures (under 200 characters of text) or that IMAGES=<name>:<pages> names —
    # written next to the text as <name>.p<N>.jpg, the one binary git keeps (IMG_BYTES, IMG_PX), and named in the header and the page marker
    for i in "${out%.md}".p[0-9]*.jpg; do [ -f "$i" ] && rm -f "$i"; done
    images=""; want=""
    if [ "$status" = ok ] || [ "$status" = no-text ]; then
      case "$ext" in
        png|jpg|jpeg|tif|tiff|heic|gif) want=1; [ "$parts" -gt 1 ] && want="$(seq 1 "$parts" | tr '\n' ' ')" ;;
        pdf) want="${pdfwant:-}" ;;
      esac
      for n in $(printf '%s\n' $want | sort -nu); do
        img="${out%.md}.p$n.jpg"; raw="$(mktemp).jpg"
        if [ "$ext" = pdf ]; then swift "$render" "$orig" "$n" "$((IMG_PX * 2))" "$raw" 2>/dev/null || { rm -f "$raw"; continue; }
        elif [ "$parts" -gt 1 ]; then cp "$cutdir/$n.png" "$raw"; else cp "$orig" "$raw"; fi
        if to_jpeg "$raw" "$img"; then images="$images${images:+ }$(basename "$img")"
          perl -pi -e "s{^<!-- page $n( \\(ocr\\))? -->\$}{<!-- page $n\$1 · picture: $(basename "$img") -->}" "$body"
        else echo "[$name] warn: page $n could not be shrunk under $IMG_BYTES bytes — no picture kept" >&2; fi
        rm -f "$raw"
      done
    fi
    { printf -- '---\nsource: %s\nsha256: %s\nbytes: %s\nextractor: %s\nstatus: %s\n' "$orig" "$sha" "$(wc -c < "$orig" | tr -d ' ')" "$extractor" "$status"
      [ -n "$received" ] && printf 'received: %s\n' "$received"   # the as-received file name, set by ingest and kept across re-extracts
      [ -n "$images" ] && printf 'pictures: %s\n' "$images"   # sources/<name>.p<N>.jpg — cite one as <path>@<blob>; the text is still what a line cites
      [ "${SECRET_OK:-}" = "$name" ] && printf 'secret_review: waived %s\n' "$(date +%F)"
      printf -- '---\n'; cat "$body"; } > "$out"; rm -f "$body"
    echo "[$name] → $out ($extractor, $status${images:+; pictures: $images}); cite as $out@$(git hash-object "$out" | cut -c1-12) after the closeout commit"
  done
  [ "$fail" -eq 0 ] || { echo "extract: $fail file(s) not ingested." >&2; exit 1; }
  ;;

ingest)
  # agent or human: copy a document from anywhere to docs/assets/<product>/[<repo>/]YYYY-MM-DD-<slug>.<ext> (gitignored), then extract it.
  # Originals are only ever ADDED here: identical bytes are reused, different bytes under an existing name are refused,
  # and a file that extract refuses (credential, oversize) is removed again.
  shift; scope="${1:-}"; shift || true
  usage="usage: workspace.sh ingest <product> <file>…   (REPO=<manifest id> files them under the repository they are evidence about — docs/<product>/<repo>/sources/; NAME=<YYYY-MM-DD-slug.ext> names one file — required for non-ASCII titles; DATE=<YYYY-MM-DD> dates the default name; RESTRICTED/OCR/SECRET_OK=<stored name> and OCR_LANGS=<bcp47,…> pass through to extract)"
  printf '%s' "$scope" | grep -qE '^[a-z0-9]+(-[a-z0-9]+)*$' || { echo "$usage" >&2; exit 1; }
  [ "$#" -gt 0 ] || { echo "$usage" >&2; exit 1; }
  [ -f "docs/$scope/index.md" ] || { echo "FAIL: docs/$scope/index.md missing — './workspace.sh doc init $scope' first" >&2; exit 1; }
  [ -n "${NAME:-}" ] && [ "$#" -gt 1 ] && { echo "FAIL: NAME= names exactly one file — ingest the others in their own calls" >&2; exit 1; }
  git check-ignore -q "$ASSETS/$scope/probe" 2>/dev/null || { echo "FAIL: $ASSETS/ is not gitignored — originals must never be committed; add '/docs/assets/' to .gitignore" >&2; exit 1; }
  sub=""   # REPO= → one folder below the product, named for the repository the documents are evidence about
  if [ -n "${REPO:-}" ]; then
    entries | cut -d'|' -f1 | grep -qxF "$REPO" || { echo "FAIL: REPO=$REPO is not a manifest id (ids: $(entries | cut -d'|' -f1 | tr '\n' ' '))" >&2; exit 1; }
    sub="$(repo_sub "$REPO")"
    printf '%s' "$sub" | grep -qE '^[a-z0-9]+(-[a-z0-9]+)*$' || { echo "FAIL: repo id '$REPO' does not lowercase to a folder name in the id grammar (got '$sub')" >&2; exit 1; }
  fi
  mkdir -p "$ASSETS/$scope${sub:+/$sub}" || { echo "FAIL: cannot create $ASSETS/$scope${sub:+/$sub}" >&2; exit 1; }
  store_real="$(cd "$ASSETS" && pwd -P)"; proj_real="$( [ -d projects ] && cd projects && pwd -P )"
  fail=0
  for src in "$@"; do
    base="$(basename "$src")"
    [ -f "$src" ] || { echo "[$base] SKIP: not a file (a bundle such as .key/.pages/.numbers/.rtfd — export it from its app first)" >&2; fail=$((fail+1)); continue; }
    real="$(cd "$(dirname "$src")" && pwd -P)/$base"
    case "$real" in "$store_real"/*) echo "[$base] SKIP: already under $ASSETS/ — use: ./workspace.sh extract $scope $ASSETS/$scope/<name>" >&2; fail=$((fail+1)); continue ;; esac
    if [ -n "$proj_real" ]; then case "$real" in "$proj_real"/*) echo "[$base] SKIP: inside projects/ — a document in a child repo is cited <repo>@<sha> + path, never copied" >&2; fail=$((fail+1)); continue ;; esac; fi
    if [ -n "${NAME:-}" ]; then name="$NAME"; else
      if printf '%s' "$base" | LC_ALL=C grep -q '[^ -~]'; then
        echo "[$base] SKIP: the title is not ASCII and the slug rule would silently drop its non-Latin words — name it yourself: NAME=YYYY-MM-DD-<english-slug>.<ext> ./workspace.sh ingest $scope '$src'" >&2; fail=$((fail+1)); continue; fi
      ext="$(printf '%s' "${base##*.}" | tr 'A-Z' 'a-z')"; stem="${base%.*}"
      slug="$(printf '%s' "$stem" | iconv -c -f UTF-8 -t ASCII//TRANSLIT 2>/dev/null | tr -d "'\`^~\"" | tr 'A-Z' 'a-z' | sed -E 's/[^a-z0-9]+/-/g; s/^-//; s/-$//')"
      date="${DATE:-}"
      if printf '%s' "$slug" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}(-|$)'; then            # a leading date in the title is the document's own date
        [ -n "$date" ] || date="$(printf '%s' "$slug" | cut -c1-10)"; slug="$(printf '%s' "$slug" | cut -c12-)"
      elif printf '%s' "$slug" | grep -qE '(^|-)[0-9]{4}-[0-9]{2}-[0-9]{2}$'; then          # …or a trailing one
        [ -n "$date" ] || date="$(printf '%s' "$slug" | sed -E 's/.*([0-9]{4}-[0-9]{2}-[0-9]{2})$/\1/')"; slug="$(printf '%s' "$slug" | sed -E 's/-?[0-9]{4}-[0-9]{2}-[0-9]{2}$//')"
      fi
      [ -n "$date" ] || date="$(stat -f %Sm -t %Y-%m-%d "$src")"                             # last resort: the file's modification date
      [ -n "$slug" ] || slug=untitled
      name="$date-$slug.$ext"
    fi
    printf '%s' "$name" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}-[a-z0-9-]+\.[a-z0-9]+$' || { echo "[$base] SKIP: '$name' is not YYYY-MM-DD-<slug>.<ext> in lowercase ASCII" >&2; fail=$((fail+1)); continue; }
    dest="$ASSETS/$scope${sub:+/$sub}/$name"; placed=0
    if [ -e "$dest" ]; then
      if [ "$(shasum -a 256 "$src" | cut -c1-64)" = "$(shasum -a 256 "$dest" | cut -c1-64)" ]; then
        echo "[$base] already stored as $name (identical bytes) — re-extracting" >&2
      else
        echo "[$base] REFUSED: $dest exists with different bytes — an original is never overwritten; a new version is a new dated name (NAME=…)" >&2; fail=$((fail+1)); continue
      fi
    else
      cp "$src" "$dest" || { echo "[$base] REFUSED: cannot copy to $ASSETS/$scope/" >&2; fail=$((fail+1)); continue; }
      placed=1; echo "[$base] → $dest" >&2
    fi
    if ! RECEIVED="$base" bash "$0" extract "$scope" "$dest"; then
      fail=$((fail+1))
      [ "$placed" -eq 1 ] && { rm -f "$dest"; echo "[$base] removed from $ASSETS/$scope/ again — extract refused it" >&2; }
    fi
  done
  [ "$fail" -eq 0 ] || { echo "ingest: $fail file(s) not ingested." >&2; exit 1; }
  ;;

scratch)   # .agents/scratch/ is disposable by rule and so never looked at: what an open plan or a comparison still names, what was touched lately, what is neither
  apply=0; [ "${2:-}" = "--apply" ] && apply=1
  { [ "$#" -le 1 ] || { [ "$#" -eq 2 ] && [ "$apply" -eq 1 ]; }; } || { echo "usage: workspace.sh scratch [--apply]   # what .agents/scratch/ holds; --apply removes what is listed as 'remove:' (SCRATCH_DAYS=<n>, default 7: untouched that long)" >&2; exit 1; }
  S=".agents/scratch"; days="${SCRATCH_DAYS:-7}"
  printf '%s' "$days" | grep -qE '^[0-9]+$' || { echo "FAIL: SCRATCH_DAYS is a number of days" >&2; exit 1; }
  [ -n "$(ls -A "$S" 2>/dev/null)" ] || { echo "scratch: $S/ holds nothing"; exit 0; }
  git check-ignore -q "$S/probe" 2>/dev/null || { echo "FAIL: $S/ is not gitignored — add '/.agents/scratch/' to .gitignore" >&2; exit 1; }
  tmp="$(mktemp)"; pats="$(mktemp)"   # tmp: the live documents that may name an entry — open plans, comparisons; pats: the entries
  for d in docs/*/plans/*.md; do [ -f "$d" ] && ! grep -qE '^(Verified|Abandoned):' "$d" && echo "$d"; done > "$tmp"
  for d in compare-ui-demo/*/*/config.ts compare-ui-demo/*/*/*.md; do [ -f "$d" ] && echo "$d"; done >> "$tmp"
  ls -A "$S" > "$pats"
  human() { awk -v k="$1" 'BEGIN { if (k >= 1048576) printf "%.1fG", k/1048576; else if (k >= 1024) printf "%.0fM", k/1024; else printf "%dK", k }'; }
  n=0; rn=0; rk=0; tk=0
  while IFS= read -r e; do
    [ -n "$e" ] || continue; x="$S/$e"; n=$((n+1))
    k="$(du -sk "$x" 2>/dev/null | cut -f1)"; k="${k:-0}"; tk=$((tk+k)); by=""
    [ -s "$tmp" ] && by="$(xargs grep -lF -- "$x" < "$tmp" 2>/dev/null | head -1)"
    if [ -n "$by" ]; then printf 'kept:    %s  %s — named by %s\n' "$e" "$(human "$k")" "$by"
    elif [ -n "$(find "$x" -maxdepth 3 -name node_modules -prune -o -mtime "-$days" -print 2>/dev/null | head -1)" ]; then printf 'recent:  %s  %s — touched within %s day(s)\n' "$e" "$(human "$k")" "$days"
    elif [ "$apply" -eq 1 ]; then rm -rf -- "$x" && printf 'removed: %s  %s\n' "$e" "$(human "$k")"; rn=$((rn+1)); rk=$((rk+k))
    else printf 'remove:  %s  %s — no open plan or comparison names it, untouched for %s day(s)\n' "$e" "$(human "$k")" "$days"; rn=$((rn+1)); rk=$((rk+k)); fi
  done < "$pats"
  if [ "$apply" -eq 1 ]; then echo "scratch: $n entr(ies), $(human "$tk") — $rn removed ($(human "$rk"))"
  else echo "scratch: $n entr(ies), $(human "$tk") — $rn removable ($(human "$rk")): './workspace.sh scratch --apply' removes what is listed as 'remove:'"; fi
  ;;

prune)
  # the document layer's removal as one command: a derivative nothing live cites goes with its original, an orphan original goes alone.
  apply=0; [ "${2:-}" = "--apply" ] && apply=1
  [ "$#" -le 1 ] || [ "$apply" -eq 1 ] || { echo "usage: workspace.sh prune [--apply]   # what keeps each derivative and what is removable; --apply removes (staged for the closeout commit)" >&2; exit 1; }
  prune_run "$apply"
  if [ "$apply" -eq 1 ]; then echo "prune: done — removals are staged and go with the closeout commit; git keeps every removed derivative's text (git show <blob>)"
  else echo "prune: report only — './workspace.sh prune --apply' removes what is listed as 'remove:'"; fi
  ;;

check)
  status=0; n=0; tmp="$(mktemp)"; entries > "$tmp"
  fail() { echo "FAIL: $*" >&2; status=1; }
  cap() { # $1 file, $2 cap, $3 kind, $4 = room: also say so when nine tenths of the cap are used — the room is known before the fact that will not fit
    l="$(fold -w 100 "$1" | wc -l | tr -d ' ')"
    if [ "$l" -gt "$2" ]; then fail "$1 — $l lines wrapped at 100 columns, the $3 cap is $2 (cut it, or split it into another document: git keeps the rest)"
    elif [ "${4:-}" = room ] && [ $((l * 10)) -ge $(($2 * 9)) ]; then echo "info: near its cap — $1: $l of $2 lines ($3)"; fi
  }   # wrapped, so an unwrapped paragraph cannot dodge the cap
  # manifest
  while IFS='|' read -r id path remote branch access product; do
    n=$((n+1))
    [ -n "$id" ] && [ -n "$path" ] && [ -n "$remote" ] && [ -n "$branch" ] || fail "manifest entry $n incomplete (needs id/path/remote/default_branch)"
    case "$access" in write|pr-only|read-only) : ;; *) fail "[$id] access must be write|pr-only|read-only (got '${access:-<empty>}')" ;; esac
    [ "$remote" != none ] || [ "$access" != pr-only ] || fail "[$id] remote: none cannot be pr-only — a pull request needs an upstream (write: a project started here; read-only: an imported reference)"
    [ -z "$product" ] || printf '%s' "$product" | grep -qE "$ID_RE" || fail "[$id] product '$product' is not an id (lowercase kebab)"
  done < "$tmp"
  raw="$(grep -cE '^[[:space:]]*-[[:space:]]*id:' "$MANIFEST" || true)"
  [ "$raw" -le "$n" ] || fail "manifest has $raw 'id:' line(s) but only $n parse — check indentation ('- id:' must start at column 0)"
  bad="$(awk '/^[[:space:]]*#/{next} /^- id:/{if(NF>3)print NR; next} /^[[:space:]]+(path|remote|default_branch|access|product):/{if(NF>2)print NR}' "$MANIFEST")"
  [ -z "$bad" ] || fail "manifest line(s) $(echo $bad | tr ' ' ','): values must be single tokens (no spaces or inline comments)"
  [ ! -f CHANGELOG.md ] || cap CHANGELOG.md "$CAP_CHANGELOG" changelog
  # products: docs/<product>/index.md + modules + repo folders + plans; caps
  for f in docs/*.md; do [ -f "$f" ] && fail "$f — nothing lives directly under docs/: a product is docs/<product>/index.md ('./workspace.sh doc init <product>')"; done
  for pd in docs/*/; do
    [ -d "$pd" ] || continue; p="$(basename "$pd")"; [ "$p" = assets ] && continue
    printf '%s' "$p" | grep -qE "$ID_RE" || { fail "docs/$p/ — a product id is lowercase kebab"; continue; }
    [ -f "$pd/index.md" ] || { fail "docs/$p/index.md missing — './workspace.sh doc init $p'"; continue; }
    cap "${pd}index.md" "$CAP_INDEX" index room
    # a plan's line in the index is its link and what it is for, written once: where the plan stands is in its header alone ('plan list')
    bad="$(grep -E '\]\(plans/[a-z0-9-]+[.]md\)' "${pd}index.md" | while IFS= read -r l; do
      feat="$(printf '%s' "$l" | sed -E 's/.*\]\(plans\/([a-z0-9-]+)[.]md\).*/\1/')"; n="$(printf '%s\n' "$l" | fold -w 100 | wc -l | tr -d ' ')"
      [ "$n" -le 2 ] || echo "docs/$p/index.md — the line of plan $feat is $n lines wrapped at 100 columns, at most 2: its link and what it is for; the rest is the plan's"
      printf '%s' "$l" | grep -qiE '\) — (draft|signed|shipped|verified|abandoned)([^a-z]|$)' && echo "docs/$p/index.md — the line of plan $feat opens with a state: where a plan stands is in its header alone ('./workspace.sh plan list $p' prints it)"
    done)"
    [ -z "$bad" ] || { printf '%s\n' "$bad" | sed 's/^/FAIL: /' >&2; status=1; }
    for m in "$pd"*.md; do
      [ "$(basename "$m")" = index.md ] && continue
      cap "$m" "$CAP_MODULE" module room
      grep -qF "($(basename "$m"))" "${pd}index.md" || echo "warn: $m is not linked from docs/$p/index.md — './workspace.sh doc add' does that; add the link line by hand" >&2
    done
    for x in "$pd"*; do [ -f "$x" ] && [ "${x%.md}" = "$x" ] && fail "$x — docs/$p/ holds index.md, its modules and folders only: a document comes in through './workspace.sh ingest $p <file>'"; done
    for sd in "$pd"*/; do
      [ -d "$sd" ] || continue; s="$(basename "$sd")"
      if [ "$s" = plans ]; then for pl in "$sd"*.md; do [ -f "$pl" ] && cap "$pl" "$CAP_PLAN" plan room; done
      elif [ "$s" = sources ]; then :
      elif [ "$s" = compare ]; then fail "docs/$p/compare/ — a comparison is not a document: compare-ui-demo/$p/<feature>/ at the root ('./workspace.sh compare-ui-demo new $p <feature>')"
      elif repo_subs | grep -qxF "$s"; then
        [ -f "${sd}index.md" ] && cap "${sd}index.md" "$CAP_REPO" "repository doc" room || echo "warn: docs/$p/$s/ has no index.md — './workspace.sh doc add $p $s'" >&2
        for x in "$sd"*/; do [ -d "$x" ] && [ "$(basename "$x")" != sources ] && fail "docs/$p/$s/$(basename "$x")/ — only sources/ lives below a repository folder"; done
        for x in "$sd"*; do [ -f "$x" ] && [ "$(basename "$x")" != index.md ] && fail "$x — a repository folder holds index.md and sources/ only: a topic is a module docs/$p/<module>.md, a document comes in through 'REPO=<id> ./workspace.sh ingest $p <file>'"; done
      else fail "docs/$p/$s/ — a folder below a product is plans/, sources/ or a manifest repository id lowercased ($(repo_subs | tr '\n' ' '))"; fi
    done
  done
  # comparisons: compare-ui-demo/<product>/<feature>/ holds config.ts, demo-tokens.md, acceptance.md and its gitignored runs/ — a built page against its runnable design, kept apart from docs/
  [ ! -e compare ] || fail "compare/ — the folder is compare-ui-demo/<product>/<feature>/ (git mv compare compare-ui-demo)"
  for cp in compare-ui-demo/*; do
    [ -e "$cp" ] || continue; p="$(basename "$cp")"
    [ -d "$cp" ] || { fail "$cp — compare-ui-demo/ holds one folder per product"; continue; }
    [ -f "docs/$p/index.md" ] || fail "compare-ui-demo/$p/ — no product docs/$p/ ('./workspace.sh doc init $p')"
    for cf in "$cp"/*; do
      [ -e "$cf" ] || continue; feat="$(basename "$cf")"
      { [ -d "$cf" ] && printf '%s' "$feat" | grep -qE "$ID_RE"; } || { fail "$cf — compare-ui-demo/<product>/ holds one folder per feature, lowercase kebab ('./workspace.sh compare-ui-demo new $p <feature>')"; continue; }
      [ -f "$cf/config.ts" ] || fail "$cf/config.ts missing — the views and element pairs tools/compare-ui-demo measures with"
      for x in "$cf"/*; do
        [ -e "$x" ] || continue
        case "$(basename "$x")" in
          config.ts) [ -f "$x" ] || fail "$x — config.ts is a file" ;;
          demo-tokens.md|acceptance.md) cap "$x" "$CAP_COMPARE" "comparison document" room ;;
          runs) [ -d "$x" ] || fail "$x — runs/ is a folder" ;;
          *) fail "$x — a comparison holds config.ts, demo-tokens.md, acceptance.md and its gitignored runs/ only" ;;
        esac
      done
      live=0; for pl in "docs/$p/plans/"*.md; do [ -f "$pl" ] && grep -qE "compare-ui-demo/$p/$feat([^a-z0-9-]|\$)" "$pl" && ! grep -qE '^(Verified|Abandoned):' "$pl" && live=1; done
      [ "$live" -eq 1 ] || echo "warn: compare-ui-demo/$p/$feat/ — no open plan names it: './workspace.sh compare-ui-demo rm $p $feat' once what it found is in the modules" >&2
    done
  done
  [ -z "$(git ls-files 'compare-ui-demo/*/*/runs/*' 2>/dev/null)" ] || fail "a run under compare-ui-demo/<product>/<feature>/runs/ is tracked by git — runs are never committed (git rm --cached them; keep '/compare-ui-demo/*/*/runs/' in .gitignore)"
  # derivatives: header, hash, placement; unreferenced ones and orphan originals (removed at closeout — prune --apply)
  subs="$(repo_subs)"
  derivatives | while read -r f; do
    r="${f#docs/}"; p="${r%%/*}"; rest="${r#*/}"
    if [ "${rest#sources/}" != "$rest" ]; then sub=""; name="${rest#sources/}"; else sub="${rest%%/*}"; name="${rest#*/sources/}"; fi
    { [ -z "$sub" ] || printf '%s\n' "$subs" | grep -qxF "$sub"; } && [ "${name#*/}" = "$name" ] \
      || { echo "FAIL: $f — a derivative is docs/<product>/sources/<name>.md or docs/<product>/<repo>/sources/<name>.md (<repo> = a manifest id lowercased)" >&2; exit 1; }
    [ "$(head -1 "$f")" = "---" ] && grep -qE '^sha256: [0-9a-f]{64}$' "$f" && grep -qE "^source: $ASSETS/" "$f" \
      || { echo "FAIL: $f lacks the extract header (source/sha256) — regenerate with ./workspace.sh extract" >&2; exit 1; }
    [ "$(wc -c < "$f")" -le 1048576 ] || { echo "FAIL: $f is over 1 MiB — split the original and re-extract" >&2; exit 1; }
    git check-ignore -q "$f" 2>/dev/null && { echo "FAIL: $f is matched by .gitignore and would never be committed — rename it" >&2; exit 1; }
    o="$(sed -n 's/^source: //p' "$f" | head -1)"
    [ "$o" = "$(orig_of "$f")" ] || { echo "FAIL: $f: header source '$o' is not $(orig_of "$f") — re-extract in place" >&2; exit 1; }
    if [ -e "$o" ] && { [ "$(wc -c < "$o" | tr -d ' ')" != "$(sed -n 's/^bytes: //p' "$f" | head -1)" ] || [ "$(shasum -a 256 "$o" | cut -c1-64)" != "$(sed -n 's/^sha256: //p' "$f" | head -1)" ]; }; then
      echo "warn: $f: $o differs from its header — a new version is a new dated name; re-ingest it or restore the copy" >&2
    fi
  done || status=1
  pictures | while read -r i; do   # a picture is a derivative's page, listed in its header, and under the cap — nothing else binary lives under sources/
    md="$(printf '%s' "$i" | sed -E 's/\.p[0-9]+\.jpg$/.md/')"
    { [ "$md" != "$i" ] && [ -f "$md" ]; } || { echo "FAIL: $i — under sources/ only <name>.md and its pictures <name>.p<N>.jpg live; re-extract the original" >&2; exit 1; }
    grep -qE "^pictures: (.* )?$(basename "$i" | sed 's/\./\\./g')( |\$)" "$md" || { echo "FAIL: $i is not in $md's 'pictures:' header — re-extract the original" >&2; exit 1; }
    [ "$(wc -c < "$i" | tr -d ' ')" -le "$IMG_BYTES" ] || { echo "FAIL: $i is over $IMG_BYTES bytes — re-extract the original" >&2; exit 1; }
  done || status=1
  unref="$(unref_derivatives)"
  [ -z "$unref" ] || { printf '%s\n' "$unref" | sed 's|^|warn: no live document cites |; s|$| — remove it with its original at closeout: ./workspace.sh prune --apply|' >&2; }
  orphans="$(orphan_originals)"
  [ -z "$orphans" ] || { printf '%s\n' "$orphans" | sed 's|^|warn: orphan original (no derivative): |; s|$| — remove it at closeout: ./workspace.sh prune --apply|' >&2; }
  tracked="$(git ls-files "$ASSETS" 2>/dev/null | wc -l | tr -d ' ')"
  [ "$tracked" -eq 0 ] || fail "$tracked file(s) under $ASSETS/ are tracked by git — originals are never committed (git rm --cached them; keep '/docs/assets/' in .gitignore)"
  # plans/ holds <feature>.md and its <feature>.<repo>.patch ('plan patch'); a patch is the plan's exact change only while the plan cites the blob it has now
  for pt in docs/*/plans/*; do
    [ -f "$pt" ] || continue
    b="$(basename "$pt")"; [ "${b%.md}" = "$b" ] || continue
    pd="$(dirname "$pt")"; feat="${b%%.*}"; rest="${b#*.}"; sub="${rest%.patch}"
    { [ "$rest" != "$sub" ] && [ -f "$pd/$feat.md" ] && repo_subs | grep -qxF "$sub"; } || { fail "$pt — under plans/ only <feature>.md and its <feature>.<repo>.patch live ('./workspace.sh plan patch')"; continue; }
    blob="$(git hash-object "$pt" | cut -c1-12)"
    grep -qF "$b@$blob" "$pd/$feat.md" || fail "$pt — its plan does not cite it as it is now: write '$b@$blob' where the Steps name the change (after Signed:, under an Amended: line that names it)"
  done
  # plans: the whole lifecycle in the header (H1 .. first '## '), Status: derived from the lines, one Signed:/Verified: (the human's hand)
  awaiting=""
  for pl in docs/*/plans/*.md; do
    [ -f "$pl" ] || continue
    hdr="$(awk 'NR>1 && /^## /{exit} {print}' "$pl")"; body="$(awk 'f{print} /^## /{f=1}' "$pl")"
    st="$(printf '%s\n' "$hdr" | sed -n 's/^Status: //p' | head -1)"
    [ -n "$st" ] || fail "$pl — no 'Status:' line in the header (draft|signed|shipped|verified|abandoned)"
    stray="$(printf '%s\n' "$body" | grep -nE '^(Writes|Status|Signed|Amended|Shipped|Verified|Abandoned):' | head -3 | tr '\n' ' ')"
    [ -z "$stray" ] || fail "$pl — lifecycle line(s) below the first '## ' heading (the header holds the whole lifecycle): $stray"
    sc="$(printf '%s\n' "$hdr" | grep -c '^Signed: ' || true)"; vc="$(printf '%s\n' "$hdr" | grep -c '^Verified: ' || true)"
    [ "$sc" -le 1 ] || fail "$pl — $sc 'Signed:' lines; a plan is signed once (a change beyond its Writes: set is a new plan)"
    [ "$vc" -le 1 ] || fail "$pl — $vc 'Verified:' lines; the owner's check is recorded once"
    if [ "$vc" -ge 1 ]; then
      printf '%s\n' "$hdr" | grep -q '^Shipped: ' || fail "$pl — 'Verified:' without 'Shipped:'"
      printf '%s\n' "$hdr" | grep -q '^Verified: [^[:space:]]' || fail "$pl — 'Verified:' needs a name: 'Verified: <name>' (optionally '— <YYYY-MM-DD>')"
      printf '%s\n' "$hdr" | awk -F' — ' '/^Verified: / && NF >= 2 && $2 !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$/ { bad = 1 } END { exit bad }' || fail "$pl — 'Verified: <name> — …': what follows ' — ' must be a date"
    fi
    want=draft; [ "$sc" -ge 1 ] && want=signed
    printf '%s\n' "$hdr" | grep -q '^Shipped: ' && want=shipped
    [ "$vc" -ge 1 ] && want=verified
    printf '%s\n' "$hdr" | grep -q '^Abandoned: ' && want=abandoned
    [ "$st" = "$want" ] || fail "$pl — 'Status: $st' contradicts the lifecycle lines (expected $want)"
    [ "$want" = shipped ] && awaiting="$awaiting ${pl#docs/}"
    if [ "$sc" -ge 1 ]; then
      w="$(printf '%s\n' "$hdr" | sed -n 's/^Writes: //p' | head -1)"
      [ -n "$w" ] || fail "$pl — a signed plan needs a 'Writes:' line (the repositories and branches the signature covers)"
      for tok in $(printf '%s' "$w" | tr ',' '\n' | awk '{print $1}'); do
        grep -qE "^- id:[[:space:]]*$tok[[:space:]]*$" "$MANIFEST" || fail "$pl — Writes: '$tok' is not a manifest repo id"
      done
    fi
    p="${pl#docs/}"; p="${p%%/*}"; grep -qF "(plans/$(basename "$pl"))" "docs/$p/index.md" || echo "warn: $pl is not linked from docs/$p/index.md" >&2
  done
  [ -z "$awaiting" ] || echo "info: shipped plan(s) awaiting the owner's 'Verified:' line:$awaiting"
  # session logs: name grammar and cap
  for l in .agents/memory/sessions/*.md; do
    [ -f "$l" ] || continue; b="$(basename "$l")"; [ "$b" = TEMPLATE.md ] && continue
    printf '%s' "$b" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}-[a-z0-9]+-[a-z0-9-]+--[a-z0-9-]+\.md$' || fail "$l — a log is YYYY-MM-DD-<agent>-<product>--<task>.md"
    cap "$l" "$CAP_LOG" "session log"
  done
  # what an organization's logs propose for the boilerplate: listed until the line leaves its log, once the boilerplate has taken or declined it
  grep -HnE '^[[:space:]]*-[[:space:]]*`?\[workspace\]' .agents/memory/sessions/[0-9]*.md 2>/dev/null | while IFS= read -r l; do
    t="${l#*:}"; echo "info: [workspace] $(basename "${l%%:*}" .md): $(printf '%s' "${t#*:}" | sed -E 's/^[[:space:]]*-[[:space:]]*`?\[workspace\]`?[[:space:]]*//' | cut -c1-110)"
  done
  # parties (AGENTS.md › Boilerplate and organizations): the boilerplate branch carries no organization's content, and an
  # organization's branch changes no boilerplate path since its merge base with it. Working tree, so the hook sees it before a commit.
  bp="$(git config --get workspace.boilerplate 2>/dev/null || echo main)"   # the boilerplate ref: main; in an organization's fork, upstream/main
  here="$(git symbolic-ref --quiet --short HEAD 2>/dev/null || true)"
  if [ -z "$here" ]; then
    echo "info: detached HEAD (a rebase in progress?) — party check skipped"
  elif [ "$here" = "$bp" ]; then
    [ "$n" -eq 0 ] || { echo "FAIL: $MANIFEST declares $n repo(s) on $bp — the boilerplate ships the template; fleet entries belong on an organization's branch (in a fork: git config workspace.boilerplate upstream/main)" >&2; status=1; }
    stray="$( { git ls-files; git ls-files --others --exclude-standard; } | sort -u | party org | grep -vxF "$MANIFEST" )"
    if [ -n "$stray" ]; then
      printf '%s\n' "$stray" | sed "s|^|FAIL: organization content on $bp: |" >&2
      echo "      $bp carries the boilerplate only — this belongs on the organization's branch" >&2; status=1
    fi
  elif base="$(git merge-base "$bp" HEAD 2>/dev/null)"; then
    touched="$( { git diff --name-only --no-renames "$base"; git ls-files --others --exclude-standard; } | sort -u | party boilerplate )"
    if [ -n "$touched" ]; then
      printf '%s\n' "$touched" | sed "s|^|FAIL: boilerplate changed on $here since its base with $bp: |" >&2
      echo "      rules and infrastructure change on $bp only: restore a file with 'git checkout $(git rev-parse --short "$base") -- <path>' (a workspace defect goes to the log's TODO as a [workspace] line first); 'git mv' a -workspace-- log to one of this branch's product ids" >&2
      status=1
    fi
    behind="$(git rev-list --count "HEAD..$bp")"
    [ "$behind" -eq 0 ] || echo "warn: $bp has $behind commit(s) this branch lacks — its rules may have changed; the owner syncs the branch (git rebase $bp), then runs check" >&2
    # the boilerplate names no organization: look for this branch's own repo and product ids in it
    pats="$(mktemp)"
    { entries | cut -d'|' -f1; repo_subs; sed -n 's/^[[:space:]]*product:[[:space:]]*//p' "$MANIFEST"; for d in docs/*/; do [ -d "$d" ] && basename "$d"; done; } \
      | grep -vxiE 'readme|blueprint|workspace|plans|sources|assets' | awk 'length >= 3' | sort -u > "$pats"
    hits="$( [ -s "$pats" ] && git grep -n -I -i -w -F -f "$pats" "$bp" -- . 2>/dev/null )"
    if [ -n "$hits" ]; then
      printf '%s\n' "$hits" | head -5 | cut -c1-180 | sed 's|^|warn: the boilerplate names this organization — |' >&2
      echo "warn: $(printf '%s\n' "$hits" | grep -c .) line(s) of $bp name this branch's repositories or products — the boilerplate names no organization; propose the rewording as a [workspace] TODO" >&2
    fi
  else
    echo "info: no '$bp' ref here — party check skipped (in a fork: git config workspace.boilerplate upstream/main)"
  fi

  if [ "$n" -eq 0 ]; then
    [ "$here" = "$bp" ] && echo "info: $bp is the boilerplate — its manifest is the template" || echo "warn: manifest has no repos yet — edit catalog/repos.yaml"
  fi
  command -v gitleaks >/dev/null 2>&1 || echo "warn: gitleaks is not installed — the pre-commit hook skips its secret scan (its size and binary gates, and ingest's own patterns, still run)" >&2
  sn="$(ls -A .agents/scratch 2>/dev/null | wc -l | tr -d ' ')"; [ "$sn" -eq 0 ] || echo "info: .agents/scratch/ holds $sn entr(ies) — './workspace.sh scratch' lists what no open plan or comparison names"
  newest="$(ls .agents/memory/sessions 2>/dev/null | grep -E '^[0-9]{4}-' | sort | tail -1)"
  echo "info: $(derivatives | wc -l | tr -d ' ') document derivative(s), $(pictures | wc -l | tr -d ' ') picture(s); newest session log: ${newest:-none yet}"
  [ "$status" -eq 0 ] && echo "check: PASS ($n repo(s) in manifest)" || echo "check: FAIL" >&2
  exit "$status"
  ;;

help)
  sed -n '2,24p' "$0"
  ;;

*)
  sed -n '2,24p' "$0" >&2
  exit 1
  ;;
esac
