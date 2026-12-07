import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync, existsSync, statSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { badge } from '../../../proofs/scripts/badge.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const proofs = resolve(here, '../../../proofs');
const gen = JSON.parse(readFileSync(join(proofs, 'proofs.json'), 'utf8'));

test('badges are derived from the Aristotle API status and never upgraded', () => {
  for (const p of gen.projects) {
    const api = JSON.parse(readFileSync(join(proofs, p.slug, 'properties.json'), 'utf8')).declarations;
    assert.equal(api.length, p.properties.length);
    for (const d of api) {
      const mine = p.properties.find((x) => x.id === d.declaration_id);
      assert.ok(mine, `${d.name} present`);
      assert.equal(mine.badge, badge(d));
      if (d.status_name !== 'PROVED') assert.notEqual(mine.badge, 'PROVED', `${d.name} must not read PROVED`);
      if (d.status_name !== 'REFUTED') assert.notEqual(mine.badge, 'REFUTED');
    }
  }
});

test('known results carry exactly the recorded verdicts', () => {
  const find = (slug, name) => gen.projects.find((p) => p.slug === slug).properties.find((x) => x.name === name);
  assert.equal(find('p4-deposit-binding', 'dark_protocol.deposit.binding').badge, 'PROVED');
  assert.equal(find('amount-to-field', 'Spec.AmountToField.amount_to_field_encoding').badge, 'PROVED');
  assert.equal(find('amount-to-field', 'amount_to_field.totality').badge, 'UNRESOLVED');
  assert.equal(find('risk-gate-clean', 'RiskGate.R6_grant_exact_spent_output').badge, 'REFUTED');
  assert.equal(find('risk-gate-demo-bug', 'risk_gate.R2_window_cap').badge, 'REFUTED');
  const clean = gen.projects.find((p) => p.slug === 'risk-gate-clean').properties;
  assert.equal(clean.filter((x) => x.badge === 'PROVED').length, 11);
});

test('each project ships a non-empty verbatim summary, assumptions and a re-check note', () => {
  for (const p of gen.projects) {
    assert.ok(readFileSync(join(proofs, p.slug, 'SUMMARY.verbatim.md'), 'utf8').trim().length > 200);
    assert.ok(p.assumptions.length > 0);
    assert.ok(existsSync(join(proofs, p.slug, 'RECHECK.md')));
    assert.ok(p.project.url.startsWith('https://aristotle.harmonic.fun/projects/'));
  }
});

test('BUNDLE.sha256 matches the files on disk', () => {
  for (const p of gen.projects) {
    const lines = readFileSync(join(proofs, p.slug, 'BUNDLE.sha256'), 'utf8').trim().split('\n');
    for (const l of lines) {
      const [h, f] = l.split(/  (.+)/);
      assert.equal(createHash('sha256').update(readFileSync(join(proofs, p.slug, f))).digest('hex'), h, f);
    }
  }
});

test('brand rules hold in authored text', () => {
  const files = [];
  const walk = (d) => readdirSync(d).forEach((n) => {
    if (n === 'node_modules' || n === 'dist' || n === 'data') return;
    const f = join(d, n);
    statSync(f).isDirectory() ? walk(f) : files.push(f);
  });
  walk(resolve(here, '../src'));
  files.push(join(proofs, 'README.md'));
  for (const p of gen.projects) for (const n of ['README.md', 'assumptions.md', 'RECHECK.md', 'meta.json']) files.push(join(proofs, p.slug, n));
  for (const f of files) {
    const t = readFileSync(f, 'utf8');
    assert.ok(!/pump\.fun/i.test(t), `pump.fun in ${f}`);
    assert.ok(!/first ever/i.test(t), `"first ever" in ${f}`);
    assert.ok(!/guaranteed? (returns?|profit)|risk-free|will (go|moon)/i.test(t), `return promise in ${f}`);
    for (const m of t.matchAll(/\$[A-Za-z]{3,}/g)) assert.equal(m[0], '$CLAWD', `ticker ${m[0]} in ${f}`);
  }
});
