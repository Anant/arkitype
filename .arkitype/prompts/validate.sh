#!/usr/bin/env bash
# Validate the prompts in .arkitype/prompts/ and the root AGENTS.md.
# Checks that every platform prompt has one copy-paste block containing the
# shared conventions, that the core text is identical across platforms, and
# that the prompt index and the root README link to them. Also checks the
# agent prompts (agents-md.md, devin.md), the AGENTS.md starter template,
# and that every relative link in the root AGENTS.md resolves.
set -euo pipefail

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd "$dir/../.." && pwd)"
platforms=(lovable cursor claude-code codex replit bolt)

required=(
  "https://raw.githubusercontent.com/Anant/arkitype/main/.arkitype/README.md"
  'Write every file into `.arkitype/` at the project root.'
  'use `arkitype/` instead'
  "Read-only guardrail."
  "Only add or update"
  "files inside the arkitype output folder."
  "00-arkitype.md"
  "01-infrastructure.md"
  "02-database.md"
  "03-software.md"
  "04-interface.md"
  "agent.local.md"
  "open_questions"
  "confidence"
)

fail=0
err() { echo "FAIL: $*" >&2; fail=1; }

# Print the body of the first ```text block in a file. Exits nonzero if the
# block is never closed (EOF reached inside the fence).
block() {
  awk '/^```text$/ && !f {f=1; next}
       f && /^```+[ \t]*$/ {closed=1; exit}
       f {print}
       END {exit (f && !closed) ? 1 : 0}' "$1"
}
# Print the core text: the block up to the platform notes.
core() { block "$1" | awk '/^Platform notes for /{exit} {print}'; }

ref=""
for p in "${platforms[@]}"; do
  f="$dir/$p.md"
  [[ -f "$f" ]] || { err "$p.md is missing"; continue; }

  n="$(grep -c '^```text$' "$f" || true)"
  [[ "$n" == 1 ]] || err "$p.md must have exactly one \`\`\`text block (found $n)"

  if ! b="$(block "$f")"; then
    err "$p.md has an unclosed \`\`\`text block (no closing \`\`\` before end of file)"
    continue
  fi
  for s in "${required[@]}"; do
    grep -qF -- "$s" <<<"$b" || err "$p.md prompt is missing: $s"
  done
  grep -q '^Platform notes for ' <<<"$b" || err "$p.md prompt has no 'Platform notes for' section"

  c="$(core "$f")"
  if [[ -z "$ref" ]]; then
    ref="$c"; refname="$p"
  elif [[ "$c" != "$ref" ]]; then
    err "$p.md core text differs from $refname.md"
    diff <(echo "$ref") <(echo "$c") >&2 || true
  fi

  grep -qF "(./$p.md)" "$dir/README.md" || err "prompts README does not link $p.md"
done

grep -qF ".arkitype/prompts/" "$root/README.md" || err "root README does not link .arkitype/prompts/"

# --- Agent prompts: one copy-paste block each, with required text. ---------

# check_prompt NAME STRING...: NAME.md has exactly one closed ```text block
# containing every STRING, and the prompts README links it.
check_prompt() {
  local p="$1"; shift
  local f="$dir/$p.md"
  [[ -f "$f" ]] || { err "$p.md is missing"; return 0; }
  local n b s
  n="$(grep -c '^```text$' "$f" || true)"
  [[ "$n" == 1 ]] || err "$p.md must have exactly one \`\`\`text block (found $n)"
  if ! b="$(block "$f")"; then
    err "$p.md has an unclosed \`\`\`text block (no closing \`\`\` before end of file)"
    return 0
  fi
  for s in "$@"; do
    grep -qF -- "$s" <<<"$b" || err "$p.md prompt is missing: $s"
  done
  grep -qF "(./$p.md)" "$dir/README.md" || err "prompts README does not link $p.md"
}

check_prompt agents-md \
  "https://raw.githubusercontent.com/Anant/arkitype/main/.arkitype/AGENTS.template.md" \
  "Read-only guardrail." \
  "Only add or update" \
  "AGENTS.md at the repository root." \
  ".manage/STATE.md" \
  ".manage/OWNERS.md" \
  "Test and verify" \
  "open_questions" \
  "confidence"

check_prompt devin \
  "Read AGENTS.md" \
  "Read .manage/STATE.md" \
  "Claim a lane in .manage/OWNERS.md" \
  "Branch from dev" \
  "Open a PR to dev" \
  "Never push to main and never merge into main" \
  "Delete nothing" \
  "open_questions" \
  "Platform notes for Devin"
if [[ -f "$dir/devin.md" ]] && devin="$(block "$dir/devin.md")"; then
  # The session must start in this order: AGENTS.md -> STATE.md -> OWNERS.md -> PR to dev.
  prev=0
  for s in "Read AGENTS.md" "Read .manage/STATE.md" "Claim a lane in .manage/OWNERS.md" "Open a PR to dev"; do
    ln="$(grep -nF -- "$s" <<<"$devin" | head -1 | cut -d: -f1 || true)"
    [[ -n "$ln" ]] || continue
    (( ln > prev )) || err "devin.md steps out of order: '$s' must come after the previous step"
    prev="$ln"
  done
fi

# --- AGENTS.md template and root file. -------------------------------------

sections=("## Start here" "## Branch and PR rules" "## Test and verify" "## Layout" "## Conventions" "## Open questions")
agents_required=(
  "CLAUDE.md"
  ".knowledge/"
  ".arkitype/"
  ".manage/"
  ".manage/STATE.md"
  ".manage/OWNERS.md"
)
branch_rules=(
  'Branch from `dev`'
  'Open every PR against `dev`.'
  'Never push to `main`'
  'never merge into `main`'
  'Do not merge your own PR.'
  "Delete nothing"
)

# Print the body of the "## Branch and PR rules" section of a file.
branch_rules_section() {
  awk '$0 == "## Branch and PR rules" {f=1; next}
       f && /^## / {exit}
       f {print}' "$1"
}

# check_agents FILE: required sections in order, the required pointers, and
# the branch and PR rules inside the "## Branch and PR rules" section.
check_agents() {
  local f="$1" name="${1#"$root"/}" prev=0 s ln rules
  for s in "${sections[@]}"; do
    ln="$(grep -nxF -- "$s" "$f" | head -1 | cut -d: -f1 || true)"
    if [[ -z "$ln" ]]; then err "$name is missing section: $s"; continue; fi
    (( ln > prev )) || err "$name section out of order: $s"
    prev="$ln"
  done
  for s in "${agents_required[@]}"; do
    grep -qF -- "$s" "$f" || err "$name is missing: $s"
  done
  rules="$(branch_rules_section "$f")"
  for s in "${branch_rules[@]}"; do
    grep -qF -- "$s" <<<"$rules" || err "$name is missing from ## Branch and PR rules: $s"
  done
}

tpl="$root/.arkitype/AGENTS.template.md"
if [[ -f "$tpl" ]]; then
  check_agents "$tpl"
  grep -qF "{{TEST_COMMANDS}}" "$tpl" || err ".arkitype/AGENTS.template.md is missing the {{TEST_COMMANDS}} placeholder"
else
  err ".arkitype/AGENTS.template.md is missing"
fi

agents="$root/AGENTS.md"
if [[ -f "$agents" ]]; then
  check_agents "$agents"
  grep -qF "{{" "$agents" && err "AGENTS.md still has {{PLACEHOLDER}} text"
  grep -qF "bash .arkitype/prompts/validate.sh" "$agents" || err "AGENTS.md does not list bash .arkitype/prompts/validate.sh under Test and verify"
  # Every relative markdown link outside code (fenced, indented or inline)
  # must resolve from the repo root. Covers inline links, with or without
  # <angle brackets>, titles, ?query strings and #fragments, and
  # reference-style links ([text][ref], [text][], [text] with [ref]: ...).
  links=0
  if ! targets="$(python3 - "$agents" <<'PY'
import re, sys
from urllib.parse import unquote

lines = open(sys.argv[1], encoding="utf-8").read().split("\n")

# Drop fenced code blocks (``` or ~~~, closed by a fence of the same char
# at least as long) and indented code blocks (4+ spaces after a blank line).
out, fence, prev_blank, para = [], None, True, False
for line in lines:
    m = re.match(r"^ {0,3}(`{3,}|~{3,})(.*)$", line)
    if fence:
        if m and m.group(1)[0] == fence[0] and len(m.group(1)) >= len(fence) and not m.group(2).strip():
            fence = None
        prev_blank, para = False, False
        continue
    if m and not (m.group(1)[0] == "`" and "`" in m.group(2)):
        fence, prev_blank, para = m.group(1), False, False
        continue
    if not line.strip():
        out.append(""); prev_blank, para = True, False
        continue
    if re.match(r"^( {4}|\t)", line) and not para and (prev_blank or (out and out[-1] is None)):
        out.append(None); prev_blank = False
        continue
    out.append(line); prev_blank, para = False, True
text = "\n".join(l for l in out if l is not None)

# Blank out inline code spans (backticks closed by a run of the same length).
text = re.sub(r"(?<!`)(`+)(?!`)(.+?)(?<!`)\1(?!`)", lambda m: " " * len(m.group(0)), text, flags=re.S)

def unescape(s):
    return re.sub(r"\\([!\"#$%&'()*+,\-./:;<=>?@\[\\\]^_`{|}~])", r"\1", s)

def norm(label):
    return re.sub(r"\s+", " ", label).strip().casefold()

TITLE = r"""(?:[ \t]*(?:"(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*'|\((?:[^)\\]|\\.)*\)))?"""
DEST = r"""(?:<(?P<ang>(?:[^<>\\\n]|\\.)*)>|(?P<bare>(?:[^\s()<>\\]|\\.|\((?:[^()\\]|\\.)*\))*))"""

# Reference definitions: [label]: dest "title" (at most 3 leading spaces).
defs = {}
def take_def(m):
    d = m.group("ang") if m.group("ang") is not None else m.group("bare")
    defs.setdefault(norm(m.group("label")), d)
    return ""
text = re.sub(
    r"^ {0,3}\[(?P<label>(?:[^\]\\\n]|\\.)+)\]:[ \t]*(?:\n[ \t]*)?" + DEST + TITLE + r"[ \t]*$",
    take_def, text, flags=re.M)

targets = []
# Inline links and images: [text](dest "title")
for m in re.finditer(r"\[(?:[^\[\]\\]|\\.|\[[^\[\]]*\])*\]\([ \t]*" + DEST + TITLE + r"[ \t]*\)", text):
    targets.append(m.group("ang") if m.group("ang") is not None else m.group("bare"))
    text = text[:m.start()] + " " * (m.end() - m.start()) + text[m.end():]
# Reference links: [text][label], [text][] and shortcut [label].
for m in re.finditer(r"!?\[(?P<text>(?:[^\[\]\\]|\\.)*)\](?:\[(?P<label>(?:[^\[\]\\]|\\.)*)\])?", text):
    label = m.group("label")
    if label is None:
        # Shortcut form: only a link if a definition exists for it.
        if norm(m.group("text")) not in defs:
            continue
        label = m.group("text")
    elif not label.strip():
        label = m.group("text")
    key = norm(label)
    if key in defs:
        targets.append(defs[key])
    else:
        print(f"undefined:{label}")

for t in targets:
    t = unescape(t)
    if re.match(r"^[A-Za-z][A-Za-z0-9+.\-]*:", t) or t.startswith("//") or t.startswith("#"):
        continue
    t = t.split("#", 1)[0].split("?", 1)[0]
    t = unquote(t)
    if t:
        print(t)
PY
  )"; then
    err "AGENTS.md link check could not run (python3 failed)"
  fi
  while IFS= read -r target; do
    [[ -z "$target" ]] && continue
    case "$target" in
      undefined:*) err "AGENTS.md reference link has no definition: [${target#undefined:}]"; continue ;;
    esac
    links=$((links + 1))
    [[ -e "$root/$target" ]] || err "AGENTS.md link does not resolve: $target"
  done <<<"$targets"
else
  err "AGENTS.md is missing at the repository root"
fi

grep -qF "(./AGENTS.md)" "$root/README.md" || err "root README does not link AGENTS.md"
grep -qF "AGENTS.md" "$root/.arkitype/README.md" || err ".arkitype/README.md does not document the AGENTS.md convention"

if [[ "$fail" == 0 ]]; then
  echo "OK: ${#platforms[@]} bootstrap prompts valid"
  echo "OK: 2 agent prompts valid (agents-md, devin)"
  echo "OK: AGENTS.md template and root AGENTS.md valid ($links relative links resolve)"
fi
exit "$fail"
