#!/usr/bin/env sh
set -eu

sh scripts/sync-copilot-mirror.sh --check

canonical=prompts/recover.prompt.md
mirror=.github/prompts/recover.prompt.md

[ -f "$canonical" ] || {
  echo "Missing $canonical" >&2
  exit 1
}

cmp -s "$canonical" "$mirror" || {
  echo "Recovery prompt mirror differs from canonical source." >&2
  exit 1
}

for rule in \
  'git branch --show-current' \
  'git status --short --branch' \
  'git diff' \
  'git diff --cached' \
  'git diff --name-only --diff-filter=U' \
  'MERGE_HEAD' \
  'rebase-merge' \
  '.vibe/CHECKPOINTS.md' \
  '.vibe/PROJECT_MANIFEST.md' \
  '.vibe/PROMPT_JOURNAL.md' \
  'last verified commit' \
  'UNVERIFIED' \
  'COMPLETED:' \
  'INTERRUPTED:' \
  'DIRTY:' \
  'CONFLICTING:' \
  'Never'
do
  grep -F "$rule" "$canonical" >/dev/null || {
    echo "Recovery prompt missing rule: $rule" >&2
    exit 1
  }
done

echo "Recovery workflow and mirror are verified."
