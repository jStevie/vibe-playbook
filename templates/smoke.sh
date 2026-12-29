#!/usr/bin/env sh
set -eu

# Replace commands with the fastest repository-specific checks.
# Every command must fail non-zero and produce useful output.

echo "UNVERIFIED: configure setup, lint, focused tests, and build commands in .vibe/smoke.sh"
exit 1

# Example:
# npm run lint
# npm test -- --runInBand
# npm run build
