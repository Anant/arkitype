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
  'Open every PR against `dev`.'
  'never merge into `main`'
  "Delete nothing"
)

# check_agents FILE: required sections in order, and the required pointers and rules.
check_agents() {
  local f="$1" name="${1#"$root"/}" prev=0 s ln
  for s in "${sections[@]}"; do
    ln="$(grep -nxF -- "$s" "$f" | head -1 | cut -d: -f1 || true)"
    if [[ -z "$ln" ]]; then err "$name is missing section: $s"; continue; fi
    (( ln > prev )) || err "$name section out of order: $s"
    prev="$ln"
  done
  for s in "${agents_required[@]}"; do
    grep -qF -- "$s" "$f" || err "$name is missing: $s"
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
  # Every relative markdown link outside fenced code must resolve from the repo root.
  links=0
  while IFS= read -r target; do
    target="${target%%#*}"
    target="${target%% *}"
    [[ -z "$target" ]] && continue
    case "$target" in http://*|https://*|mailto:*) continue ;; esac
    links=$((links + 1))
    [[ -e "$root/$target" ]] || err "AGENTS.md link does not resolve: $target"
  done < <(awk '/^```/{f=!f; next} !f' "$agents" | grep -oE '\]\([^)]+\)' | sed -E 's/^\]\((.*)\)$/\1/')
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
