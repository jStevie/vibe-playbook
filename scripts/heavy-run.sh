#!/usr/bin/env sh
set -u

if [ "$#" -eq 0 ]; then
  echo "Usage: $0 <heavy-command> [args...] | --prefilter <lint-command> <typecheck-command> <unit-test-command>" >&2
  exit 2
fi

prefilter=false
if [ "$1" = "--prefilter" ]; then
  if [ "$#" -ne 4 ]; then
    echo "PREFILTER ERROR: provide exactly the configured lint, typecheck, and unit-test commands." >&2
    exit 2
  fi
  prefilter=true
  lint_command=$2
  typecheck_command=$3
  unit_test_command=$4
fi

lock=${VIBE_HEAVY_LOCK_DIR:-${HOME:-/tmp}/.vibe-heavy-lock}
owner="$lock/owner"
marker="$lock/marker"
ttl=900
pid=$$

now() {
  date +%s
}

alive() {
  kill -0 "$1" 2>/dev/null
}

assert_lock_marker() {
  [ -d "$lock" ] && [ ! -L "$lock" ] || return 2
  [ -f "$marker" ] && [ ! -L "$marker" ] || return 2
  marker_value=$(cat "$marker")
  marker_version=${marker_value%% *}
  marker_generation=${marker_value#* }
  [ "$marker_version" = "vibe-heavy-lock-v1" ] || return 2
  [ "$marker_generation" != "$marker_value" ] || return 2
  case "$marker_generation" in *[!0-9A-Za-z_.-]*|"") return 2 ;; esac
  [ "${marker_generation#* }" = "$marker_generation" ] || return 2
}

remove_owned_lock() {
  expected_owner=$1
  expected_generation=$2
  assert_lock_marker || {
    echo "LOCK BLOCK: lock marker is missing or invalid: $lock" >&2
    return 2
  }
  [ ! -L "$owner" ] || {
    echo "LOCK BLOCK: owner path is a symlink: $owner" >&2
    return 2
  }
  recovery="$lock.recover.$pid.$(now)"
  assert_lock_marker || return 2
  current_owner=$(cat "$owner" 2>/dev/null || true)
  [ "$current_owner" = "$expected_owner" ] || return 2
  [ "$marker_generation" = "$expected_generation" ] || return 2
  mv "$lock" "$recovery" 2>/dev/null || return 2
  recovery_marker="$recovery/marker"
  recovery_owner="$recovery/owner"
  if [ -e "$recovery_owner" ]; then
    moved_owner=$(cat "$recovery_owner" 2>/dev/null || true)
  else
    moved_owner=
  fi
  if [ "$moved_owner" != "$expected_owner" ] ||
     [ ! -d "$recovery" ] || [ -L "$recovery" ] ||
     [ ! -f "$recovery_marker" ] || [ -L "$recovery_marker" ] ||
     [ "$(cat "$recovery_marker" 2>/dev/null)" != "vibe-heavy-lock-v1 $expected_generation" ] ||
     [ -L "$recovery_owner" ]; then
    mv "$recovery" "$lock" 2>/dev/null || true
    echo "LOCK BLOCK: moved lock root failed identity validation: $recovery" >&2
    return 2
  fi
  rm -f "$recovery_owner" "$recovery_marker" || return 2
  rmdir "$recovery" 2>/dev/null || {
    unexpected_marker="$recovery/marker"
    unexpected_owner="$recovery/owner"
    printf 'vibe-heavy-lock-v1 %s\n' "$expected_generation" > "$unexpected_marker"
    [ -n "$expected_owner" ] && printf '%s\n' "$expected_owner" > "$unexpected_owner"
    mv "$recovery" "$lock" 2>/dev/null || true
    echo "LOCK BLOCK: lock directory has unexpected contents: $lock" >&2
    return 2
  }
}

recover_incomplete_lock() {
  [ -d "$lock" ] && [ ! -L "$lock" ] || return 2
  unexpected=$(find "$lock" -mindepth 1 -maxdepth 1 ! -name owner ! -name marker -print -quit)
  [ -z "$unexpected" ] || return 2
  [ ! -L "$owner" ] && [ ! -L "$marker" ] || return 2
  rm -f "$owner" "$marker"
  rmdir "$lock"
}

