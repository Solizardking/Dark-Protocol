import React, { useEffect, useMemo, useState } from 'react';
import Markdown from 'react-markdown';
import remarkGfm from 'remark-gfm';

const DATA = './data';
const BADGE_CLASS = {
  PROVED: 'b-proved',
  REFUTED: 'b-refuted',
  UNRESOLVED: 'b-unresolved',
  'IN PROGRESS': 'b-unresolved',
};

export function Badge({ value, raw }) {
  return (
    <span className={`badge ${BADGE_CLASS[value] || 'b-other'}`} title={raw ? `API status: ${raw}` : undefined} data-badge={value}>
      {value}
    </span>
  );
}

function useText(url) {
  const [text, setText] = useState(null);
  const [err, setErr] = useState(null);
  useEffect(() => {
    let live = true;
    setText(null); setErr(null);
    if (!url) return undefined;
    fetch(url)
      .then((r) => (r.ok ? r.text() : Promise.reject(new Error(`${r.status} ${url}`))))
      .then((t) => live && setText(t))
      .catch((e) => live && setErr(String(e)));
    return () => { live = false; };
  }, [url]);
  return { text, err };
}

function Md({ children }) {
  return (
    <div className="md">
      <Markdown remarkPlugins={[remarkGfm]}>{children}</Markdown>
    </div>
  );
}

function MdFile({ slug, path }) {
  const { text, err } = useText(`${DATA}/${slug}/${path}`);
  if (err) return <p className="muted">Could not load {path}.</p>;
  if (text == null) return <p className="muted">Loading…</p>;
  return <Md>{text}</Md>;
}

function CodeViewer({ slug, files }) {
  const [sel, setSel] = useState(files[0]?.path);
  useEffect(() => setSel(files[0]?.path), [slug]);
  const { text, err } = useText(sel ? `${DATA}/${slug}/${sel}` : null);
  const info = files.find((f) => f.path === sel);
  const lines = useMemo(() => (text == null ? [] : text.split('\n')), [text]);
  if (!files.length) return <p className="muted">No files in this group.</p>;
  return (
    <div className="viewer">
      <ul className="filelist">
        {files.map((f) => (
          <li key={f.path}>
            <button className={f.path === sel ? 'on' : ''} onClick={() => setSel(f.path)}>
              {f.path}
              <small>{f.bytes.toLocaleString()} B</small>
            </button>
          </li>
        ))}
      </ul>
      <div className="code">
        <div className="codehead mono">
          <span>{sel}</span>
          {info && <span title={info.sha256}>sha256 {info.sha256.slice(0, 12)}…</span>}
          <a href={`${DATA}/${slug}/${sel}`} target="_blank" rel="noreferrer">raw</a>
        </div>
        {err && <p className="muted">Could not load file.</p>}
        {text == null && !err && <p className="muted">Loading…</p>}
        {text != null && (
          <pre className="mono"><code>
            {lines.map((l, i) => (
              <div key={i} className="ln"><span className="no">{i + 1}</span><span className="tx">{l || ' '}</span></div>
            ))}
          </code></pre>
        )}
      </div>
    </div>
  );
}

function Questions({ slug, path }) {
  const { text } = useText(path ? `${DATA}/${slug}/${path}` : null);
  if (!path || text == null) return null;
  let qs = [];
  try { qs = JSON.parse(text).questions || []; } catch { return null; }
  if (!qs.length) return <p className="muted">Aristotle asked no questions.</p>;
  return (
    <div>
      {qs.map((q) => (
        <div className="card q" key={q.question_id}>
          <div className="mono faint">question {q.question_id} · {q.created_at}</div>
          <p><strong>Aristotle asked:</strong> {q.content}</p>
          <p className={q.response ? 'ans' : 'noans'}>
            {q.response ? <><strong>Answer given:</strong> {q.response}</> : <strong>Unanswered.</strong>}
          </p>
        </div>
      ))}
    </div>
  );
}

