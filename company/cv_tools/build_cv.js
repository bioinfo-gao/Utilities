// Generic CV builder: node build_cv.js <CV_master.json> <version.json> <out.docx>
// master = verified facts (SSOT); version = per-job selection + tailored wording. Layout mirrors the user's original CV.
const fs = require('fs');
const { Document, Packer, Paragraph, TextRun, AlignmentType, BorderStyle, Footer,
        LevelFormat, TabStopType, Table, TableRow, TableCell, WidthType, ExternalHyperlink } = require('docx');

const [masterPath, versionPath, outPath] = process.argv.slice(2);
if (!outPath) { console.error('usage: node build_cv.js <CV_master.json> <version.json> <out.docx>'); process.exit(2); }
const M = JSON.parse(fs.readFileSync(masterPath, 'utf8'));
const V = JSON.parse(fs.readFileSync(versionPath, 'utf8'));

const FONT = 'Times New Roman', SZ = V.font_size || 21; // 10.5 pt unless the version file sets font_size (half-points)
const r = (text, o = {}) => new TextRun({ text, font: FONT, size: SZ, ...o });
function authorRuns(s, rf = r) {               // bold the user's own name inside author strings
  const out = []; const re = /(Zhen Gao|Gao, Zhen)/g; let last = 0, m;
  while ((m = re.exec(s))) {
    if (m.index > last) out.push(rf(s.slice(last, m.index)));
    out.push(rf(m[0], { bold: true })); last = m.index + m[0].length;
  }
  if (last < s.length) out.push(rf(s.slice(last)));
  return out;
}
const section = (t) => new Paragraph({ keepNext: true, spacing: { before: V.compact ? 110 : 160, after: V.compact ? 50 : 80 },
  border: { bottom: { style: BorderStyle.SINGLE, size: 6, color: '000000', space: 1 } },
  children: [new TextRun({ text: t, font: FONT, size: 22, bold: true })] });
const bullet = (children) => new Paragraph({ numbering: { reference: 'b', level: 0 }, spacing: { after: V.compact ? 15 : 30 }, children });
const TAB = [{ type: TabStopType.LEFT, position: 1700 }];
const job = (j, pb) => [
  new Paragraph({ keepNext: true, pageBreakBefore: !!pb, spacing: { before: 120, after: 0 }, tabStops: TAB,
    children: [r(j.dates), r('\t'), r(j.title, { bold: true })] }),
  new Paragraph({ keepNext: true, spacing: { after: 40 }, tabStops: TAB, children: [r(j.org, { italics: true })] }),
];
const PUBSZ = V.pub_size || SZ; // optional smaller font for publication lists (set in the version file)
const rp = (text, o = {}) => new TextRun({ text, font: FONT, size: PUBSZ, ...o });
// optional (version file: truncate_authors = N): keep first 3 authors and the user's own name; lists of <= N authors untouched
function shortAuthors(a, N) {
  if (!N || a.includes('…')) return a;
  const m = a.match(/^(.*?)(\s*\(\d{4}\)[.,]?\s*)$/); const body = m ? m[1] : a, tail = m ? m[2] : '';
  const semi = body.includes(';');
  const names = (semi ? body.split(/;\s*/) : body.split(/,\s*(?:and\s+)?|\s+and\s+/)).map(x => x.trim()).filter(Boolean);
  if (names.length <= N) return a;
  const gi = names.findIndex(x => /^(Zhen Gao|Gao, Zhen)$/.test(x));
  const sep = semi ? '; ' : ', ';
  const out = names.slice(0, 3);
  if (gi >= 3) { out.push('…', names[gi]); if (gi < names.length - 1) out.push('…'); }
  else out.push('…');
  return out.join(sep) + tail;
}
const pub = (p) => new Paragraph({ spacing: { after: V.pub_size ? 20 : 70 },
  children: [...authorRuns(shortAuthors(p.authors, V.truncate_authors), rp), rp(' ' + p.title + ' '), rp(p.venue, { italics: true })] });

// ---- lookups with hard failure on unknown ids (a typo must not silently drop content) ----
const jobById = Object.fromEntries(M.jobs.map(j => [j.id, j]));
const pubById = Object.fromEntries(M.publications.map(p => [p.id, p]));
function need(map, id, kind) { if (!map[id]) throw new Error(`unknown ${kind} id: ${id}`); return map[id]; }

const kids = [];
kids.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 20 },
  children: [new TextRun({ text: M.name, font: FONT, size: 30, bold: true })] }));
kids.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 60 }, children: [r(V.headline)] }));
kids.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 100 },
  children: [r(`E-mail: ${M.contact.email}     Phone: ${M.contact.phone}`)] }));

kids.push(section(V.summary_title || 'Summary'));
V.summary.forEach(t => kids.push(Array.isArray(t) ? bullet([r(t[0], { bold: true }), r(t[1])]) : bullet([r(t)]))); // [label, text] -> bold label

if (V.core_expertise && V.core_expertise.length) {   // optional: omit (or [] ) to merge Core Expertise into Summary
  kids.push(section('Core Expertise'));
  V.core_expertise.forEach(([h, t]) => kids.push(bullet([r(h, { bold: true }), r(t)])));
}

