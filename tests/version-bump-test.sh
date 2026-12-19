#!/usr/bin/env bash
# Run scripts/check-version-bump.sh against throwaway repositories and assert its verdicts.
set -uo pipefail
script="$(cd "$(dirname "$0")/.." && pwd)/scripts/check-version-bump.sh"
root=$(mktemp -d "${TMPDIR:-/tmp}/vbump.XXXXXX")
trap 'rm -rf "$root"' EXIT
fails=0

# Build a repo with one base commit, then apply the given change as a second commit.
make_repo() {
  local dir="$root/$1"
  mkdir -p "$dir/.claude-plugin" "$dir/skills/s" "$dir/docs"
  cd "$dir" || exit 1
  git init -q -b main
  git -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m root
  printf '{"name":"p","version":"0.1.0"}\n' > .claude-plugin/plugin.json
  echo a > skills/s/SKILL.md
  echo a > docs/note.md
  git add -A && git -c user.name=t -c user.email=t@example.com commit -q -m base
}

expect() {
  local name=$1 want=$2
  bash "$script" HEAD~1 > /dev/null 2>&1
  local got=$?
  if { [ "$want" = pass ] && [ $got -ne 0 ]; } || { [ "$want" = fail ] && [ $got -eq 0 ]; }; then
    echo "FAIL: $name: expected $want, exit $got"
    fails=$((fails + 1))
  fi
}

commit_all() { git add -A && git -c user.name=t -c user.email=t@example.com commit -q -m change; }

make_repo skill-no-bump
echo b > skills/s/SKILL.md; commit_all
expect "skill changed without bump" fail

make_repo skill-with-bump
echo b > skills/s/SKILL.md
printf '{"name":"p","version":"0.2.0"}\n' > .claude-plugin/plugin.json; commit_all
expect "skill changed with bump" pass

make_repo style-no-bump
mkdir -p output-styles; echo b > output-styles/x.md; commit_all
expect "output style added without bump" fail

make_repo docs-only
echo b > docs/note.md; commit_all
expect "docs only" pass

if [ "$fails" -gt 0 ]; then
  echo "$fails version-bump check(s) failed"
  exit 1
fi
echo "All version-bump checks passed"
