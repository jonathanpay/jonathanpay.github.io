# jonathanpay.github.io

Personal site for [jonathanpay.com](https://jonathanpay.com), built with Jekyll for GitHub Pages.

This repository is public, and everything in it that Jekyll can see is published. Four things that used to live here now don't.

## The design system

`Design System/` was a copy of the private `jonathanpay/jp-ds` repository, and Jekyll was publishing it: 60 files and 24 sitemap entries, the brand guidelines and the voice guidelines among them. It is no longer tracked here. `.gitignore` keeps it that way, so a local working copy is harmless.

There is a third copy at `jonathanpay/design-systems`, under `brands/jonathan-pay/`, which that repository's README calls the one source of truth. Which of the two is canonical is still open; neither is this one.

## The Coriolis tools

`tools/ctgd-*` and `tools/ctth-*` are `jonathanpay/coriolis-tools`. `deploy.yml` checks that repository out at the release pinned in `CORIOLIS_TOOLS_REF` and `scripts/vendor-coriolis-tools.sh` copies it into `tools/` before the build, so the tools keep their URLs.

For a local build with the tools in place:

    ./scripts/vendor-coriolis-tools.sh

The five stubs at `/tools/coriolis-sheets/`, `/tools/ctth-spreads/`, `/tools/icon-spreads/`, `/tools/mission-board/` and `/tools/voyage-chart-table/` are this site's own: old addresses redirecting to the current ones. They stay.

## The ALIEN tools

`tools/alien-worlds/` (Survey), `tools/alien-colony/` (Colony Cycle), `tools/alien-mission/` (Mission Briefing), `tools/alien-marine/` (Marine Builder), and `tools/alien-sheets/` (Sheets) are `jonathanpay/alien-rpg-tools`, vendored the same way: `deploy.yml` checks that repository out at `ALIEN_TOOLS_REF` and `scripts/vendor-alien-tools.sh` copies it into `tools/`. The workflow reads it with `github.token`, which works only while that repository is public; if it goes private, add a PAT with read access as the `ALIEN_TOOLS_TOKEN` secret.

For a local build with the tools in place:

    ./scripts/vendor-alien-tools.sh

## The design tools

`tools/carousel-maker/`, `tools/journaling-bible/`, `tools/kintsugi-overlay/` and `tools/paste-up/` are `jonathanpay/design-tools`, vendored the same way: `deploy.yml` checks that repository out at `DESIGN_TOOLS_REF` and `scripts/vendor-design-tools.sh` copies it into `tools/`.

For a local build with the tools in place:

    ./scripts/vendor-design-tools.sh

## The email tools

`/email-tools/` is 14 redirect stubs pointing at the Holistic Email Academy, which is where those tools now run. Their source is `jonathanpay/hea-email-tools`, along with the Email Maturity Assessment, whose old addresses under `/pilots/` and `/workshops/` redirect the same way.

## Building

    bundle install
    bundle exec jekyll build

`_notes/repo-split-plan.md` has the longer version of all of the above.
