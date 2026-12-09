// compare-ui-demo — a design's HTML and the page built from it, measured side by side at one viewport.
//
//   npm run compare -- <config.ts> [--out <run>] [--only a,b] [--against <run>] [--demo <url|path>] [--app <url>]
//
// A run is a folder of what one measurement wrote. A bare name is a folder beside the config,
// <config's folder>/runs/<name> (`--out base`, then `--out s1 --against base`); a path is taken as it is.
// Without --out the run is `last`.
//
// The config (see example.config.ts) names the two pages and, per view, how each side reaches it and
// which elements correspond: PAIRS of [name, design selector, built selector]. For every pair the
// script reads getComputedStyle and getBoundingClientRect on both sides and prints the differences:
//
//   ✅ 頁面標題
//   ⚠️ 表格表頭
//      paddingTop: demo=12px | app=8px
//   ❌ 主要按鈕: 找不到元素（app）
//
// Beyond the pairs it also pairs every visible element that holds text by that text, so a cause
// nobody thought to list (a global rule, an inherited size) still shows; lists the text only one
// side has; and writes a full-page screenshot of each side and the two side by side.
import { chromium, type Browser, type Page } from 'playwright';
import { createServer, type Server } from 'node:http';
import { existsSync, mkdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { basename, dirname, extname, join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

export type Pair = [name: string, demoSelector: string, appSelector: string];
export interface View {
  name: string;
  /** Reach the view on the design: `url` is the design's address. */
  demo(page: Page, url: string): Promise<void>;
  /** Reach the same view on the built page: `url` is the app's base address. */
  app(page: Page, url: string): Promise<void>;
  pairs?: Pair[];
}
export interface Config {
  /** The design: an http(s) URL, or a path to its .html — then served over http from its folder, never file:// */
  demo: string;
  /** The built page's base URL (a dev server). */
  app: string;
  viewport?: { width: number; height: number };
  /** Properties compared on PAIRS; defaults to PROPS below. */
  props?: string[];
  /** Makes two texts the same text when pairing (defaults to whitespace and full-width punctuation). */
  normalize?(text: string): string;
  views: View[];
}

export const PROPS = [
  'fontFamily', 'fontSize', 'fontWeight', 'lineHeight', 'color',
  'paddingTop', 'paddingRight', 'paddingBottom', 'paddingLeft', 'marginTop', 'marginBottom',
  'rowGap', 'columnGap', 'borderTopWidth', 'borderTopStyle', 'borderTopColor', 'borderRadius',
  'backgroundColor', 'boxShadow', 'position', 'width', 'height',
];
const INHERITED = ['fontFamily', 'fontSize', 'fontWeight', 'lineHeight', 'color'];

type Styles = Record<string, string> & { display: string; ownText: string };
interface TextEl { el: string; text: string; fontSize: string; fontWeight: string; lineHeight: string; color: string; fontFamily: string; x: number; y: number; w: number; h: number }

// ── arguments ───────────────────────────────────────────────────────────────
const argv = process.argv.slice(2);
const opt = (k: string) => { const i = argv.indexOf('--' + k); return i < 0 ? undefined : argv.splice(i, 2)[1]; };
const only = opt('only')?.split(',');
const outArg = opt('out') || 'last', againstArg = opt('against');
const demoArg = opt('demo'), appArg = opt('app');
if (!argv[0]) { console.error('usage: npm run compare -- <config.ts> [--out run] [--only a,b] [--against run] [--demo url|path] [--app url]'); process.exit(2); }
const runDir = (v: string) => /[\\/]/.test(v) ? resolve(v) : join(dirname(resolve(argv[0])), 'runs', v);   // a bare name: a run beside the config
const outDir = runDir(outArg), against = againstArg && runDir(againstArg);
const cfg: Config = (await import(pathToFileURL(resolve(argv[0])).href)).default;
const props = cfg.props || PROPS;
const viewport = cfg.viewport || { width: 1440, height: 900 };
mkdirSync(outDir, { recursive: true });

// ── the design over http ────────────────────────────────────────────────────
const TYPES: Record<string, string> = { '.html': 'text/html; charset=utf-8', '.css': 'text/css', '.js': 'text/javascript', '.png': 'image/png', '.jpg': 'image/jpeg', '.svg': 'image/svg+xml', '.woff2': 'font/woff2' };
let server: Server | undefined;
async function demoUrl(src: string): Promise<string> {
  if (/^https?:/.test(src)) return src;
  const file = resolve(dirname(resolve(argv[0])), src);
  if (!existsSync(file)) throw new Error(`design not found: ${file}`);
  const root = statSync(file).isDirectory() ? file : dirname(file);
  server = createServer((req, res) => {
    const p = join(root, decodeURIComponent(new URL(req.url!, 'http://x').pathname));
    if (!p.startsWith(root) || !existsSync(p) || statSync(p).isDirectory()) { res.writeHead(404).end(); return; }
    res.writeHead(200, { 'content-type': TYPES[extname(p)] || 'application/octet-stream' }).end(readFileSync(p));
  });
  await new Promise<void>(r => server!.listen(0, '127.0.0.1', r));
  const { port } = server.address() as { port: number };
  return `http://127.0.0.1:${port}/${statSync(file).isDirectory() ? 'index.html' : encodeURIComponent(basename(file))}`;
}
const urls = { demo: await demoUrl(demoArg || cfg.demo), app: appArg || cfg.app };

// ── in the page ─────────────────────────────────────────────────────────────
const measure = (el: Element, props: string[]): Styles => {
  const cs = getComputedStyle(el), r = el.getBoundingClientRect();
  // Type is read where the text is: a component often wraps its label (a button's inner span).
  const holds = (e: Element) => [...e.childNodes].some(n => n.nodeType === 3 && n.textContent!.trim());
  const holder = holds(el) ? el : [...el.querySelectorAll('*')].find(holds);
  const ts = holder ? getComputedStyle(holder) : cs;
  const o: Record<string, string> = {};
  for (const k of props) o[k] = ((/^(font|lineHeight$|color$)/.test(k) ? ts : cs) as unknown as Record<string, string>)[k];
  o.width = Math.round(r.width) + 'px'; o.height = Math.round(r.height) + 'px';
  o.borderRadius = cs.borderTopLeftRadius; o.display = cs.display;
  o.fontFamily = ts.fontFamily.replace(/["']/g, '').replace(/\s*,\s*/g, ', ');
  o.ownText = holder ? 'y' : '';
  return o as Styles;
};
const dumpText = (): TextEl[] => {
  const out: TextEl[] = [];
  for (const el of document.querySelectorAll<HTMLElement>('body *')) {
    if (el.closest('[class*=devtools], script, style, noscript')) continue;
    const own = [...el.childNodes].filter(n => n.nodeType === 3 && n.textContent!.trim()).map(n => n.textContent!.trim()).join(' ');
    const control = ['INPUT', 'SELECT', 'TEXTAREA'].includes(el.tagName);
    if (!own && !control) continue;
    const r = el.getBoundingClientRect(); if (!r.width || !r.height) continue;
    const cs = getComputedStyle(el); if (cs.visibility === 'hidden' || cs.display === 'none' || +cs.opacity === 0) continue;
    const cls = typeof el.className === 'string' && el.className.trim() ? '.' + el.className.trim().split(/\s+/).slice(0, 3).join('.') : '';
    const input = el as unknown as HTMLInputElement;
    out.push({ el: el.tagName.toLowerCase() + cls, text: (own || input.value || input.placeholder || '').slice(0, 40),
      fontSize: cs.fontSize, fontWeight: cs.fontWeight, lineHeight: cs.lineHeight, color: cs.color,
      fontFamily: cs.fontFamily.replace(/["']/g, '').replace(/\s*,\s*/g, ', '),
      x: Math.round(r.x), y: Math.round(r.y + scrollY), w: Math.round(r.width), h: Math.round(r.height) });
  }
  return out;
};

// ── compare ─────────────────────────────────────────────────────────────────
const px = (v: string) => parseFloat(v);
const norm = cfg.normalize || ((s: string) => s.replace(/\s+/g, '').replace(/[／/]/g, '/').replace(/\(/g, '（').replace(/\)/g, '）'));
/** A pair's differing properties, without the ones that only look different. */
function diffPair(d: Styles, a: Styles): string[] {
  const flex = (o: Styles) => /flex|grid/.test(o.display), bordered = (o: Styles) => px(o.borderTopWidth) > 0;
  const val = (v: string) => (v === 'normal' ? '0px' : v);
  return props.filter(k => {
    if (INHERITED.includes(k) && !(d.ownText && a.ownText)) return false;          // type: only where both sides hold text
    if (/Gap$/.test(k) && !(flex(d) && flex(a))) return false;                      // a gap means nothing outside flex / grid
    if (/^borderTop(Color|Style)$/.test(k) && !(bordered(d) && bordered(a))) return false;
    if (k === 'position' && ![d[k], a[k]].includes('fixed')) return false;
    const x = val(d[k]), y = val(a[k]);
    return x !== y && !(/px$/.test(x) && /px$/.test(y) && Math.abs(px(x) - px(y)) < 1);
  }).map(k => `${k}: demo=${d[k]} | app=${a[k]}`);
}
/** Text pairs: the same count on both sides pairs in document order; otherwise the nearest unused one. */
function pairText(demo: TextEl[], app: TextEl[]) {
  const groups = new Map<string, number[]>(), nDemo = new Map<string, number>();
  app.forEach((a, i) => { if (a.text) groups.set(norm(a.text), [...(groups.get(norm(a.text)) || []), i]); });
  for (const d of demo) if (d.text) nDemo.set(norm(d.text), (nDemo.get(norm(d.text)) || 0) + 1);
  const used = new Set<number>(), pairs: [TextEl, TextEl][] = [], demoOnly: TextEl[] = [];
  for (const d of demo) {
    if (!d.text) continue;
    const k = norm(d.text), cand = (groups.get(k) || []).filter(i => !used.has(i));
    if (!cand.length) { demoOnly.push(d); continue; }
    const dist = (i: number) => Math.hypot(app[i].x - d.x, app[i].y - d.y);
    const i = nDemo.get(k) === groups.get(k)!.length ? cand[0] : cand.reduce((b, c) => (dist(c) < dist(b) ? c : b));
    used.add(i); pairs.push([d, app[i]]);
  }
  return { pairs, demoOnly, appOnly: app.filter((a, i) => a.text && !used.has(i)) };
}

// ── run ─────────────────────────────────────────────────────────────────────
const browser: Browser = await chromium.launch(process.env.PW_CHANNEL ? { channel: process.env.PW_CHANNEL } : {});
const errors = new Set<string>();
type Side = 'demo' | 'app';
interface Grab { pairs: (Styles | null)[]; text: TextEl[]; height: number }
async function grab(view: View, side: Side): Promise<Grab> {
  const context = await browser.newContext({ viewport });          // a fresh context: no storage left from the view before
  // tsx names inner functions through a helper, `__name`, that a function sent to the page does not carry with it
  await context.addInitScript('globalThis.__name = f => f');
  const page = await context.newPage();
  page.on('pageerror', e => errors.add(`${side} ${view.name}: ${String(e).slice(0, 240)}`));
  page.on('console', m => { if (m.type() === 'error') errors.add(`${side} ${view.name}: console.error ${m.text().slice(0, 240)}`); });
  await view[side](page, urls[side]);
  await page.waitForTimeout(300);
  const pairs: (Styles | null)[] = [];
  for (const p of view.pairs || []) {
    const loc = page.locator(p[side === 'demo' ? 1 : 2]).first();
    pairs.push((await loc.count()) ? await loc.evaluate(measure, props) : null);
  }
  const text = await page.evaluate(dumpText);
  const height = await page.evaluate(() => document.documentElement.scrollHeight);
  await page.screenshot({ path: join(outDir, `${view.name}.${side}.png`), fullPage: true });
  await context.close();
  return { pairs, text, height };
}

const COUNTS = ['pairs', 'pairsDiffer', 'pairsMissing', 'texts', 'fontSize', 'fontSizeGt1', 'fontWeight', 'lineHeightGt1', 'color', 'fontFamily', 'heightGt2', 'rhythmGt2', 'demoOnly', 'appOnly'] as const;
const HEAD = ['指定配對', '有差異', '找不到', '文字配對', '字級≠', '字級>1px', '字重≠', '行高>1px', '顏色≠', '字型≠', '高度>2px', '節奏>2px', 'demo 獨有', 'app 獨有'];
type Count = Record<(typeof COUNTS)[number], number> & { view: string };
const summary: Count[] = [], md: string[] = [];

for (const view of cfg.views) {
  if (only && !only.includes(view.name)) continue;
  const demo = await grab(view, 'demo'), app = await grab(view, 'app');
  writeFileSync(join(outDir, `${view.name}.json`), JSON.stringify({ demo, app }, null, 1));

  // side by side: the design on the left, the built page on the right
  const side = await browser.newPage({ viewport: { width: viewport.width * 2 + 8, height: viewport.height } });
  const b64 = (s: Side) => readFileSync(join(outDir, `${view.name}.${s}.png`)).toString('base64');
  await side.setContent(`<body style="margin:0;display:flex;gap:8px;align-items:flex-start;background:#444"><img src="data:image/png;base64,${b64('demo')}"><img src="data:image/png;base64,${b64('app')}"></body>`);
  await side.screenshot({ path: join(outDir, `${view.name}.pair.png`), fullPage: true });
  await side.close();

  const c = Object.fromEntries(COUNTS.map(k => [k, 0])) as Count; c.view = view.name;
  // 1. the pairs named in the config — the note's output
  const lines: string[] = [];
  (view.pairs || []).forEach(([name], i) => {
    const d = demo.pairs[i], a = app.pairs[i]; c.pairs++;
    if (!d || !a) { c.pairsMissing++; lines.push(`❌ ${name}: 找不到元素（${[!d && 'demo', !a && 'app'].filter(Boolean).join('、')}）`); return; }
    const diffs = diffPair(d, a);
    if (diffs.length) { c.pairsDiffer++; lines.push(`⚠️ ${name}`, ...diffs.map(s => '   ' + s)); } else lines.push(`✅ ${name}`);
  });
  console.log(`\n── ${view.name} ──\n` + lines.join('\n'));

  // 2. every element that holds text, paired by the text
  const { pairs, demoOnly, appOnly } = pairText(demo.text, app.text);
  c.texts = pairs.length; c.demoOnly = demoOnly.length; c.appOnly = appOnly.length;
  const lh = (e: TextEl) => (e.lineHeight === 'normal' ? NaN : px(e.lineHeight));
  const rows: string[] = []; let prev: [TextEl, TextEl] | undefined;
  for (const [d, a] of pairs) {
    const diff: string[] = [], dfs = px(a.fontSize) - px(d.fontSize);
    if (dfs) { c.fontSize++; if (Math.abs(dfs) > 1) c.fontSizeGt1++; diff.push(`字級 ${d.fontSize}→${a.fontSize}`); }
    if (d.fontWeight !== a.fontWeight) { c.fontWeight++; diff.push(`字重 ${d.fontWeight}→${a.fontWeight}`); }
    if (d.lineHeight !== a.lineHeight && !(Math.abs(lh(d) - lh(a)) <= 1)) { c.lineHeightGt1++; diff.push(`行高 ${d.lineHeight}→${a.lineHeight}`); }
    if (d.color !== a.color) { c.color++; diff.push(`色 ${d.color}→${a.color}`); }
    if (d.fontFamily !== a.fontFamily) { c.fontFamily++; diff.push(`字型 ${d.fontFamily.slice(0, 30)}…→${a.fontFamily.slice(0, 30)}…`); }
    if (Math.abs(d.h - a.h) > 2) { c.heightGt2++; diff.push(`高 ${d.h}→${a.h}`); }
    if (prev) { const dd = d.y - prev[0].y, da = a.y - prev[1].y; if (dd > 0 && da > 0 && Math.abs(dd - da) > 2) { c.rhythmGt2++; diff.push(`與上一項的垂直距離 ${dd}→${da}`); } }
    prev = [d, a];
    if (diff.length) rows.push(`| ${d.text.slice(0, 18).replace(/\|/g, '｜')} | ${diff.join('；')} | \`${d.el.slice(0, 26)}\` → \`${a.el.slice(0, 40)}\` |`);
  }
  summary.push(c);
  md.push(`\n## ${view.name}\n`, `頁高 ${demo.height}→${app.height}。圖：\`${view.name}.pair.png\`（左 demo、右 app）。\n`,
    '### 指定配對（PAIRS）\n', '```', ...(lines.length ? lines : ['（這個畫面沒有指定配對）']), '```\n',
    `### 文字配對（${pairs.length} 組，樣式全同 ${pairs.length - rows.length}）\n`, '| 文字 | 差異（demo→app） | 元素 |', '|---|---|---|', ...rows, '',
    `### 只在 demo 出現的文字\n\n${demoOnly.map(e => e.text).join('｜') || '—'}\n`, `### 只在 app 出現的文字\n\n${appOnly.map(e => e.text).join('｜') || '—'}\n`);
}
await browser.close(); server?.close();

const row = (cells: (string | number)[]) => `| ${cells.join(' | ')} |`;
const table = [row(['view', ...HEAD]), row(['---', ...HEAD.map(() => '---')]), ...summary.map(s => row([s.view, ...COUNTS.map(k => s[k])]))];
if (against && !existsSync(join(against, 'summary.json'))) console.error(`--against: no summary.json in ${against}`);
if (against && existsSync(join(against, 'summary.json'))) {
  const base: Count[] = JSON.parse(readFileSync(join(against, 'summary.json'), 'utf8'));
  table.push('', `對照 ${againstArg}（前→後）：`, '', row(['view', ...HEAD]), row(['---', ...HEAD.map(() => '---')]),
    ...summary.map(s => { const b = base.find(b => b.view === s.view); return row([s.view, ...COUNTS.map(k => `${b?.[k] ?? '?'}→${s[k]}`)]); }));
}
writeFileSync(join(outDir, 'summary.json'), JSON.stringify(summary, null, 1));
writeFileSync(join(outDir, 'report.md'), [`# compare-ui-demo — ${new Date().toISOString().slice(0, 16)} — ${viewport.width}×${viewport.height}`, '', `demo ${urls.demo} · app ${urls.app}`, '', ...table, ...md].join('\n'));
console.log('\n' + table.join('\n'));
if (errors.size) console.log('\nconsole / exception:\n' + [...errors].join('\n'));
console.log(`\n報告：${join(outDir, 'report.md')}`);
// Non-zero when a named pair differs or is missing: a stage is done when this exits 0.
process.exit(summary.some(s => s.pairsDiffer || s.pairsMissing) ? 1 : 0);
