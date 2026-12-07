# Proofs explorer

A static page that shows the Aristotle (Harmonic) results in [`../../proofs`](../../proofs): verdicts, assumptions, Aristotle's own summaries (rendered markdown), a Lean/source/spec file viewer, counterexample tables and re-check steps.

It reads a generated `proofs.json`. Nothing is typed into the UI by hand: the verdict badge for each property is derived from `properties.json` (the Aristotle API output) by `../../proofs/scripts/badge.mjs`. Only PROVED and REFUTED map to a verdict. `FAILED` / `UNRESOLVED` show as UNRESOLVED (not a verdict), and nothing is upgraded.

```sh
npm install
npm run gen      # builds proofs/proofs.json and copies files to public/data/
npm test         # verdict-integrity, checksum and brand checks
npm run dev      # local dev server
npm run build    # production build into dist/ (relative URLs, works under any path)
npm run preview  # serve dist/ at http://localhost:4173
```

`public/proofs.json` and `public/data/` are generated and git-ignored.

See [DEPLOY.md](DEPLOY.md) for how this would be served at `/proofs`. Nothing here deploys anything.
