#!/usr/bin/env sh
set -eu

state_dir=${VIBE_REVIEW_STATE_DIR:-.vibe/local/review-state}
mode=${1:-}

usage() {
  echo "Usage: $0 hash <route> <task> <cycle> <environment-file> <evidence-file> <paths...> | classify-dependency <path> | get <hash> <reviewer> <route> <task> <cycle> <scale_tier> <revision> | put <hash> <reviewer> <verdict-file> <route> <task> <cycle> <scale_tier> <revision>" >&2
  exit 2
}

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum
  else
    shasum -a 256
  fi
}

if [ "$mode" != classify-dependency ]; then
  [ "$#" -ge 3 ] || usage
fi
valid_token() {
  case "$1" in
    *[!0-9A-Za-z_.-]*|"") return 1 ;;
    *) return 0 ;;
  esac
}
is_dependency_path() {
  printf '%s\n' "$1" |
    grep -Eq '(^|/)(package(-lock)?\.json|pnpm-lock\.yaml|yarn\.lock|bun\.lockb?|go\.(mod|sum|work|work.sum)|Cargo\.(toml|lock)|uv\.lock|pyproject\.toml|requirements[^/]*\.txt|setup\.(py|cfg)|Pipfile(\.lock)?|poetry\.lock|composer\.(json|lock)|Gemfile(\.lock)?|pom\.xml|gradle\.lockfile|build\.gradle(.kts)?|gradle/libs\.versions\.toml|settings\.gradle(.kts)?|packages\.(lock\.json|config)|NuGet\.Config|global\.json|Directory\.(Build\.(props|targets)|Packages\.props)|[^/]+\.(csproj|fsproj|vbproj|nuspec|props|targets))$'
}
is_risk_path() {
  printf '%s\n' "$1" |
    grep -Eqi '(^|/)(auth|security|privacy|infra(structure)?|migration|migrations|schema|schemas|api|apis|routes?|database|db|terraform|k8s|helm)(/|\\.|-|_)|(^|/).*(auth|secret|credential|permission|authorization|migration|schema|route|api|infra).*$'
}
is_fast_track_path() {
  printf '%s\n' "$1" |
    grep -Eqi '(^|/)(README(\.[^/]*)?|CHANGELOG(\.[^/]*)?|docs?/)|(^|/).*\.md$|(^|/).*?\.(css|scss|sass|less)$|(^|/)(tests?|specs?|fixtures?)/|(^|/).*?(test|spec|fixture)s?\.[^/]+$'
}
assert_parent_contained() {
  path_value=$1
  repo_value=$2
  relative_parent=$(dirname "$path_value")
  cursor=$relative_parent
  while [ "$cursor" != "." ] && [ "$cursor" != "/" ]; do
    [ ! -L "$repo_value/$cursor" ] || return 2
    next=$(dirname "$cursor")
    [ "$next" != "$cursor" ] || return 2
    cursor=$next
  done
  resolved_parent=$(realpath "$repo_value/$relative_parent") || return 2
  case "$resolved_parent/" in
    "$repo_value/"*) return 0 ;;
    *) return 2 ;;
  esac
}
assert_reusable_scope() {
  meta_path=$1
  expected_hash=$2
  expected_route=$3
  expected_task=$4
  expected_cycle=$5
  expected_scale=$6
  expected_revision=$7
  [ -f "$meta_path" ] || return 1
  [ "$(wc -l < "$meta_path" | tr -d ' ')" -eq 11 ] || return 1
  for key in allow_reuse risk_scope route task cycle branch head scale_tier playbook_revision release key; do
    [ "$(grep -c "^${key}=" "$meta_path" || true)" -eq 1 ] || return 1
  done
  [ "$(sed -n 's/^allow_reuse=//p' "$meta_path")" = yes ] || return 1
  [ "$(sed -n 's/^risk_scope=//p' "$meta_path")" = low ] || return 1
  [ "$(sed -n 's/^route=//p' "$meta_path")" = FAST_TRACK ] || return 1
  [ "$expected_route" = FAST_TRACK ] || return 1
  [ "$(sed -n 's/^task=//p' "$meta_path")" = "$expected_task" ] || return 1
  [ "$(sed -n 's/^cycle=//p' "$meta_path")" = "$expected_cycle" ] || return 1
  [ "$(sed -n 's/^branch=//p' "$meta_path")" = "$(git branch --show-current)" ] || return 1
  [ "$(sed -n 's/^head=//p' "$meta_path")" = "$(git rev-parse HEAD)" ] || return 1
  [ "$(sed -n 's/^scale_tier=//p' "$meta_path")" = "$expected_scale" ] || return 1
  [ "$(sed -n 's/^playbook_revision=//p' "$meta_path")" = "$expected_revision" ] || return 1
  [ "$(sed -n 's/^release=//p' "$meta_path")" = no ] || return 1
  [ "$(sed -n 's/^key=//p' "$meta_path")" = "$expected_hash" ] || return 1
}
case "$mode" in
  classify-dependency)
    [ "$#" -eq 2 ] || usage
    if is_dependency_path "$2"; then
      echo DEPENDENCY
    else
      echo NOT_DEPENDENCY
    fi
    ;;
  hash)
    route=$2
    task=$3
    cycle=$4
    environment=$5
    evidence=$6
    [ "$#" -ge 6 ] || usage
    valid_token "$task" || usage
    valid_token "$cycle" || usage
    shift 6
    [ -f "$environment" ] || {
      echo "UNVERIFIED reason=environment-file-missing" >&2
      exit 2
    }
    [ -f "$evidence" ] || {
      echo "UNVERIFIED reason=evidence-file-missing" >&2
      exit 2
    }
    evidence_route_count=$(grep -c '^route=' "$evidence" || true)
    [ "$evidence_route_count" -eq 1 ] || {
      echo "UNVERIFIED reason=evidence-route-count-invalid" >&2
      exit 2
    }
    [ "$(sed -n 's/^route=//p' "$evidence")" = "$route" ] || {
      echo "UNVERIFIED reason=evidence-route-mismatch" >&2
      exit 2
    }
    for required in target platform toolchain scale_tier playbook_revision risk_scope release; do
      count=$(grep -c "^${required}=" "$environment" || true)
      [ "$count" -eq 1 ] || {
        echo "UNVERIFIED reason=environment-field-count-invalid field=$required count=$count" >&2
        exit 2
      }
      grep -Eq "^${required}=.*[^[:space:]].*$" "$environment" || {
        echo "UNVERIFIED reason=environment-field-missing field=$required" >&2
        exit 2
      }
    done
    scale_tier=$(sed -n 's/^scale_tier=//p' "$environment" | head -n 1)
    playbook_revision=$(sed -n 's/^playbook_revision=//p' "$environment" | head -n 1)
    risk_scope=$(sed -n 's/^risk_scope=//p' "$environment" | head -n 1)
    release=$(sed -n 's/^release=//p' "$environment" | head -n 1)
    case "$scale_tier" in niche|growth|enterprise) ;; *) echo "UNVERIFIED reason=scale-tier-invalid" >&2; exit 2 ;; esac
    case "$risk_scope" in low|risk|release) ;; *) echo "UNVERIFIED reason=risk-scope-invalid" >&2; exit 2 ;; esac
    case "$release" in yes|no) ;; *) echo "UNVERIFIED reason=release-field-invalid" >&2; exit 2 ;; esac
    case "$route" in
      FAST_TRACK)
        [ "$risk_scope" = low ] && [ "$release" = no ] || {
          echo "UNVERIFIED reason=action-route-scope-inconsistent" >&2
          exit 2
        }
        ;;
      FULL)
        [ "$risk_scope" = risk ] && [ "$release" = no ] || {
          echo "UNVERIFIED reason=action-route-scope-inconsistent" >&2
          exit 2
        }
        ;;
      PROMOTE)
        [ "$risk_scope" = release ] && [ "$release" = yes ] || {
          echo "UNVERIFIED reason=action-route-scope-inconsistent" >&2
          exit 2
        }
        ;;
      *) echo "UNVERIFIED reason=action-route-invalid" >&2; exit 2 ;;
    esac
    case "$playbook_revision" in
      ????????????????????????????????????????|????????????????????????????????????????????????????????????????)
        ;;
      *)
        echo "UNVERIFIED reason=playbook-revision-invalid" >&2
        exit 2
        ;;
    esac
    case "$playbook_revision" in *[!0-9a-fA-F]*) echo "UNVERIFIED reason=playbook-revision-invalid" >&2; exit 2 ;; esac
    branch=$(git branch --show-current)
    head=$(git rev-parse HEAD)
    git_root=$(git rev-parse --show-toplevel)
    repo_root=$(cd "$git_root" && pwd -P)
    dependency_changed=0
    risk_path_changed=0
    material=$(mktemp "${TMPDIR:-/tmp}/vibe-review-state.XXXXXX")
    trap 'rm -f "$material"' EXIT HUP INT TERM
    {
      printf 'route=%s\n' "$route"
      printf 'task=%s\n' "$task"
      printf 'cycle=%s\n' "$cycle"
      printf 'branch=%s\n' "$branch"
      printf 'head=%s\n' "$head"
      printf 'platform=%s\n' "$(uname -srm)"
      printf 'git=%s\n' "$(git --version)"
      printf '%s\n' '--- environment ---'
      cat "$environment"
      printf '%s\n' '--- evidence ---'
      cat "$evidence"
      printf '%s\n' '--- paths ---'
      for path do
        printf 'path=%s\n' "$path"
        [ ! -L "$path" ] || {
          printf 'UNVERIFIED reason=path-symlink-not-allowed path=%s\n' "$path" >&2
          exit 2
        }
        case "$path" in
          /*|../*|*/../*|*/..|..)
            printf 'UNVERIFIED reason=path-outside-repository path=%s\n' "$path" >&2
            exit 2
            ;;
        esac
        assert_parent_contained "$path" "$repo_root" || {
          printf 'UNVERIFIED reason=path-parent-outside-or-symlink path=%s\n' "$path" >&2
          exit 2
        }
        if [ -f "$path" ]; then
          before=$(realpath "$path") || exit 2
          case "$before/" in
            "$repo_root/"*) ;;
            *) printf 'UNVERIFIED reason=path-outside-repository path=%s\n' "$path" >&2; exit 2 ;;
          esac
          blob_before=$(git hash-object "$path")
          assert_parent_contained "$path" "$repo_root" || exit 2
          after=$(realpath "$path") || exit 2
          blob_after=$(git hash-object "$path")
          [ "$before" = "$after" ] && [ "$blob_before" = "$blob_after" ] || {
            printf 'UNVERIFIED reason=path-changed-during-hash path=%s\n' "$path" >&2
            exit 2
          }
          printf 'blob=%s\n' "$blob_after"
        elif [ -e "$path" ]; then
          printf 'UNVERIFIED reason=path-not-regular-or-outside-repository path=%s\n' "$path" >&2
          exit 2
        elif git ls-files --error-unmatch "$path" >/dev/null 2>&1; then
          printf 'deleted previous-blob='
          git rev-parse "HEAD:$path"
        else
          printf 'UNVERIFIED reason=path-not-regular-or-outside-repository path=%s\n' "$path" >&2
          exit 2
        fi
      done
      requested=$(mktemp "${TMPDIR:-/tmp}/vibe-review-requested.XXXXXX")
      changed=$(mktemp "${TMPDIR:-/tmp}/vibe-review-changed.XXXXXX")
      trap 'rm -f "$material" "$requested" "$changed"' EXIT HUP INT TERM
      printf '%s\n' "$@" | sort -u > "$requested"
      {
        git diff --name-only
        git diff --cached --name-only
        git ls-files --others --exclude-standard
      } | sort -u > "$changed"
      while IFS= read -r changed_path; do
        [ -n "$changed_path" ] || continue
        grep -Fqx "$changed_path" "$requested" || {
          printf 'UNVERIFIED reason=changed-path-omitted path=%s\n' "$changed_path" >&2
          exit 2
        }
        if is_dependency_path "$changed_path"; then
          dependency_changed=1
        fi
        if is_risk_path "$changed_path" || ! is_fast_track_path "$changed_path"; then
          risk_path_changed=1
        fi
      done < "$changed"
      printf '%s\n' '--- diff ---'
      git diff --binary --no-ext-diff -- "$@"
      git diff --cached --binary --no-ext-diff -- "$@"
      printf '%s\n' '--- dependencies ---'
      dependencies=$(mktemp "${TMPDIR:-/tmp}/vibe-review-dependencies.XXXXXX")
      tracked_paths=$(git ls-files)
      printf '%s\n' "$tracked_paths" |
        grep -E '(^|/)(package(-lock)?\.json|pnpm-lock\.yaml|yarn\.lock|bun\.lockb?|go\.(mod|sum|work|work.sum)|Cargo\.(toml|lock)|uv\.lock|pyproject\.toml|requirements[^/]*\.txt|setup\.(py|cfg)|Pipfile(\.lock)?|poetry\.lock|composer\.(json|lock)|Gemfile(\.lock)?|pom\.xml|gradle\.lockfile|build\.gradle(.kts)?|gradle/libs\.versions\.toml|settings\.gradle(.kts)?|packages\.(lock\.json|config)|NuGet\.Config|global\.json|Directory\.(Build\.(props|targets)|Packages\.props)|[^/]+\.(csproj|fsproj|vbproj|nuspec|props|targets))$' > "$dependencies" || true
      while IFS= read -r dependency_path; do
        [ -n "$dependency_path" ] || continue
        printf 'dependency=%s blob=' "$dependency_path"
        if [ -f "$dependency_path" ]; then
          git hash-object "$dependency_path"
        elif git ls-files --error-unmatch "$dependency_path" >/dev/null 2>&1; then
          git rev-parse "HEAD:$dependency_path"
        else
          echo "UNVERIFIED reason=dependency-missing-or-untracked path=$dependency_path" >&2
          exit 2
        fi
      done < "$dependencies"
      rm -f "$dependencies"
    } > "$material"
    hash=$(sha256 < "$material" | awk '{print $1}')
    if [ "$risk_scope" = low ] && [ "$route" = FAST_TRACK ] && [ "$release" = no ] &&
       [ "$dependency_changed" -eq 0 ] && [ "$risk_path_changed" -eq 0 ]; then
      mkdir -p "$state_dir/$hash"
      {
        printf 'allow_reuse=yes\n'
        printf 'risk_scope=%s\n' "$risk_scope"
        printf 'route=%s\n' "$route"
        printf 'task=%s\n' "$task"
        printf 'cycle=%s\n' "$cycle"
        printf 'branch=%s\n' "$branch"
        printf 'head=%s\n' "$head"
        printf 'scale_tier=%s\n' "$scale_tier"
        printf 'playbook_revision=%s\n' "$playbook_revision"
        printf 'release=%s\n' "$release"
        printf 'key=%s\n' "$hash"
      } > "$state_dir/$hash/scope.meta"
    fi
    printf '%s\n' "$hash"
    rm -f "$material" "$requested" "$changed"
    trap - EXIT HUP INT TERM
    ;;
  get)
    [ "$#" -eq 8 ] || usage
    hash=$2
    reviewer=$3
    expected_route=$4
    expected_task=$5
    expected_cycle=$6
    expected_scale=$7
    expected_revision=$8
    case "$hash" in
      *[!0-9a-f]*|"") usage ;;
    esac
    valid_token "$reviewer" || usage
    file="$state_dir/$hash/$reviewer.txt"
    meta="$state_dir/$hash/scope.meta"
    if ! assert_reusable_scope "$meta" "$hash" "$expected_route" "$expected_task" "$expected_cycle" "$expected_scale" "$expected_revision"; then
      echo "STATE_BYPASS"
      exit 0
    fi
    [ -f "$file" ] || {
      echo "STATE_MISS"
      exit 0
    }
    digest_file="$state_dir/$hash/$reviewer.sha256"
    [ -f "$digest_file" ] || {
      echo "STATE_BYPASS"
      exit 0
    }
    expected_digest=$(cat "$digest_file")
    case "$expected_digest" in
      ????????????????????????????????????????????????????????????????)
        ;;
      *)
        echo "STATE_BYPASS"
        exit 0
        ;;
    esac
    case "$expected_digest" in *[!0-9a-f]*) echo "STATE_BYPASS"; exit 0 ;; esac
    [ "$(wc -l < "$digest_file" | tr -d ' ')" -eq 0 ] || {
      echo "STATE_BYPASS"
      exit 0
    }
    [ "$(sha256 < "$file" | awk '{print $1}')" = "$expected_digest" ] || {
      echo "STATE_BYPASS"
      exit 0
    }
    sed -n '1,15p' "$file"
    ;;
  put)
    [ "$#" -eq 9 ] || usage
    hash=$2
    reviewer=$3
    verdict_file=$4
    expected_route=$5
    expected_task=$6
    expected_cycle=$7
    expected_scale=$8
    expected_revision=$9
    case "$hash" in
      *[!0-9a-f]*|"") usage ;;
    esac
    valid_token "$reviewer" || usage
    [ -f "$verdict_file" ] || usage
    lines=$(wc -l < "$verdict_file" | tr -d ' ')
    [ "$lines" -eq 15 ] || {
      echo "UNVERIFIED reason=review-state-shape-invalid" >&2
      exit 2
    }
    if od -An -tx1 "$verdict_file" | grep -q ' 0d'; then
      echo "UNVERIFIED reason=review-state-newline-invalid" >&2
      exit 2
    fi
    awk '
      NR==1 && $0 !~ /^VERDICT: (PASS|PASS WITH NITS|BLOCK)$/ { exit 1 }
      NR==2 && $0 !~ /^RISK_SCOPE: (low|risk|release)$/ { exit 1 }
      NR==3 && $0 !~ /^NEXT_ACTION: (COMPLETE|REMEDIATE|GATEKEEPER|ESCALATE)$/ { exit 1 }
      NR==4 && $0 !~ /^FILE\[1\]: / { exit 1 }
      NR==5 && $0 !~ /^FINDING\[1\]: / { exit 1 }
      NR==6 && $0 !~ /^IMPACT\[1\]: / { exit 1 }
      NR==7 && $0 !~ /^ACTION\[1\]: / { exit 1 }
      NR==8 && $0 !~ /^FILE\[2\]: / { exit 1 }
      NR==9 && $0 !~ /^FINDING\[2\]: / { exit 1 }
      NR==10 && $0 !~ /^IMPACT\[2\]: / { exit 1 }
      NR==11 && $0 !~ /^ACTION\[2\]: / { exit 1 }
      NR==12 && $0 !~ /^FILE\[3\]: / { exit 1 }
      NR==13 && $0 !~ /^FINDING\[3\]: / { exit 1 }
      NR==14 && $0 !~ /^IMPACT\[3\]: / { exit 1 }
      NR==15 && $0 !~ /^ACTION\[3\]: / { exit 1 }
      NR>=4 {
        value=$0
        sub(/^[A-Z]+\[[123]\]: /, "", value)
        gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
        if (length(value) == 0 || length(value) > 160) exit 1
        if ((NR == 4 || NR == 8 || NR == 12) && value != "none" && value !~ /^.+:[0-9]+$/) exit 1
      }
      END { if (NR != 15) exit 1 }
    ' "$verdict_file" || {
      echo "UNVERIFIED reason=review-state-shape-invalid" >&2
      exit 2
    }
    meta="$state_dir/$hash/scope.meta"
    assert_reusable_scope "$meta" "$hash" "$expected_route" "$expected_task" "$expected_cycle" "$expected_scale" "$expected_revision" || {
      echo "STATE_BYPASS"
      exit 0
    }
    cp "$verdict_file" "$state_dir/$hash/$reviewer.txt"
    sha256 < "$verdict_file" | awk '{printf "%s", $1}' > "$state_dir/$hash/$reviewer.sha256"
    echo "STATE_SAVED key=$hash reviewer=$reviewer"
    ;;
  *)
    usage
    ;;
esac
