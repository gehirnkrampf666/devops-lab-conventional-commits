#!/usr/bin/env bash
# Prints a Markdown changelog of the commits since the last tag.
# Usage: ./changelog.sh [path to a repository]     (default: sandbox/clippy)
set -euo pipefail
repo="${1:-$(dirname "$0")/sandbox/clippy}"

# Done for you: the last tag, and the subject line of every commit after it (one per line).
last=$(git -C "$repo" describe --tags --abbrev=0)
log=$(git -C "$repo" log "$last"..HEAD --format='%s')

# Done for you: prints one section.
#   $1 = the title, $2 = a regex that matches the commits that belong in it.
# It keeps the matching lines, removes the "type(scope): " prefix, and prints them as a list.
# A section with no matching commit is not printed at all.
section() {
  local lines
  lines=$(grep -E "$2" <<< "$log" | sed -E 's/^[a-z]+(\([a-z0-9-]+\))?!?: //' || true)
  if [ -n "$lines" ]; then
    echo "### $1"
    sed 's/^/- /' <<< "$lines"
    echo
  fi
}

echo "## Changes since $last"
echo

# TODO 1: BREAKING CHANGES: any type, optional scope, and a ! right before the colon.
#         Look at the Features line below and add the ! in the right place.
# section "BREAKING CHANGES" 'TODO'


section "BREAKING CHANGES" '^[a-z]+(\([a-z0-9-]+\))?!: '

# Example (done for you): feat, an optional scope, then ": " (no !, so breaking features are not listed twice).
section "Features" '^feat(\([a-z0-9-]+\))?: '

# TODO 2: Bug Fixes: like Features, but for fix.
section "Features" '^fix(\([a-z0-9-]+\))?: '
# section "Bug Fixes" 'TODO'

# docs, chore, wip and unstructured messages match none of the regexes above, so they are left out.