acquire() {
  if [ -L "$lock" ]; then
    echo "LOCK BLOCK: lock root is a symlink: $lock" >&2
    exit 2
  fi
  candidate="$lock.init.$pid.$$"
  [ ! -e "$candidate" ] || exit 2
  mkdir "$candidate" 2>/dev/null || exit 2
  generation="$pid-$(now)-$$"
  printf 'vibe-heavy-lock-v1 %s\n' "$generation" > "$candidate/marker"
  printf '%s %s %s\n' "$pid" "$(now)" "$generation" > "$candidate/owner"

  while :; do
    if [ ! -e "$lock" ] && mv -nT "$candidate" "$lock" 2>/dev/null && [ ! -e "$candidate" ]; then
      break
    fi
    sleep 1
    [ ! -L "$lock" ] || {
      echo "LOCK BLOCK: lock root became a symlink: $lock" >&2
      exit 2
    }
    if [ ! -e "$owner" ]; then
      sleep 1
      if assert_lock_marker 2>/dev/null; then
        remove_owned_lock "" "$marker_generation" || exit 2
      else
        recover_incomplete_lock || exit 2
      fi
      continue
    fi
    assert_lock_marker || exit 2
    [ ! -L "$owner" ] || exit 2
    owner_pid=
    heartbeat=
    IFS=' ' read -r owner_pid heartbeat owner_generation < "$owner" || :
    case "$owner_pid" in
      *[!0-9]*|"")
        expected_owner=$(cat "$owner" 2>/dev/null || true)
        remove_owned_lock "$expected_owner" "$marker_generation" || exit 2
        continue
        ;;
    esac
    case "$heartbeat" in
      *[!0-9]*|"")
        expected_owner=$(cat "$owner" 2>/dev/null || true)
        remove_owned_lock "$expected_owner" "$marker_generation" || exit 2
        continue
        ;;
    esac
    assert_lock_marker || exit 2
    [ "$owner_generation" = "$marker_generation" ] || {
      if alive "$owner_pid"; then
        continue
      fi
      expected_owner=$(cat "$owner" 2>/dev/null || true)
      remove_owned_lock "$expected_owner" "$marker_generation" || exit 2
      continue
    }
    if ! alive "$owner_pid"; then
      expected_owner=$(cat "$owner" 2>/dev/null || true)
      remove_owned_lock "$expected_owner" "$marker_generation" || exit 2
    fi
  done
  printf '%s %s %s\n' "$pid" "$(now)" "$generation" > "$owner"
}

release() {
  status=$?
  kill "$heartbeat_pid" 2>/dev/null || true
  wait "$heartbeat_pid" 2>/dev/null || true
  if [ -e "$owner" ]; then
    [ ! -L "$owner" ] && assert_lock_marker || exit 2
    IFS=' ' read -r owner_pid heartbeat owner_generation < "$owner" || owner_pid=
    if [ "$owner_pid" = "$pid" ]; then
      expected_owner=$(cat "$owner" 2>/dev/null || true)
      remove_owned_lock "$expected_owner" "$marker_generation" || true
    fi
  fi
  sleep 0.25
  exit "$status"
}

acquire
(
  while sleep 60; do
    [ -e "$owner" ] || exit 0
    [ ! -L "$owner" ] && assert_lock_marker || exit 2
    IFS=' ' read -r owner_pid heartbeat owner_generation < "$owner" || exit 2
    [ "$owner_pid" = "$pid" ] || exit 0
    [ "$owner_generation" = "$marker_generation" ] || exit 2
    owner_tmp="$owner.tmp.$pid.$$"
    printf '%s %s %s\n' "$pid" "$(now)" "$owner_generation" > "$owner_tmp"
    mv -f "$owner_tmp" "$owner" || exit 2
  done
) &
heartbeat_pid=$!
trap release EXIT
trap 'exit 130' INT TERM

if [ "$prefilter" = true ]; then
  run_check() {
    label=$1
    command=$2
    if [ -z "$command" ]; then
      printf 'PREFILTER %s BLOCK: no configured command\n' "$label" >&2
      printf 'PREFILTER ROUTE: return to 01-builder; do not spawn reviewers.\n' >&2
      return 2
    fi
    if printf '%s' "$command" | grep -q '[;&|<>()$`]'; then
      printf 'PREFILTER %s BLOCK: shell syntax is not permitted\n' "$label" >&2
      printf 'PREFILTER ROUTE: return to 01-builder; do not spawn reviewers.\n' >&2
      return 2
    fi
    set -f
    set -- $command
    [ "$#" -gt 0 ] || return 2
    executable=$1
    case "$executable" in
      npm|pnpm|yarn|bun|go|dotnet|cargo|pytest|python|python3|ruby|bundle|php|composer|mvn|gradle|make|just)
        ;;
      ./scripts/*|scripts/*)
        git_root=$(git rev-parse --show-toplevel) || return 2
        repo_root=$(cd "$git_root" && pwd -P) || return 2
        script_path=${executable#./}
        script_dir=$(cd "$repo_root/$(dirname "$script_path")" 2>/dev/null && pwd -P) || return 2
        case "$script_dir/" in
          "$repo_root/scripts/"*)
            canonical="$script_dir/$(basename "$script_path")"
            [ -f "$canonical" ] && [ -x "$canonical" ] && [ ! -L "$canonical" ] || return 2
            shift
            set -- "$canonical" "$@"
            ;;
          *)
            printf 'PREFILTER %s BLOCK: script escapes repository scripts directory: %s\n' "$label" "$executable" >&2
            printf 'PREFILTER ROUTE: return to 01-builder; do not spawn reviewers.\n' >&2
            return 2
            ;;
        esac
        ;;
      *)
        printf 'PREFILTER %s BLOCK: executable is not allowlisted: %s\n' "$label" "$executable" >&2
        printf 'PREFILTER ROUTE: return to 01-builder; do not spawn reviewers.\n' >&2
        return 2
        ;;
    esac
    printf 'PREFILTER %s COMMAND: %s\n' "$label" "$command"
    if "$@"; then
      printf 'PREFILTER %s PASS\n' "$label"
      return 0
    else
      status=$?
      printf 'PREFILTER %s FAIL exit=%s\n' "$label" "$status" >&2
      printf 'PREFILTER ROUTE: return to 01-builder; do not spawn reviewers.\n' >&2
      return "$status"
    fi
  }

  run_check lint "$lint_command" || exit $?
  run_check typecheck "$typecheck_command" || exit $?
  run_check unit-tests "$unit_test_command" || exit $?
  echo "PREFILTER COMPLETE: reviewers may spawn."
else
  "$@"
fi
