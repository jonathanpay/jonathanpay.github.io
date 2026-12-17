// Turns every .card on the built /cards/ page into a 1080 x 1080 PNG at
// _site/assets/cards/<id>.png, for the n8n "Pixelfed cards" workflow.
//
// Run after `jekyll build` (see .github/workflows/deploy.yml):
//   node scripts/screenshot-cards.mjs _site
//
// It serves the built site itself, so relative images load as they will live.

import { createServer } from "node:http";
import { readFile, mkdir } from "node:fs/promises";
import { extname, join, normalize } from "node:path";
import { chromium } from "playwright";

const root = process.argv[2] || "_site";
const types = { ".html": "text/html", ".css": "text/css", ".js": "text/javascript", ".png": "image/png", ".jpg": "image/jpeg", ".jpeg": "image/jpeg", ".webp": "image/webp", ".gif": "image/gif", ".svg": "image/svg+xml", ".json": "application/json" };

const server = createServer(async (req, res) => {
  let path = normalize(decodeURIComponent(new URL(req.url, "http://x").pathname));
  if (path.endsWith("/")) path += "index.html";
  try {
    const body = await readFile(join(root, path));
    res.writeHead(200, { "content-type": types[extname(path)] || "application/octet-stream" });
    res.end(body);
  } catch {
    res.writeHead(404); res.end();
  }
});
await new Promise((ok) => server.listen(0, ok));
const base = `http://127.0.0.1:${server.address().port}`;

const out = join(root, "assets", "cards");
await mkdir(out, { recursive: true });

const browser = await chromium.launch();
const page = await browser.newPage({ viewport: { width: 1140, height: 1200 }, deviceScaleFactor: 1 });
await page.goto(`${base}/cards/`, { waitUntil: "networkidle", timeout: 120000 });
await page.evaluate(() => document.fonts.ready);

const cards = await page.locator("section.card").all();
let done = 0;
for (const card of cards) {
  const id = (await card.getAttribute("id")).replace(/^card-/, "");
  await card.scrollIntoViewIfNeeded();
  // Wait for this card's background image, if it has one, before the shot.
  await card.evaluate(async (el) => {
    const m = getComputedStyle(el.querySelector(".pic")).backgroundImage.match(/url\("(.+)"\)/);
    if (!m) return;
    await new Promise((ok) => { const i = new Image(); i.onload = i.onerror = ok; i.src = m[1]; });
  });
  await card.screenshot({ path: join(out, `${id}.png`) });
  done++;
}
console.log(`Cards: ${done} written to ${out}`);
await browser.close();
server.close();
