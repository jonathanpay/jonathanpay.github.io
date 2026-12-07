Repo split plan — tools on jonathanpay.com
==========================================

Written 2026-12-06. This file is in a public repo: it names paths and
decisions, and carries no credentials, no rulebook text and no private data.

Why
---

Three things are tangled:

1. The HEA email tools moved out of this repo in November 2026, but the move
   landed in two repositories, and neither is complete on its own.
2. The Coriolis tools' code is public in this repo while the tables they run on
   are private in `coriolis-rpg`. One product, two repos, split down the middle.
3. `Design System/` is a copy of the private `jp-ds` repo, tracked and public
   here, with a third copy at `design-systems/brands/jonathan-pay`.

The deciding constraint: this repo *is* the deployment. Jekyll builds it,
`.github/workflows/deploy.yml` pushes it to Pages, and `/tools/index.html`
links tools as relative URLs. Anything that leaves needs a route back to
`jonathanpay.com/tools/…`, or the URLs the redirect stubs were written to
preserve break anyway.

Chosen route: **the tools repo is the source of truth, and the site's build
vendors a tagged release into `tools/` at build time.** URLs stay byte-identical.
The cost is a release step on every tool change.


1. HEA email tools — one repo, not two
--------------------------------------

### State as of 2026-12-06

| | `hea-email-tools` | `hea-email-tools-wordpress` |
|---|---|---|
| Commits | 80, back to 2026-05-26 | 2, from 2026-11-26 |
| Default branch | `main` | `master` |
| Tool page sources | `wordpress/email-tools-pages/` | `email-tools/` (identical bytes) |
| `email-tools/assets/` | yes | yes |
| Course sections in page copy | no | yes |
| `hea-blog-course-promo` plugin | no | yes |
| Maturity assessment | yes | no |
| `_archive/`, `wordpress/apps-script/` | yes | no |
| Built `hea-email-tools` plugin | identical in both | identical in both |

`hea-email-tools` holds the history. `hea-email-tools-wordpress` holds the newer
work. Each README claims to be *the* November move out of this repo, and the
WordPress one also claims "Local only: this folder has no Git remote, and
nothing here goes to GitHub" — it is a private GitHub repo as of 2026-12-04.

### Decision

`hea-email-tools` survives: it keeps the history and the better name. Content
comes from `hea-email-tools-wordpress`:

- Tool pages move to `email-tools/*.html`, beside the `email-tools/assets/`
  they already use. Drop `wordpress/email-tools-pages/`.
- Fonts move to `wordpress/fonts/`, shared by both plugin builds, rather than
  being reached through `wordpress/hea-maturity-assessment/assets/fonts`.
- Take the course-section work: `wordpress/email-tools-page-copy.md`,
  the second-H2 handling in `wordpress/build-email-tools.mjs`, and the
  regenerated `wordpress/email-tools-page-content/`.
- Take `wordpress/hea-blog-course-promo/`, its build script, and
  `tests/blog-course-promo*.mjs` with `tests/fixtures/`.
- Keep the assessment, `_archive/`, `apps-script/` and `wordpress/README.md`
  as they are.
- Rewrite `README.md`: one repo, what is in it, no claim about remotes.

Then archive `hea-email-tools-wordpress` on GitHub. Nothing is lost — its two
commits are a snapshot, and their content lands here.

### Verify

`node --test "tests/*.test.mjs"` from the repo root, Node 22+. The workshop
browser test needs Playwright and has been flaky on full runs; a rerun that
passes is a pass.


2. Coriolis tools — their own repo
----------------------------------

### What moves

From this repo:

- `tools/ctgd-delve/`, `tools/ctgd-sheets/`, `tools/ctgd-voyage/`
- `tools/ctth-atlas/`, `tools/ctth-mission/`, `tools/ctth-readings/`,
  `tools/ctth-sheets/`, `tools/ctth-system/`
- `tools/ctgd-campaign.js`, `tools/ctgd-sphere.js`,
  `tools/ctth-campaign.js`, `tools/ctth-horizon.js`
- `tests/*.test.mjs` — all seven are Coriolis; this repo has no other tests
- `_notes/ctgd-tools-prd.md`

Staying here: the five redirect stubs at `tools/coriolis-sheets/`,
`tools/ctth-spreads/`, `tools/icon-spreads/`, `tools/mission-board/` and
`tools/voyage-chart-table/`. They are site URLs, not tool code, and they must
keep resolving.

From `coriolis-rpg`: `Tools Data/*.private.json` joins the tools repo as the
private data it was always for, still gitignored by the `*.private.json` rule.
`coriolis-rpg` goes back to being notes.

### Publishing

A step in `deploy.yml` fetches a tagged release of the tools repo and unpacks it
into `tools/` before `jekyll build`. `/tools/index.html` keeps its relative
links untouched. If the fetch fails the build fails, rather than deploying a
site with holes in it.

Note: a private source repo needs a token in the site repo's Actions secrets
for that fetch. A public tools repo needs none, and the code is public here
already.

### Order of work, and the risk

Do not delete from this repo until the vendoring step has run green. The
sequence: create the tools repo and push it → add the vendoring step here and
confirm a build produces the same `_site/tools/` as today → only then delete.
Keep it all on a branch behind a draft PR so `master` never carries a half-done
state.


3. Design System/ — out of the public repo
------------------------------------------

61 files are tracked here, including `uploads/jonathan-pay-brand-guidelines.md`,
`uploads/Jon Pay - Personal Brand Voice Guidelines 1.md`, `uploads/jp-logos.zip`
and two variable font files. The directory is already in `.gitignore`, which
only shows the intent — gitignore does not untrack what is already tracked.

The same content exists as the private `jp-ds` repo (identical but for
`.DS_Store`), and `design-systems/brands/jonathan-pay/` is meant to be
canonical: that repo's README says "No copies live anywhere else: vault wikis
and project folders point here."

Decision: `git rm -r --cached`-style removal from this repo, leaving the working
copy on disk, since `.gitignore` already covers it. A short `DESIGN-SYSTEM.md`
pointer replaces it so the next person looking knows where it went. Which of
`jp-ds` and `design-systems` is canonical is a separate call — this plan only
stops the public copy.

### Also worth knowing

`archive/` is in the same state: listed in `.gitignore`, 41 files tracked. It is
the 2016 site, so nothing sensitive, and the old URLs may still matter. Left
alone deliberately.


4. Not moving
-------------

- `tools/journaling-bible/`, `tools/kintsugi-overlay/`, `tools/paste-up/` —
  ~270 KB of LTSL Substack helpers with no repo anywhere. Small, site-shaped,
  no cross-repo dependency. Leaving them costs nothing.
- `tools/carousel-maker/` — 1.5 MB, and there is an archived private
  `jonathanpay/carousel-maker` holding the older lineage. Either unarchive that
  and make it canonical, or leave this copy and let the archive stay an archive.
  Not decided; not urgent.
- `wordpress/jonathanpay-com/additional.css` — WordPress theme CSS in a Pages
  repo. Odd, 2 files, excluded from the Jekyll build already.

Repo weight is a separate problem from any of this: `.git` is 103 MB, `assets/`
67 MB and `img/` 31 MB. Moving `tools/` (2.8 MB) will not touch it, because the
history keeps everything that has ever passed through.
