#!/usr/bin/env sh
set -eu

repo_root=$(git rev-parse --show-toplevel)
cd "$repo_root"

branch=$(git branch --show-current)
if [ "$branch" = "vibe" ]; then
  sh scripts/sync-copilot-mirror.sh --check
  sh scripts/verify-recovery.sh
fi

sh scripts/verify-playbook-update.sh
sh scripts/verify-review-state.sh
sh scripts/verify-heavy-prefilter.sh

for doc in templates/AGENTS.md bootstrap/AGENTS.md; do
  lines=$(wc -l < "$doc" | tr -d ' ')
  if [ "$lines" -ge 80 ]; then
    echo "FAIL: $doc has $lines lines (must be < 80)." >&2
    exit 1
  fi
done

echo "All playbook checks passed."
