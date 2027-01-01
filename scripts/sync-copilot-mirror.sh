#!/usr/bin/env sh
set -eu

branch=$(git branch --show-current)
if [ "$branch" != "vibe" ]; then
  echo "Run this mirror script on vibe; current branch is $branch." >&2
  exit 1
fi

non_agent=$(find agents -type f ! -name '*.agent.md' -print -quit)
if [ -n "$non_agent" ]; then
  echo "Canonical agent files must use .agent.md: $non_agent" >&2
  exit 1
fi

case "${1:---check}" in
  --check)
    diff -qr agents .github/agents
    diff -qr prompts .github/prompts
    echo "Copilot mirror is exact."
    ;;
  --sync)
    rm -rf .github/agents .github/prompts
    mkdir -p .github/agents .github/prompts
    cp -R agents/. .github/agents/
    cp -R prompts/. .github/prompts/
    echo "Synced canonical agents/ and prompts/ to .github/."
    ;;
  *)
    echo "Usage: $0 [--check|--sync]" >&2
    exit 2
    ;;
esac
