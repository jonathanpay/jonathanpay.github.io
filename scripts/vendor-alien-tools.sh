#!/usr/bin/env bash
# Copy the ALIEN tools into tools/ so the site can serve them.
#
# They live in jonathanpay/alien-rpg-tools. Unlike the Coriolis and Blade Runner
# tools they load their scripts by relative path, but they sit at tools/<name>/
# here all the same, so every tabletop tool has an address of the same shape.
#
# In CI, deploy.yml checks the repository out and passes the path:
#     scripts/vendor-alien-tools.sh .alien-tools
#
# Locally, run it with no arguments and it clones the pinned release itself:
#     ./scripts/vendor-alien-tools.sh
#
# Either way the copy is gitignored, so it never lands in a commit here. The
# release it takes comes from ALIEN_TOOLS_REF in .github/workflows/deploy.yml
# unless the environment already sets that variable.
set -euo pipefail

cd "$(dirname "$0")/.."
[ -d tools ] || { echo "run me from the repo root" >&2; exit 1; }

REPO=jonathanpay/alien-rpg-tools

# Every tool the other repository is expected to provide. If one is missing the
# build stops here rather than deploying a site with holes in it.
TOOLS="alien-worlds alien-colony alien-mission alien-marine alien-sheets"

src="${1:-}"
cleanup=""

if [ -z "$src" ]; then
  ref="${ALIEN_TOOLS_REF:-}"
  if [ -z "$ref" ]; then
    ref=$(sed -n 's/^  ALIEN_TOOLS_REF: *//p' .github/workflows/deploy.yml | head -1)
  fi
  [ -n "$ref" ] || { echo "no ALIEN_TOOLS_REF set, and none found in deploy.yml" >&2; exit 1; }

  src=$(mktemp -d)
  cleanup="$src"
  echo "cloning $REPO at $ref"
  git clone -q "https://github.com/$REPO.git" "$src"
  git -C "$src" checkout -q "$ref"
fi

[ -d "$src/tools" ] || { echo "$src/tools is not there: wrong path, or a failed checkout" >&2; exit 1; }

# Everything the other repository provides, noted before the checkout is cleaned
# up, so the .gitignore check below can still see what was copied.
VENDORED=$(ls "$src/tools")

cp -R "$src/tools/." tools/

missing=""
for t in $TOOLS; do
  [ -f "tools/$t/index.html" ] || missing="$missing $t"
done

[ -n "$cleanup" ] && rm -rf "$cleanup"

if [ -n "$missing" ]; then
  echo "the ALIEN tools are incomplete, missing:$missing" >&2
  exit 1
fi

# Rulebook data is never part of these tools and must never be
# served. .gitignore stops them being committed and _config.yml stops Jekyll
# publishing them, but this runs on every deploy, so it is the one check that
# fails the build rather than quietly leaving a file in place. Any hit here
# means a private file reached tools/ some way the other two did not cover.
private=$(find tools -name '*.private.json' -o -type d -name private | sort)
if [ -n "$private" ]; then
  echo "rulebook data found under tools/, which must never be published:" >&2
  echo "$private" | sed 's/^/  /' >&2
  echo "move it outside this repository; the tools import it in the browser." >&2
  exit 1
fi

# .gitignore names the vendored paths one by one, so it falls behind the moment
# the tools repository grows a directory — which it did, with tools/ctth-data/.
# The copy then sits there untracked, one `git add tools/` away from being
# committed back into this repository. Say so while it is still obvious.
if command -v git >/dev/null 2>&1 && git rev-parse --git-dir >/dev/null 2>&1; then
  unignored=""
  for entry in $VENDORED; do
    git check-ignore -q "tools/$entry" || unignored="$unignored tools/$entry"
  done
  if [ -n "$unignored" ]; then
    echo "warning: vendored but not in .gitignore:$unignored" >&2
    echo "         add them, or they can be committed into this repository by accident." >&2
  fi
fi

echo "vendored $(echo $TOOLS | wc -w) ALIEN tool(s) into tools/"
