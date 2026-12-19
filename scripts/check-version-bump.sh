#!/usr/bin/env bash
# Fail when skills/ or output-styles/ changed since the merge base with BASE but plugin.json's version did not.
# Installed clients keep the old behavior until the version changes.
# Usage: check-version-bump.sh <base-ref>
set -euo pipefail
base=$(git merge-base "${1:?usage: check-version-bump.sh <base-ref>}" HEAD)
manifest=.claude-plugin/plugin.json

if git diff --quiet "$base" HEAD -- skills output-styles; then
  echo "No changes under skills/ or output-styles/"
  exit 0
fi

read_version() { python3 -c 'import json,sys; print(json.load(sys.stdin)["version"])'; }
old=$(git show "$base:$manifest" | read_version)
new=$(read_version < "$manifest")
if [ "$old" = "$new" ]; then
  echo "skills/ or output-styles/ changed but $manifest version is still $new: bump it and add a CHANGELOG.md entry" >&2
  exit 1
fi
echo "Version bumped: $old -> $new"
