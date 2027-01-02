#!/usr/bin/env sh
set -eu

helper=$(pwd)/templates/review-state.sh
tmp=$(mktemp -d "${TMPDIR:-/tmp}/vibe-review-state-test.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
export VIBE_REVIEW_STATE_DIR="$tmp/state"
scale=growth
revision=1111111111111111111111111111111111111111

mkdir "$tmp/repo"
cd "$tmp/repo"
git init -q
git config user.name "Vibe Test"
git config user.email "vibe-test@example.invalid"
cat > "$tmp/dependency-fixtures.txt" <<'EOF'
package.json
package-lock.json
pnpm-lock.yaml
yarn.lock
bun.lockb
bun.lock
go.mod
go.sum
go.work
go.work.sum
Cargo.toml
Cargo.lock
uv.lock
pyproject.toml
requirements.txt
requirements-dev.txt
setup.py
setup.cfg
Pipfile
Pipfile.lock
poetry.lock
composer.json
composer.lock
Gemfile
Gemfile.lock
pom.xml
gradle.lockfile
build.gradle
build.gradle.kts
gradle/libs.versions.toml
settings.gradle
settings.gradle.kts
packages.lock.json
packages.config
NuGet.Config
global.json
Directory.Build.props
Directory.Build.targets
Directory.Packages.props
dotnet/App.csproj
dotnet/App.fsproj
dotnet/App.vbproj
dotnet/App.nuspec
dotnet/App.props
dotnet/App.targets
EOF
mkdir tests
printf '%s\n' "baseline" > tests/source.test.ts
while IFS= read -r dependency; do
  mkdir -p "$(dirname "$dependency")"
  printf 'fixture=%s\n' "$dependency" > "$dependency"
done < "$tmp/dependency-fixtures.txt"
git add .
git commit -qm baseline
printf '%s\n' "example" > tests/source.test.ts

cat > "$tmp/evidence.md" <<'EOF'
route=FAST_TRACK
criteria=example
checks=PASS
EOF
cat > "$tmp/environment.md" <<'EOF'
target=ci
platform=Windows-x86_64
toolchain=node@20-git@2.50
scale_tier=growth
playbook_revision=1111111111111111111111111111111111111111
risk_scope=low
release=no
EOF
cat > "$tmp/pass.txt" <<'EOF'
VERDICT: PASS
RISK_SCOPE: low
NEXT_ACTION: COMPLETE
FILE[1]: example:1
FINDING[1]: none
IMPACT[1]: none
ACTION[1]: none
FILE[2]: none
FINDING[2]: none
IMPACT[2]: none
ACTION[2]: none
FILE[3]: none
FINDING[3]: none
IMPACT[3]: none
ACTION[3]: none
EOF
cat > "$tmp/too-large.txt" <<'EOF'
VERDICT: PASS
EOF
for n in $(seq 2 16); do printf 'FIELD%s: value\n' "$n"; done >> "$tmp/too-large.txt"
cp "$tmp/pass.txt" "$tmp/blank.txt"
sed -i '5cFINDING[1]:      ' "$tmp/blank.txt"
cp "$tmp/pass.txt" "$tmp/overlong.txt"
sed -i '5cFINDING[1]: aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa' "$tmp/overlong.txt"
cp "$tmp/pass.txt" "$tmp/file-invalid.txt"
sed -i '4cFILE[1]: nonsense' "$tmp/file-invalid.txt"
awk '{ printf "%s\r\n", $0 }' "$tmp/pass.txt" > "$tmp/crlf.txt"
head -c -1 "$tmp/pass.txt" > "$tmp/no-newline.txt"

sh -n "$helper"
first=$(sh "$helper" hash FAST_TRACK sample-task cycle-1 "$tmp/environment.md" "$tmp/evidence.md" tests/source.test.ts)
second=$(sh "$helper" hash FAST_TRACK sample-task cycle-1 "$tmp/environment.md" "$tmp/evidence.md" tests/source.test.ts)
[ "$first" = "$second" ]

printf '%s\n' "changed" > tests/source.test.ts
third=$(sh "$helper" hash FAST_TRACK sample-task cycle-1 "$tmp/environment.md" "$tmp/evidence.md" tests/source.test.ts)
[ "$first" != "$third" ]

fourth=$(sh "$helper" hash FAST_TRACK other-task cycle-1 "$tmp/environment.md" "$tmp/evidence.md" tests/source.test.ts)
[ "$third" != "$fourth" ]

cat > "$tmp/environment.md" <<'EOF'
target=production
platform=Windows-x86_64
toolchain=node@20-git@2.50
scale_tier=growth
playbook_revision=1111111111111111111111111111111111111111
risk_scope=low
release=no
EOF
fifth=$(sh "$helper" hash FAST_TRACK other-task cycle-1 "$tmp/environment.md" "$tmp/evidence.md" tests/source.test.ts)
[ "$fourth" != "$fifth" ]

if sh "$helper" hash FULL other-task cycle-1 "$tmp/missing.md" "$tmp/evidence.md" tests/source.test.ts >/dev/null 2>&1; then
  echo "Missing environment did not fail." >&2
  exit 1
fi
if sh "$helper" hash FULL other-task cycle-1 "$tmp/environment.md" "$tmp/missing.md" tests/source.test.ts >/dev/null 2>&1; then
  echo "Missing evidence did not fail." >&2
  exit 1
fi
cat > "$tmp/whitespace-environment.md" <<'EOF'
target=ci
platform=Windows-x86_64
toolchain=WHITESPACE
scale_tier=growth
playbook_revision=1111111111111111111111111111111111111111
risk_scope=low
release=no
EOF
sed -i 's/WHITESPACE/    /' "$tmp/whitespace-environment.md"
if sh "$helper" hash FAST_TRACK whitespace-task cycle-1 "$tmp/whitespace-environment.md" "$tmp/evidence.md" tests/source.test.ts >/dev/null 2>&1; then
  echo "Whitespace-only environment value did not fail." >&2
  exit 1
fi
if sh "$helper" hash FULL other-task cycle-1 "$tmp/environment.md" "$tmp/evidence.md" >/dev/null 2>&1; then
  echo "Omitted changed path did not fail." >&2
  exit 1
fi

[ "$(sh "$helper" get "$first" spec FAST_TRACK sample-task cycle-1 "$scale" "$revision")" = "STATE_MISS" ]
sh "$helper" put "$first" spec "$tmp/pass.txt" FAST_TRACK sample-task cycle-1 "$scale" "$revision" >/dev/null
sh "$helper" get "$first" spec FAST_TRACK sample-task cycle-1 "$scale" "$revision" > "$tmp/roundtrip.txt"
cmp -s "$tmp/pass.txt" "$tmp/roundtrip.txt" || {
  echo "Verdict did not round-trip exactly." >&2
  exit 1
}
printf '%s\n' 'tamper' >> "$VIBE_REVIEW_STATE_DIR/$first/spec.txt"
[ "$(sh "$helper" get "$first" spec FAST_TRACK sample-task cycle-1 "$scale" "$revision")" = "STATE_BYPASS" ]
cp "$tmp/pass.txt" "$VIBE_REVIEW_STATE_DIR/$first/spec.txt"
if sh "$helper" put "$first" spec "$tmp/too-large.txt" FAST_TRACK sample-task cycle-1 "$scale" "$revision" >/dev/null 2>&1; then
  echo "Oversized verdict was accepted." >&2
  exit 1
fi
for invalid in blank overlong file-invalid crlf no-newline; do
  if sh "$helper" put "$first" spec "$tmp/$invalid.txt" FAST_TRACK sample-task cycle-1 "$scale" "$revision" >/dev/null 2>&1; then
    echo "Invalid verdict accepted: $invalid" >&2
    exit 1
  fi
done
sed -i 's/^task=sample-task$/task=tampered-task/' "$VIBE_REVIEW_STATE_DIR/$first/scope.meta"
[ "$(sh "$helper" get "$first" spec FAST_TRACK sample-task cycle-1 "$scale" "$revision")" = "STATE_BYPASS" ]
if sh "$helper" get "../unsafe" spec >/dev/null 2>&1; then
  echo "Traversal token accepted." >&2
  exit 1
fi
printf '%s\n' outside > "$tmp/outside.txt"
if sh "$helper" hash FAST_TRACK outside-task cycle-1 "$tmp/environment.md" "$tmp/evidence.md" "../outside.txt" >/dev/null 2>&1; then
  echo "External path was accepted." >&2
  exit 1
fi
mkdir "$tmp/outside-dir"
ln -s "$tmp/outside-dir" external-dir
if [ ! -L external-dir ]; then
  rm -rf external-dir
  mkdir external-dir
fi
if sh "$helper" hash FAST_TRACK symlink-task cycle-1 "$tmp/environment.md" "$tmp/evidence.md" tests/source.test.ts external-dir >/dev/null 2>&1; then
  echo "External directory symlink was accepted." >&2
  exit 1
fi
rm -rf external-dir

cp "$tmp/environment.md" "$tmp/duplicate-environment.md"
printf '%s\n' 'release=yes' >> "$tmp/duplicate-environment.md"
if sh "$helper" hash FAST_TRACK duplicate-task cycle-1 "$tmp/duplicate-environment.md" "$tmp/evidence.md" tests/source.test.ts >/dev/null 2>&1; then
  echo "Duplicate scope field was accepted." >&2
  exit 1
fi

while IFS= read -r dependency; do
  [ "$(sh "$helper" classify-dependency "$dependency")" = "DEPENDENCY" ]
done < "$tmp/dependency-fixtures.txt"
for near_miss in source.ts dependencies.md not-a-lock.json bun.locked packages.config.txt; do
  [ "$(sh "$helper" classify-dependency "$near_miss")" = "NOT_DEPENDENCY" ]
done

representative_index=0
for dependency in package-lock.json dotnet/App.csproj go.work; do
  rm -f "$dependency"
  dependency_task="deleted-representative-$representative_index"
  dependency_hash=$(sh "$helper" hash FAST_TRACK "$dependency_task" cycle-1 "$tmp/environment.md" "$tmp/evidence.md" tests/source.test.ts "$dependency")
  [ -n "$dependency_hash" ]
  [ "$(sh "$helper" get "$dependency_hash" spec FAST_TRACK "$dependency_task" cycle-1 "$scale" "$revision")" = "STATE_BYPASS" ]
  [ "$(sh "$helper" put "$dependency_hash" spec "$tmp/pass.txt" FAST_TRACK "$dependency_task" cycle-1 "$scale" "$revision")" = "STATE_BYPASS" ]
  git restore "$dependency"
  representative_index=$((representative_index + 1))
done

cat > "$tmp/environment.md" <<'EOF'
target=ci
platform=Windows-x86_64
toolchain=node@20
scale_tier=growth
playbook_revision=1111111111111111111111111111111111111111
risk_scope=risk
release=no
EOF
cat > "$tmp/evidence.md" <<'EOF'
route=FULL
criteria=example
checks=PASS
EOF
risk_hash=$(sh "$helper" hash FULL risk-task cycle-1 "$tmp/environment.md" "$tmp/evidence.md" tests/source.test.ts package-lock.json)
[ "$(sh "$helper" get "$risk_hash" spec FULL risk-task cycle-1 "$scale" "$revision")" = "STATE_BYPASS" ]
[ "$(sh "$helper" put "$risk_hash" spec "$tmp/pass.txt" FULL risk-task cycle-1 "$scale" "$revision")" = "STATE_BYPASS" ]

cat > "$tmp/environment.md" <<'EOF'
target=ci
platform=Windows-x86_64
toolchain=node@20
scale_tier=growth
playbook_revision=1111111111111111111111111111111111111111
risk_scope=release
release=yes
EOF
cat > "$tmp/evidence.md" <<'EOF'
route=PROMOTE
criteria=example
checks=PASS
EOF
promote_hash=$(sh "$helper" hash PROMOTE release-task cycle-1 "$tmp/environment.md" "$tmp/evidence.md" tests/source.test.ts package-lock.json)
[ "$(sh "$helper" get "$promote_hash" spec PROMOTE release-task cycle-1 "$scale" "$revision")" = "STATE_BYPASS" ]

echo "Review evidence state is verified."
