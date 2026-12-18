#!/usr/bin/env bash
# Validate the bootstrap prompts in .arkitype/prompts/.
# Checks that every platform prompt has one copy-paste block containing the
# shared conventions, that the core text is identical across platforms, and
# that the prompt index and the root README link to them.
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

if [[ "$fail" == 0 ]]; then
  echo "OK: ${#platforms[@]} bootstrap prompts valid"
fi
exit "$fail"
