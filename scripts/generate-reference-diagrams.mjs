import { mkdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('../', import.meta.url));
const output = join(root, 'docs', 'assets', 'reference');
mkdirSync(output, { recursive: true });

const esc = (value) => String(value)
  .replaceAll('&', '&amp;')
  .replaceAll('<', '&lt;')
  .replaceAll('>', '&gt;')
  .replaceAll('"', '&quot;');

const text = (x, y, label, { size = 22, weight = 700, fill = '#0b2b49', anchor = 'middle' } = {}) => {
  const lines = String(label).split('\n');
  const start = y - ((lines.length - 1) * size * 0.58);
  return `<text x="${x}" y="${start}" text-anchor="${anchor}" font-family="Nunito, Arial, sans-serif" font-size="${size}" font-weight="${weight}" fill="${fill}">${lines.map((line, index) => `<tspan x="${x}" dy="${index ? size * 1.16 : 0}">${esc(line)}</tspan>`).join('')}</text>`;
};

const group = (x, y, width, height, title, accent) => `
  <rect x="${x}" y="${y}" width="${width}" height="${height}" rx="24" fill="#f7fafc" stroke="${accent}" stroke-width="2"/>
  <rect x="${x}" y="${y}" width="${width}" height="58" rx="24" fill="${accent}"/>
  <rect x="${x}" y="${y + 34}" width="${width}" height="24" fill="${accent}"/>
  ${text(x + 24, y + 38, title, { size: 22, weight: 850, fill: '#ffffff', anchor: 'start' })}`;

const node = (x, y, width, height, label, accent, fill = '#ffffff') => `
  <rect x="${x}" y="${y}" width="${width}" height="${height}" rx="14" fill="${fill}" stroke="${accent}" stroke-width="2"/>
  ${text(x + width / 2, y + height / 2 + 7, label, { size: 19, weight: 750 })}`;

const edge = (x1, y1, x2, y2, label = '', { color = '#536b7a', dashed = false, labelX, labelY } = {}) => {
  const mx = labelX ?? (x1 + x2) / 2;
  const my = labelY ?? (y1 + y2) / 2;
  const labelWidth = Math.max(82, label.length * 9.2 + 22);
  return `
  <path d="M ${x1} ${y1} L ${x2} ${y2}" fill="none" stroke="${color}" stroke-width="2.4" ${dashed ? 'stroke-dasharray="8 7"' : ''} marker-end="url(#arrow)"/>
  ${label ? `<rect x="${mx - labelWidth / 2}" y="${my - 18}" width="${labelWidth}" height="28" rx="14" fill="#ffffff" stroke="#d8e2e9"/><text x="${mx}" y="${my + 2}" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="13" font-weight="650" fill="#395467">${esc(label)}</text>` : ''}`;
};

const diagram = ({ title, subtitle, width = 1600, height, accent, body }) => `<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}" viewBox="0 0 ${width} ${height}" role="img" aria-labelledby="title desc">
  <title id="title">${esc(title)}</title>
  <desc id="desc">${esc(subtitle)}</desc>
  <defs>
    <marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">
      <path d="M 0 0 L 10 5 L 0 10 z" fill="#536b7a"/>
    </marker>
    <filter id="shadow" x="-10%" y="-10%" width="120%" height="130%"><feDropShadow dx="0" dy="8" stdDeviation="12" flood-color="#0b2b49" flood-opacity=".09"/></filter>
  </defs>
  <rect width="${width}" height="${height}" rx="28" fill="#ffffff"/>
  <rect x="0" y="0" width="${width}" height="92" rx="28" fill="#0b2b49"/>
  <rect x="0" y="64" width="${width}" height="28" fill="#0b2b49"/>
  ${text(44, 48, title, { size: 30, weight: 900, fill: '#ffffff', anchor: 'start' })}
  ${text(width - 44, 48, subtitle, { size: 17, weight: 650, fill: '#bcd1df', anchor: 'end' })}
  <g filter="url(#shadow)">${body}</g>
  <rect x="24" y="24" width="12" height="44" rx="6" fill="${accent}"/>
</svg>`;

const write = (name, spec) => writeFileSync(join(output, `${name}.svg`), diagram(spec));

write('artifacts-elements', {
  title: 'Artifact elements', subtitle: 'reusable classifications for model-backed outputs', height: 590, accent: '#d97904',
  body: `
    ${group(40, 120, 1520, 390, 'Artifact classification', '#d97904')}
    ${node(100, 265, 240, 76, 'ArtifactKindDef', '#d97904')}${node(470, 190, 240, 70, 'View artifact kinds', '#d97904')}${node(470, 310, 240, 70, 'Evidence artifact kinds', '#d97904')}${node(840, 190, 240, 70, 'Document artifact kinds', '#d97904')}${node(840, 310, 240, 70, 'Test artifact kinds', '#d97904')}${node(1210, 250, 250, 76, 'Methodology bindings', '#d97904')}
    ${edge(340, 303, 470, 225, 'classifies')}${edge(340, 303, 470, 345, 'classifies')}${edge(710, 225, 840, 225)}${edge(710, 345, 840, 345)}${edge(1080, 285, 1210, 288, 'selected by')}
  `,
});

write('rules-elements', {
  title: 'Rule packages', subtitle: 'selectable SysML constraints evaluated against a project model', height: 700, accent: '#7d61c8',
  body: `
    ${group(40, 120, 1520, 500, 'Constraint families', '#7d61c8')}
    ${node(80, 220, 200, 70, 'Closure', '#7d61c8')}${node(340, 220, 200, 70, 'Coverage', '#7d61c8')}${node(600, 220, 200, 70, 'Cross-layer', '#7d61c8')}${node(860, 220, 200, 70, 'Lifecycle', '#7d61c8')}${node(1120, 220, 200, 70, 'Ontology', '#7d61c8')}${node(1380, 220, 140, 70, 'Quantitative', '#7d61c8')}
    ${node(80, 390, 240, 68, 'Methodology selection', '#7d61c8')}${node(450, 390, 220, 68, 'Project model', '#7d61c8')}${node(800, 390, 220, 68, 'Constraint result', '#7d61c8')}${node(1150, 390, 260, 68, 'Quality gate evidence', '#7d61c8')}
    ${edge(320, 424, 450, 424, 'selects')}${edge(670, 424, 800, 424, 'evaluates')}${edge(1020, 424, 1150, 424, 'records')}
  `,
});

console.log('Generated reference diagrams.');
