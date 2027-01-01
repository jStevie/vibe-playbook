#!/usr/bin/env sh
set -u

manifest=${VIBE_PLAYBOOK_MANIFEST:-.vibe/PROJECT_MANIFEST.md}
source=https://github.com/jStevie/vibe-playbook
branch=main

field() {
  sed -n "s/^- \\*\\*$1:\\*\\* //p" "$manifest" | head -n 1
}

[ -f "$manifest" ] || {
  echo "UNVERIFIED reason=manifest-missing"
  exit 0
}

mode=$(field "Playbook mode")
installed_source=$(field "Playbook source")
installed_branch=$(field "Playbook branch")
installed=$(field "Installed playbook revision")

[ "$mode" != "off" ] || {
  echo "UNVERIFIED reason=playbook-mode-off"
  exit 0
}
[ "$installed_source" = "$source" ] || {
  echo "UNVERIFIED reason=unexpected-playbook-source"
  exit 0
}
[ "$installed_branch" = "$branch" ] || {
  echo "UNVERIFIED reason=unexpected-playbook-branch"
  exit 0
}
case "$installed" in
  ""|*'<!--'*) echo "UNVERIFIED reason=installed-revision-missing"; exit 0 ;;
esac
if [ "${#installed}" -ne 40 ] && [ "${#installed}" -ne 64 ]; then
  echo "UNVERIFIED reason=installed-revision-invalid"
  exit 0
fi
case "$installed" in
  *[!0-9a-fA-F]*) echo "UNVERIFIED reason=installed-revision-invalid"; exit 0 ;;
esac

remote=$(
  GIT_TERMINAL_PROMPT=0 git \
    -c credential.interactive=never \
    -c http.lowSpeedLimit=1 \
    -c http.lowSpeedTime=3 \
    ls-remote "$source" "refs/heads/$branch" 2>/dev/null
) || {
  echo "UNVERIFIED reason=remote-unavailable"
  exit 0
}
revision=$(printf '%s\n' "$remote" | awk 'NR == 1 { print $1 }')
if [ "${#revision}" -ne 40 ] && [ "${#revision}" -ne 64 ]; then
  echo "UNVERIFIED reason=remote-revision-invalid"
  exit 0
fi
case "$revision" in
  *[!0-9a-fA-F]*) echo "UNVERIFIED reason=remote-revision-invalid"; exit 0 ;;
esac

if [ "$installed" = "$revision" ]; then
  echo "CURRENT"
else
  echo "UPDATE_AVAILABLE old=$installed new=$revision"
fi
