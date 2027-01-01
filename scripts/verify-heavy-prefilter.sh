#!/usr/bin/env sh
set -eu

script=./scripts/heavy-run.sh
tmp=$(mktemp -d "${TMPDIR:-/tmp}/vibe-prefilter-test.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp"
export VIBE_HEAVY_LOCK_DIR="$tmp/heavy-lock"

sh -n "$script"

mkdir "$VIBE_HEAVY_LOCK_DIR"
printf '%s\n' 'vibe-heavy-lock-v1 testgen' > "$VIBE_HEAVY_LOCK_DIR/marker"
printf '%s' '999999 1 testgen' > "$VIBE_HEAVY_LOCK_DIR/owner"

if "$script" --prefilter 'sh -c whoami' 'npm --version' 'npm --version' >/dev/null 2>&1; then
  echo "Shell command was not blocked." >&2
  exit 1
fi
mkdir "$VIBE_HEAVY_LOCK_DIR"
printf '%s\n' 'vibe-heavy-lock-v1 othergen' > "$VIBE_HEAVY_LOCK_DIR/marker"
printf '%s' '999999 1 wronggen' > "$VIBE_HEAVY_LOCK_DIR/owner"
if ! "$script" --prefilter 'npm --version' 'npm --version' 'npm --version' >/dev/null 2>&1; then
  echo "Dead generation mismatch was not recovered." >&2
  exit 1
fi
mkdir "$VIBE_HEAVY_LOCK_DIR"
printf '%s\n' 'vibe-heavy-lock-v1 testgen' > "$VIBE_HEAVY_LOCK_DIR/marker"
printf '%s\n' 'broken:owner' > "$VIBE_HEAVY_LOCK_DIR/owner"
if "$script" --prefilter 'scripts/../README.md' 'npm --version' 'npm --version' >/dev/null 2>&1; then
  echo "Traversal path was not blocked." >&2
  exit 1
fi
mkdir "$VIBE_HEAVY_LOCK_DIR"
printf '%s\n' 'vibe-heavy-lock-v1 testgen' > "$VIBE_HEAVY_LOCK_DIR/marker"
printf '%s' '999999 1 testgen' > "$VIBE_HEAVY_LOCK_DIR/owner"
printf '%s\n' preserve > "$VIBE_HEAVY_LOCK_DIR/unrelated.txt"
if "$script" --prefilter 'npm --version' 'npm --version' 'npm --version' >/dev/null 2>&1; then
  echo "Unexpected lock contents were deleted recursively." >&2
  exit 1
fi
[ -f "$VIBE_HEAVY_LOCK_DIR/unrelated.txt" ] || {
  echo "Unrelated lock-path file was deleted." >&2
  exit 1
}
rm -rf "$VIBE_HEAVY_LOCK_DIR"

"$script" --prefilter \
  './scripts/verify-review-state.sh' \
  './scripts/verify-playbook-update.sh' \
  './scripts/verify-recovery.sh' >/dev/null

echo "Heavy prefilter safety is verified."