function PropertyRow({ p, note }) {
  const [open, setOpen] = useState(false);
  return (
    <>
      <tr>
        <td className="mono">{p.name}</td>
        <td><Badge value={p.badge} raw={p.api_status + (p.api_failure_reason ? ` / ${p.api_failure_reason}` : '')} /></td>
        <td className="muted">
          {p.api_status}{p.api_failure_reason ? ` · ${p.api_failure_reason}` : ''}
        </td>
        <td>{(p.description || p.evidence_message || note) && <button className="link" onClick={() => setOpen(!open)}>{open ? 'hide' : 'details'}</button>}</td>
      </tr>
      {open && (
        <tr className="detail"><td colSpan={4}>
          {note && <p><strong>Note:</strong> {note}</p>}
          {p.evidence_message && <p><strong>Evidence (as returned):</strong> {p.evidence_message}</p>}
          {p.description && <><strong>Property text (as returned):</strong><Md>{p.description}</Md></>}
        </td></tr>
      )}
    </>
  );
}

const TABS = ['Verdicts', 'Summary', 'Assumptions', 'Lean', 'Source & spec', 'Counterexample', 'Questions', 'Re-check'];

function Project({ p }) {
  const [tab, setTab] = useState('Verdicts');
  useEffect(() => setTab('Verdicts'), [p.slug]);
  const byPrefix = (pre) => p.files.filter((f) => pre.some((x) => f.path.startsWith(x)));
  const lean = byPrefix(['lean/']).filter((f) => /\.(lean|md|toml|json)$|toolchain$/.test(f.path));
  const leanFirst = [...p.lean_files.map((x) => lean.find((f) => f.path === x)).filter(Boolean), ...lean.filter((f) => !p.lean_files.includes(f.path))];
  const src = byPrefix(['source/', 'spec/']);
  const sim = p.files.filter((f) => f.path.startsWith('sim/'));
  const simMd = sim.filter((f) => f.path.endsWith('.md'));
  const hasCex = sim.length > 0;
  const tabs = TABS.filter((t) => t !== 'Counterexample' || hasCex);
  const hasPriorSummaries = p.other_summaries.length > 0;

  return (
    <article>
      <div className="phead">
        <h2>{p.title}</h2>
        <p className="muted">{p.program}</p>
        <p className="mono small">
          project <a href={p.project.url} target="_blank" rel="noreferrer">{p.project.project_id}</a> · verdict task {p.project.verdict_task_id} ({p.project.verdict_task_status}) · source {p.source.repo.replace('https://github.com/', '')} @ {String(p.source.commit).slice(0, 8)}
        </p>
      </div>
      <nav className="tabs" role="tablist">
        {tabs.map((t) => (
          <button key={t} role="tab" aria-selected={t === tab} className={t === tab ? 'on' : ''} onClick={() => setTab(t)}>{t}</button>
        ))}
      </nav>

      {tab === 'Verdicts' && (
        <section>
          <p className="muted">Verdicts exactly as returned by the Aristotle API. A verdict is only ever PROVED or REFUTED when the API says so; anything else is shown as unresolved and is not a verdict.</p>
          <table className="props">
            <thead><tr><th>Property</th><th>Verdict</th><th>API status</th><th></th></tr></thead>
            <tbody>{p.properties.map((x) => <PropertyRow key={x.id} p={x} note={p.verdict_notes[x.name]} />)}</tbody>
          </table>
        </section>
      )}

      {tab === 'Summary' && (
        <section>
          <p className="muted">Aristotle's summary for the verdict-bearing task, unmodified.</p>
          <div className="card"><MdFile slug={p.slug} path={p.summary_path} /></div>
          {hasPriorSummaries && <h3>Other tasks in this project</h3>}
          {p.other_summaries.map((s) => (
            <details key={s.task_id} className="card">
              <summary className="mono">task {s.task_id}</summary>
              <MdFile slug={p.slug} path={s.path} />
            </details>
          ))}
        </section>
      )}

      {tab === 'Assumptions' && (
        <section>
          <p className="muted">If any of these fails, the result says nothing about that case.</p>
          <h3>Assumed</h3>
          <ul className="alist">{p.assumptions.map((a, i) => <li key={i}><span className="by">{a.by}</span>{a.text}</li>)}</ul>
          <h3>Not verified</h3>
          <ul className="alist">{p.not_verified.map((a, i) => <li key={i}>{a}</li>)}</ul>
        </section>
      )}

      {tab === 'Lean' && (
        <section>
          <div className="card note"><strong>What these files are.</strong> {p.lean_note}</div>
          <CodeViewer slug={p.slug} files={leanFirst} />
        </section>
      )}

      {tab === 'Source & spec' && (
        <section>
          <p className="muted">{p.source.note}</p>
          <CodeViewer slug={p.slug} files={src} />
        </section>
      )}

      {tab === 'Counterexample' && (
        <section>
          {simMd.map((f) => (
            <div className="card" key={f.path}>
              <div className="mono faint">{f.path}</div>
              <MdFile slug={p.slug} path={f.path} />
            </div>
          ))}
          <h3>Replay files</h3>
          <CodeViewer slug={p.slug} files={sim.filter((f) => !f.path.endsWith('.md'))} />
        </section>
      )}

      {tab === 'Questions' && (
        <section>
          <p className="muted">Questions Aristotle asked and the answers on record.</p>
          <Questions slug={p.slug} path={p.questions_path} />
        </section>
      )}

      {tab === 'Re-check' && (
        <section>
          <div className="card"><MdFile slug={p.slug} path="RECHECK.md" /></div>
        </section>
      )}
    </article>
  );
}

