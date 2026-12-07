// Cloudflare Worker for protocol.darkx402.com and darkx402.com/dark-protocol*.
// Static files live in ./public and are served through the ASSETS binding.
// The same pages answer on both hosts: a leading "/dark-protocol" is stripped.

const PREFIX = "/dark-protocol";
const PROOFS = "/proofs";

const ROUTES = {
  "/": "/index.html",
  "/article": "/article/index.html",
  "/solana-foundation": "/solana-foundation/index.html",
  "/verification": "/solana-foundation/index.html",
  "/quantum": "/quantum/index.html",
  "/research/quantum": "/quantum/index.html",
};

export function resolvePath(pathname) {
  let p = pathname;
  if (p === PREFIX || p.startsWith(PREFIX + "/")) p = p.slice(PREFIX.length) || "/";
  if (p.length > 1 && p.endsWith("/")) p = p.slice(0, -1);
  if (Object.prototype.hasOwnProperty.call(ROUTES, p)) return { asset: ROUTES[p], status: 200 };
  // Proofs explorer (built from ../web/proofs into ./public/proofs). Its asset and data
  // URLs are relative, so the page must be served with a trailing slash; the caller
  // redirects "/proofs" to "/proofs/".
  if (p === PROOFS) return { asset: PROOFS + "/index.html", status: 200, redirectSlash: true };
  if (p.startsWith(PROOFS + "/")) {
    if (p === PROOFS + "/") return { asset: PROOFS + "/index.html", status: 200 };
    if (/\.(js|css|json|md|lean|rs|sv|f|toml|vcd|log|txt|html|map|png|svg|webp|lock|sha256)$/.test(p) || /\/lean-toolchain$/.test(p)) return { asset: p, status: 200 };
    return { asset: "/index.html", status: 404 };
  }
  if (/\.(webp|png|jpg|svg|ico|txt|xml)$/.test(p)) return { asset: p, status: 200 };
  return { asset: "/index.html", status: 404 };
}

export default {
  async fetch(request, env) {
    if (request.method !== "GET" && request.method !== "HEAD") {
      return new Response("Method Not Allowed", { status: 405, headers: { allow: "GET, HEAD" } });
    }
    const url = new URL(request.url);
    const resolved = resolvePath(url.pathname);
    const { asset, status } = resolved;
    if (resolved.redirectSlash && !url.pathname.endsWith("/")) {
      return Response.redirect(new URL(url.pathname + "/" + url.search, url.origin).toString(), 308);
    }
    const res = await env.ASSETS.fetch(new Request(new URL(asset, url.origin), request));
    if (!res.ok) return new Response("Not Found", { status: 404 });
    const headers = new Headers(res.headers);
    headers.set("cache-control", "public, max-age=300");
    headers.set("x-content-type-options", "nosniff");
    headers.set("referrer-policy", "strict-origin-when-cross-origin");
    return new Response(res.body, { status, headers });
  },
};
