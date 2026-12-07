#!/usr/bin/env bash
# Copy the design tools into tools/ so the site can serve them.
#
# They live in jonathanpay/design-tools: the Carousel Maker, the Journaling
# Bible Generator, the Kintsugi Overlay Generator and Paste-up. They sit at
# tools/<name>/ here, exactly as they did before December 2026 when they were
# part of this repository, so their addresses do not change.
#
# In CI, deploy.yml checks the repository out and passes the path:
#     scripts/vendor-design-tools.sh .design-tools
#
# Locally, run it with no arguments and it clones the pinned release itself:
#     ./scripts/vendor-design-tools.sh
#
# Either way the copy is gitignored, so it never lands in a commit here. The
# release it takes comes from DESIGN_TOOLS_REF in .github/workflows/deploy.yml
# unless the environment already sets that variable. A local clone of a
# private repository needs your own git credentials; CI uses a token.
set -euo pipefail

cd "$(dirname "$0")/.."
[ -d tools ] || { echo "run me from the repo root" >&2; exit 1; }

REPO=jonathanpay/design-tools

# Every tool the other repository is expected to provide. If one is missing the
# build stops here rather than deploying a site with holes in it.
TOOLS="carousel-maker journaling-bible kintsugi-overlay paste-up"

src="${1:-}"
cleanup=""

if [ -z "$src" ]; then
  ref="${DESIGN_TOOLS_REF:-}"
  if [ -z "$ref" ]; then
    ref=$(sed -n 's/^  DESIGN_TOOLS_REF: *//p' .github/workflows/deploy.yml | head -1)
  fi
  [ -n "$ref" ] || { echo "no DESIGN_TOOLS_REF set, and none found in deploy.yml" >&2; exit 1; }

  src=$(mktemp -d)
  cleanup="$src"
  echo "cloning $REPO at $ref"
  git clone -q "https://github.com/$REPO.git" "$src"
  git -C "$src" checkout -q "$ref"
fi

[ -d "$src/tools" ] || { echo "$src/tools is not there: wrong path, or a failed checkout" >&2; exit 1; }

# Noted before the checkout is cleaned up, so the .gitignore check below can
# still see what was copied.
VENDORED=$(ls "$src/tools")

# The Coriolis tools are vendored into the same tools/ directory. Two
# repositories each providing a file at the same path would mean one silently
# replaces the other, depending on which script ran last. Refuse instead.
clash=""
for entry in $VENDORED; do
  if [ -e "tools/$entry" ] && git ls-files --error-unmatch "tools/$entry" >/dev/null 2>&1; then
    clash="$clash tools/$entry"
  fi
done
if [ -n "$clash" ]; then
  echo "$REPO provides paths this repository already tracks:$clash" >&2
  echo "rename one side; vendoring would overwrite the site's own files." >&2
  [ -n "$cleanup" ] && rm -rf "$cleanup"
  exit 1
fi

cp -R "$src/tools/." tools/

[ -n "$cleanup" ] && rm -rf "$cleanup"

missing=""
for t in $TOOLS; do
  [ -f "tools/$t/index.html" ] || missing="$missing $t"
done
if [ -n "$missing" ]; then
  echo "the design tools are incomplete, missing:$missing" >&2
  exit 1
fi

# .gitignore names the vendored paths one by one, so it falls behind the moment
# the tools repository grows a directory. The copy then sits there untracked,
# one `git add tools/` away from being committed back into this repository.
# Say so while it is still obvious.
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

echo "vendored $(echo $TOOLS | wc -w) design tools into tools/"
