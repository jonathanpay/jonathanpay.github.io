#!/usr/bin/env bash
# Generate /go/<slug>/ redirect stubs from _data/profiles.yml.
#
# Needs jekyll-redirect-from, which is already in your plugins list.
# Run from the repo root, commit the result:
#     ./scripts/gen-redirects.sh && git add go && git commit -m "Regenerate /go redirects"
#
# Safe to re-run: it clears go/ first, so a slug you delete from the YAML
# stops resolving instead of lingering as an orphan.
set -euo pipefail

cd "$(dirname "$0")/.."
[ -f _data/profiles.yml ] || { echo "run me from the repo root" >&2; exit 1; }

rm -rf go
mkdir -p go

ruby -ryaml -e '
  YAML.load_file("_data/profiles.yml").each do |p|
    slug, url, name = p["slug"], p["url"], p["name"]
    abort "entry missing slug or url: #{p.inspect}" if slug.to_s.empty? || url.to_s.empty?
    File.write("go/#{slug}.html", <<~PAGE)
      ---
      redirect_to: #{url}
      sitemap: false
      title: #{name}
      ---
    PAGE
  end
  puts "generated #{Dir["go/*.html"].size} redirects"
'
