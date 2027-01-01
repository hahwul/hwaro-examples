#!/usr/bin/env bash
set -euo pipefail
name="${1:?Usage: ruto pr -- NAME}"
scripts/sync-tags.sh
scripts/agent/verify.sh "$name"
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
trap 'git checkout "$CURRENT_BRANCH"' EXIT
if [ "$CURRENT_BRANCH" != "example/$name" ]; then
    git checkout -b "example/$name"
fi
git add manifest.json tags.json "examples/$name"
git commit -m "Add example: $name"
git push -u origin "example/$name"
gh pr create --title "Add example: $name" \
  --body "New example \`$name\` built via the agent pipeline (ruto full -- $name). Verified with scripts/agent/verify.sh."
