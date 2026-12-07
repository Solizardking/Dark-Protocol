# Deploy note (not done, needs the account owner's go-ahead)

Target: `protocol.darkx402.com/proofs` (and `darkx402.com/dark-protocol/proofs`), served by the Cloudflare Worker `dark-protocol-page` defined in `site/` (see `site/README.md`). That Worker is deployed by hand (`cd site && npx wrangler deploy`). No CI job publishes it, and merging this PR does not deploy anything.

## Steps

1. `cd web/proofs && npm ci && npm run build`  (output: `dist/`, relative URLs)
2. Copy `dist/` to `site/public/proofs/` (so `site/public/proofs/index.html`, `assets/`, `proofs.json`, `data/`).
3. Teach `site/worker.js` about the route. Today `resolvePath` only knows the fixed `ROUTES` table and a few image/text extensions; everything else answers 404 with the home page. It needs, for example:
   ```js
   // in ROUTES
   "/proofs": "/proofs/index.html",
   // before the final fallback
   if (p.startsWith("/proofs/") && /\.(js|css|json|md|lean|rs|sv|f|toml|vcd|log|sha256|html)$/.test(p)) return { asset: p, status: 200 };
   ```
   Add a case to `site/test/site.test.mjs`, then run `cd site && npm run check`.
4. Preview locally with `node scripts/serve.mjs 8787` and open `/proofs`.
5. Deploy with the owner's go-ahead: `cd site && npx wrangler deploy`. Afterwards check `https://protocol.darkx402.com/proofs` returns 200 and that `/` still shows the current copy.

## Before step 5: sync the repo copy of the home page with what is live

`site/public/index.html` on `main` is older than the page currently served at `protocol.darkx402.com` (the live page already carries the deposit-binding pill and the "first proof landed" timeline entry; the repo copy still says "Formal verification: in progress" and lacks them). The Worker uploads `site/public/` as-is, so deploying from `main` without syncing would revert the live page. Bring the live copy into the repo first (Cloudflare-injected tags removed, as the site README describes).

## Size

About 0.4 MB of JS/CSS plus about 1.1 MB of data files.
