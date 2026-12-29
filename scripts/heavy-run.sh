#!/usr/bin/env sh
set -u

if [ "$#" -eq 0 ]; then
  echo "Usage: $0 <heavy-command> [args...]" >&2
  exit 2
fi

lock="${HOME:-/tmp}/.vibe-heavy-lock"
owner="$lock/owner"
ttl=900
pid=$$
stale="$lock.stale.$pid"

now() {
  date +%s
}

alive() {
  kill -0 "$1" 2>/dev/null
}

acquire() {
  while ! mkdir "$lock" 2>/dev/null; do
    sleep 1
    if [ ! -e "$owner" ]; then
      sleep 1
      if [ ! -e "$owner" ] && mv "$lock" "$stale" 2>/dev/null; then
        rm -rf "$stale"
      fi
      continue
    fi
    IFS=' ' read -r owner_pid heartbeat < "$owner" || heartbeat=
    case "$owner_pid:$heartbeat" in
      *[!0-9:]*|:)
        if mv "$lock" "$stale" 2>/dev/null; then
          rm -rf "$stale"
        fi
        continue
        ;;
    esac
    age=$(($(now) - heartbeat))
    if ! alive "$owner_pid" || [ "$age" -ge "$ttl" ]; then
      if mv "$lock" "$stale" 2>/dev/null; then
        rm -rf "$stale"
      fi
    fi
  done
  printf '%s %s\n' "$pid" "$(now)" > "$owner"
}

release() {
  status=$?
  kill "$heartbeat_pid" 2>/dev/null || true
  wait "$heartbeat_pid" 2>/dev/null || true
  if [ -e "$owner" ]; then
    IFS=' ' read -r owner_pid heartbeat < "$owner" || owner_pid=
    if [ "$owner_pid" = "$pid" ]; then
      rm -f "$owner"
      rmdir "$lock" 2>/dev/null || true
    fi
  fi
  sleep 0.25
  exit "$status"
}

acquire
(
  while sleep 60; do
    [ -e "$owner" ] || exit 0
    IFS=' ' read -r owner_pid heartbeat < "$owner" || exit 0
    [ "$owner_pid" = "$pid" ] || exit 0
    printf '%s %s\n' "$pid" "$(now)" > "$owner"
  done
) &
heartbeat_pid=$!
trap release EXIT
trap 'exit 130' INT TERM

"$@"
