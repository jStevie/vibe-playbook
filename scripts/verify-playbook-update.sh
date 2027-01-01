#!/usr/bin/env sh
set -eu

helper=templates/playbook-update-check.sh
prompt=prompts/update-playbook.prompt.md
tmp=$(mktemp -d "${TMPDIR:-/tmp}/vibe-update-test.XXXXXX")
trap 'rm -rf "$tmp"' EXIT

mkdir "$tmp/bin"
cat > "$tmp/bin/git" <<'EOF'
#!/usr/bin/env sh
[ -z "${FAKE_GIT_MARKER:-}" ] || : > "$FAKE_GIT_MARKER"
[ "${FAKE_GIT_FAIL:-0}" -eq 0 ] || exit 1
printf '%s\trefs/heads/main\n' "$FAKE_GIT_SHA"
EOF
chmod +x "$tmp/bin/git"

make_manifest() {
  cat > "$tmp/PROJECT_MANIFEST.md" <<EOF
# Project Manifest

- **Playbook mode:** $1
- **Playbook source:** https://github.com/jStevie/vibe-playbook
- **Playbook branch:** main
- **Installed playbook revision:** $2
- **Last playbook update check:** 2027-01-01T00:00:00Z
- **Purpose:** preserve this project-owned value
- **Scale tier:** growth
EOF
}

run_helper() {
  PATH="$tmp/bin:$PATH" \
    VIBE_PLAYBOOK_MANIFEST="$tmp/PROJECT_MANIFEST.md" \
    FAKE_GIT_MARKER="$tmp/git-called" \
    FAKE_GIT_SHA="$2" \
    FAKE_GIT_FAIL="$3" \
    sh "$helper"
}

old=1111111111111111111111111111111111111111
new=2222222222222222222222222222222222222222

sh -n "$helper"

make_manifest on "$old"
cp "$tmp/PROJECT_MANIFEST.md" "$tmp/before"
[ "$(run_helper on "$old" 0)" = "CURRENT" ]
cmp -s "$tmp/PROJECT_MANIFEST.md" "$tmp/before"

rm -f "$tmp/git-called"
[ "$(run_helper on "$new" 0)" = "UPDATE_AVAILABLE old=$old new=$new" ]
cmp -s "$tmp/PROJECT_MANIFEST.md" "$tmp/before"

rm -f "$tmp/git-called"
[ "$(run_helper on "$new" 1)" = "UNVERIFIED reason=remote-unavailable" ]
cmp -s "$tmp/PROJECT_MANIFEST.md" "$tmp/before"

make_manifest off "$old"
rm -f "$tmp/git-called"
[ "$(run_helper off "$new" 0)" = "UNVERIFIED reason=playbook-mode-off" ]
[ ! -e "$tmp/git-called" ]

grep -F 'Preserve purpose, scale, commands, architecture' "$prompt" >/dev/null
grep -F 'Never send app code, secrets, credentials, private context, or PII' "$prompt" >/dev/null
grep -F 'Reload `.vibe/AGENTS.md`' "$prompt" >/dev/null
if grep -E 'git (clone|fetch|checkout)' "$helper" >/dev/null; then
  echo "Hot-path helper must not clone, fetch, or checkout." >&2
  exit 1
fi

echo "Playbook update check is verified."