function Overview({ projects, go }) {
  return (
    <section>
      <div className="card note">
        <strong>How to read this page.</strong> Every verdict is copied from Aristotle (Harmonic) exactly as returned.
        PROVED means proved <em>under the listed assumptions</em>. REFUTED means Aristotle found a counterexample.
        UNRESOLVED is not a verdict. The files published here are the specifications and evidence; the implementation proofs are held by Aristotle, so a local
        Lean build checks that the statements compile and does not re-run the proofs.
      </div>
      {projects.map((p) => (
        <div className="card proj" key={p.slug}>
          <div className="row">
            <h3><a href={`#/${p.slug}`} onClick={() => go(p.slug)}>{p.title}</a></h3>
            <span className="small faint mono">{p.properties.length} {p.properties.length === 1 ? 'property' : 'properties'}</span>
          </div>
          <p className="muted">{p.program}</p>
          <div className="chips">
            {['PROVED', 'REFUTED', 'UNRESOLVED', 'IN PROGRESS'].map((b) => {
              const n = p.properties.filter((x) => x.badge === b).length;
              return n ? <span key={b} className="chip"><Badge value={b} /> × {n}</span> : null;
            })}
          </div>
        </div>
      ))}
    </section>
  );
}

export default function App() {
  const [data, setData] = useState(null);
  const [err, setErr] = useState(null);
  const [slug, setSlug] = useState(() => (location.hash.replace(/^#\/?/, '') || null));
  useEffect(() => {
    fetch('./proofs.json').then((r) => r.json()).then(setData).catch((e) => setErr(String(e)));
    const on = () => setSlug(location.hash.replace(/^#\/?/, '') || null);
    window.addEventListener('hashchange', on);
    return () => window.removeEventListener('hashchange', on);
  }, []);
  const go = (s) => { location.hash = s ? `/${s}` : ''; setSlug(s); };
  const project = data?.projects.find((p) => p.slug === slug);
  return (
    <>
      <header>
        <div className="wrap nav">
          <a className="brand" href="#/" onClick={() => go(null)}><span className="dot" />DARK PROTOCOL <small>· VERIFICATION RESULTS</small></a>
          <span className="mono small faint">results from Aristotle (Harmonic)</span>
        </div>
      </header>
      <main className="wrap">
        <div className="hero">
          <div className="kicker">Proofs explorer</div>
          <h1>What was <span className="grad">proved</span>, what was refuted, what is still open.</h1>
          <p className="lede">Verdicts, assumptions, Aristotle's own summaries, specification files and counterexamples, for each project.</p>
        </div>
        {err && <div className="card">Could not load proofs.json: {err}</div>}
        {!data && !err && <p className="muted">Loading…</p>}
        {data && (
          <div className="layout">
            <aside>
              <ul>
                <li><button className={!slug ? 'on' : ''} onClick={() => go(null)}>Overview</button></li>
                {data.projects.map((p) => (
                  <li key={p.slug}><button className={slug === p.slug ? 'on' : ''} onClick={() => go(p.slug)}>{p.title}</button></li>
                ))}
              </ul>
            </aside>
            <div className="content">
              {project ? <Project p={project} /> : <Overview projects={data.projects} go={go} />}
            </div>
          </div>
        )}
        <footer>
          Status labels are generated from the Aristotle API output. A verified result is evidence published so you can weigh it yourself, not a guarantee. Nothing here is financial advice.
        </footer>
      </main>
    </>
  );
}
