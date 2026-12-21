#!/usr/bin/env bash
# Copy the built site from the source repo (a0955072107-bit/-) into this repo and fix URLs.
# Usage: bash sync.sh <path to built _site>
set -euo pipefail
SRC="$1"
OLD='https://a0955072107-bit.github.io/-/'
NEW='https://polyglotpages.github.io/'
# Top-level site dirs: demo/templates/img are the showcase, zh-TW/zh-CN the
# translated home pages, dental/tcm/restaurant-website the SEO landing pages.
for d in demo templates img zh-TW zh-CN dental-website tcm-website restaurant-website emergency-repair-website immigration-lawyer-website insurance-broker-website real-estate-agent-website medical-beauty-website tutoring-website; do
  rm -rf "$d"
  cp -R "$SRC/$d" "$d"
done
cp "$SRC/index.html" index.html
cp "$SRC/sitemap.xml" sitemap.xml
printf 'User-agent: *\nDisallow: /demo/\nSitemap: https://polyglotpages.github.io/sitemap.xml\n' > robots.txt
touch .nojekyll
# Point absolute URLs at this host. Covers and pins stay on the old host (Gumroad and Pinterest already link there).
{ grep -rlF "$OLD" index.html sitemap.xml zh-TW zh-CN templates demo dental-website tcm-website restaurant-website emergency-repair-website immigration-lawyer-website insurance-broker-website real-estate-agent-website medical-beauty-website tutoring-website 2>/dev/null || true; } | while read -r f; do
  sed -i -e "s#${OLD}covers/#__KEEP_COVERS__#g" -e "s#${OLD}pins/#__KEEP_PINS__#g" -e "s#${OLD}admin/#__KEEP_ADMIN__#g" \
         -e "s#${OLD}#${NEW}#g" \
         -e "s#__KEEP_COVERS__#${OLD}covers/#g" -e "s#__KEEP_PINS__#${OLD}pins/#g" -e "s#__KEEP_ADMIN__#${OLD}admin/#g" "$f"
done

# Cookie-free visit counts (Cloudflare Web Analytics) on the home pages and the preview sites only.
BEACON="<script type='module' src='https://static.cloudflareinsights.com/beacon.min.js' data-cf-beacon='{"token": "287f6eb0a907468f8f412adfd0ed2406"}'></script>"
find index.html zh-TW zh-CN demo dental-website tcm-website restaurant-website emergency-repair-website immigration-lawyer-website insurance-broker-website real-estate-agent-website medical-beauty-website tutoring-website -name '*.html' | while read -r f; do
  grep -q 'cloudflareinsights.com/beacon' "$f" || sed -i "s#</body>#${BEACON}</body>#" "$f"
done
