// Verdict label from the Aristotle API status. Nothing is upgraded: only PROVED and REFUTED
// map to a verdict; anything else is UNRESOLVED / IN PROGRESS / raw.
export function badge(p) {
  const s = p.status_name;
  if (s === 'PROVED') return 'PROVED';
  if (s === 'REFUTED') return 'REFUTED';
  if (s === 'IN_PROGRESS') return 'IN PROGRESS';
  if (s === 'FAILED' || s === 'UNRESOLVED') return 'UNRESOLVED';
  return String(s);
}