kids.push(section('Education'));
M.education.forEach(e => kids.push(new Paragraph({ spacing: { after: 20 }, tabStops: TAB,
  children: [r(e.degree), r('\t'), r(e.field + ' '), r(e.date, { italics: true })] })));

kids.push(section('Work Experience'));
V.jobs.forEach(vj => {
  const j = need(jobById, vj.id, 'job');
  if (vj.inline) {   // one-paragraph job: dates<TAB>title, org — first bullet (older/short roles)
    const bm = Object.fromEntries(j.bullets.map(b => [b.id, b.text]));
    kids.push(new Paragraph({ spacing: { before: 60, after: 20 }, tabStops: TAB, keepLines: true,
      children: [r(j.dates), r('\t'), r(j.title + ', ', { bold: true }), r(j.org, { italics: true }), r(' – ' + vj.bullets.map(b => need(bm, b, `bullet in ${j.id}`)).join(' '))] }));
    return;
  }
  kids.push(...job(j, vj.page_break_before));
  const bmap = Object.fromEntries(j.bullets.map(b => [b.id, b.text]));
  vj.bullets.forEach(bid => kids.push(bullet([r(need(bmap, bid, `bullet in ${j.id}`))])));
});

// publications: selected (in version order) then all remaining in master order -> nothing can be dropped
const sel = V.selected_publications.map(id => need(pubById, id, 'publication'));
const selSet = new Set(V.selected_publications);
kids.push(section(V.selected_publications_title || 'Selected Publications'));
sel.forEach(p => kids.push(pub(p)));
const rest = V.selected_only ? [] : M.publications.filter(p => !selSet.has(p.id));
if (V.publications_footer) kids.push(new Paragraph({ spacing: { before: 40, after: 20 }, children: [rp(V.publications_footer.text + ' '),
  new ExternalHyperlink({ link: V.publications_footer.url, children: [rp(V.publications_footer.label || V.publications_footer.url, { color: '0000EE', underline: {} })] })] }));
if (rest.length) { if (!V.single_pub_list) kids.push(section('Additional Publications')); rest.forEach(p => kids.push(pub(p))); }

kids.push(section('Reviewer for Academic Journals'));
if (V.reviewer_inline) {
  kids.push(new Paragraph({ spacing: { after: 20 }, children: [rp(M.reviewer_journals.map(j => V.abbreviate_journal ? j.replace(/^Journal of /, 'J. ') : j).join('; ') + '.')] }));
}
else {
const NC = V.reviewer_columns || 2;
const J = M.reviewer_journals.map(j => V.abbreviate_journal ? j.replace(/^Journal of /, 'J. ') : j);
const per = Math.ceil(J.length / NC);
const TOTW = 12240 - 2 * ((V.margin && V.margin.lr) || 1100);
// column widths proportional to the longest name in each column (+ bullet indent), so names wrap as little as possible
const colMax = Array.from({ length: NC }, (_, c) => Math.max(...J.slice(c * per, (c + 1) * per).map(x => x.length + 4)));
const sumMax = colMax.reduce((a, b) => a + b, 0);
const COLWS = V.reviewer_columns ? colMax.map(m => Math.floor(TOTW * m / sumMax)) : Array(NC).fill(Math.floor(TOTW / NC));
const NB = { style: BorderStyle.NONE, size: 0, color: 'FFFFFF' };
const noB = { top: NB, bottom: NB, left: NB, right: NB };
const cell = (t, w) => new TableCell({ width: { size: w, type: WidthType.DXA }, borders: noB,
  margins: V.reviewer_columns ? { top: 0, bottom: 0, left: 30, right: 30 } : undefined,
  children: t ? [bullet([rp(t)])] : [new Paragraph('')] });
kids.push(new Table({ width: { size: COLWS.reduce((a, b) => a + b, 0), type: WidthType.DXA }, columnWidths: COLWS,
  borders: { ...noB, insideHorizontal: NB, insideVertical: NB },
  rows: Array.from({ length: per }, (_, i) => new TableRow({ children: Array.from({ length: NC }, (_, c) => cell(J[i + c * per], COLWS[c])) })) }));
}

const doc = new Document({
  creator: M.name.replace(/, PhD$/, ''),
  styles: { default: { document: { run: { font: FONT, size: SZ } } } },
  numbering: { config: [{ reference: 'b', levels: [{ level: 0, format: LevelFormat.BULLET, text: '•',
    alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 360, hanging: 240 } } } }] }] },
  sections: [{
    properties: { page: { size: { width: 12240, height: 15840 }, margin: { top: (V.margin && V.margin.tb) || 1000, bottom: (V.margin && V.margin.tb) || 1000, left: (V.margin && V.margin.lr) || 1100, right: (V.margin && V.margin.lr) || 1100 } } },
    footers: { default: new Footer({ children: [new Paragraph({ alignment: AlignmentType.CENTER,
      children: [new TextRun({ text: `${M.name}  |  ${M.contact.email}  |  ${M.contact.phone}`, font: FONT, size: 18 })] })] }) },
    children: kids,
  }],
});
Packer.toBuffer(doc).then(b => fs.writeFileSync(outPath, b));
