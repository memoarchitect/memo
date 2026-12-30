// Complete element maps use the page tables as their inventory and SysML source
// for names, native kinds and inheritance. No model relationships are inferred.
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { join } from 'node:path';
import { root, byName, declarationRecords } from './lib/sysml-source.mjs';
import { sectionFor } from './lib/reference-sections.mjs';
import { writePicture } from './lib/doc-pictures.mjs';

const slugs = ['operational', 'functional', 'logical', 'implementation', 'realization',
  'requirements', 'safety-risk', 'cybersecurity', 'human-factors', 'verification-validation'];
const output = join(root, 'docs/assets/ontology');
const xml = (value) => String(value).replaceAll('&', '&amp;').replaceAll('<', '&lt;')
  .replaceAll('>', '&gt;').replaceAll('"', '&quot;').replaceAll("'", '&apos;');
const wrap = (value, limit = 45) => {
  const lines = [''];
  for (const word of value.split(/\s+/)) {
    if (lines.at(-1).length + word.length + 1 > limit) lines.push(word);
    else lines[lines.length - 1] += `${lines.at(-1) ? ' ' : ''}${word}`;
  }
  return lines;
};
const middleware = ['messaging', 'ros'];
const extensions = ['clinical', 'anatomy'];
const pageSpecs = [
  ...slugs.map((slug, index) => ({slug, index, path: `docs/ontology/${slug}.md`, extension: false, middleware: false})),
  ...middleware.map((name) => ({slug: `middleware-${name}`, name, path: `docs/ontology/middleware/${name}.md`, extension: true, middleware: true})),
  ...extensions.map((name) => ({slug: `extension-${name.replaceAll('_', '-')}`, name, path: `docs/ontology/extensions/${name.replaceAll('_', '-')}.md`, extension: true, middleware: false})),
];
const pages = pageSpecs.map(({slug, index, path, extension, middleware: isMiddleware, name}) => {
  const page = readFileSync(join(root, path), 'utf8');
  const title = page.match(/^# (.+)$/m)[1];
  const region = page.split('<!-- element-reference:start -->')[1]?.split('<!-- element-reference:end -->')[0];
  if (!region) throw new Error(`${slug}: missing element tables`);
  const groups = [];
  for (const line of region.split('\n')) {
    const heading = line.match(/^### (.+)$/);
    if (heading) groups.push({ title: heading[1], elements: [] });
    const row = line.match(/^\| (?:<span id="[^"]+"><\/span>)?\[`([^`]+)`\]\(([^)]+)\)/);
    if (!row) continue;
    const element = byName.get(row[1]);
    if (!element) throw new Error(`${slug}: unknown element ${row[1]}`);
    if (!groups.length) throw new Error(`${slug}: ungrouped element ${row[1]}`);
    const expected = `${extension ? '../..' : '..'}/sysml-api/${element.record.outputPath}#${element.name.toLowerCase()}`;
    const sourceLink = line.match(/\]\((\.\.\/(?:\.\.\/)?sysml-api\/[^)]+)\)/)?.[1];
    if (sourceLink !== expected) throw new Error(`${slug}: incorrect source link for ${row[1]}: expected ${expected}`);
    groups.at(-1).elements.push(element);
  }
  const names = groups.flatMap((group) => group.elements.map((element) => element.name));
  if (!names.length || names.length !== new Set(names).size) throw new Error(`${slug}: empty or duplicate inventory`);
  const kinds = new Set(['part def', 'item def', 'action def', 'use case def',
    'requirement def', 'verification def', 'state def', 'port def', 'interface def',
    'flow def', 'constraint def', 'calc def', 'attribute def']);
  const sourcePrefix = isMiddleware ? `middleware/${name}/` : extension ? `extensions/${name}` : `${index < 5 ? 'architecture' : 'assurance'}/${slug === 'safety-risk' ? 'risk' : slug.replaceAll('-', '_')}/`;
  const expected = declarationRecords.filter((element) => (extension || kinds.has(element.kind))
    && (element.record.relativeSource.startsWith(sourcePrefix)
      || (slug === 'logical' && element.record.relativeSource.startsWith('architecture/decisions/'))))
    .map((element) => element.name);
  // The operational page explains both levels of work. The clinical one is declared in the clinical package.
  if (slug === 'operational') expected.push('ClinicalUseCase', 'ClinicalWorkflow', 'ClinicalScenario', 'ClinicalStep');
  if (slug === 'functional') expected.push('FunctionalRoot');
  if (slug === 'logical') expected.push('ProductFeature', 'TransitionRecord');
  if (slug === 'human-factors') expected.push('ReasonablyForeseeableMisuse');
  const missing = expected.filter((name) => !names.includes(name));
  const extra = names.filter((name) => !expected.includes(name));
  if (missing.length || extra.length) throw new Error(`${slug}: inventory mismatch; missing ${missing}; extra ${extra}`);
  return { slug, title, groups, extension, count: names.length, color: extension || index < 5 ? '#315f9b' : '#a54442',
    fill: extension || index < 5 ? '#e8f0fc' : '#fceeed', module: isMiddleware ? 'Opt-in middleware' : extension ? 'Optional extension' : index < 5 ? 'Architecture' : 'Assurance' };
});

const declaredParents = (element) => (element.signature.match(/(?:specializes|:>)\s+(.+)$/)?.[1] ?? '')
  .split(',').map((name) => name.trim()).filter(Boolean);
const assessmentLink = byName.get('AssessesDifficulty');
if (assessmentLink?.relationEnds.map((end) => `${end.role}:${end.type}`).join(',')
    !== 'source:TaskDifficultyAssessment,target:ScenarioStep') {
  throw new Error('AssessesDifficulty source or target changed; review the explanatory map.');
}
const abstractFill = '#fff2cc', abstractStroke = '#946200';
const concreteFill = '#ffffff', concreteStroke = '#668099';
const cardWidth = 320, width = 1140;
mkdirSync(output, { recursive: true });
const drawioPages = [], extensionDrawioPages = [];
for (const page of pages) {
  const { title, slug, color, fill, groups, count, module, extension } = page;
  const moduleLabel = `${module}${extension ? '' : ' module'}`;
  const allNames = new Set(groups.flatMap((group) => group.elements.map((element) => element.name)));
  const groupOf = new Map(groups.flatMap((group) => group.elements.map((element) => [element.name, group.title])));
  let cursor = 164;
  const layout = groups.map((group, groupIndex) => {
    const y = cursor;
    const names = new Set(group.elements.map((element) => element.name));
    // Qualified standard-library names are never resolved as MEMO definitions.
    const referenceNames = [...new Set(group.elements.flatMap(declaredParents))]
      .filter((name) => (allNames.has(name) || (extension && byName.has(name))) && !names.has(name));
    const nodes = [...referenceNames.map((name) => ({ element: byName.get(name), reference: true })),
      ...group.elements.map((element) => ({ element, reference: false }))];
    const byNodeName = new Map(nodes.map((node) => [node.element.name, node]));
    const depthOf = (node, visiting = new Set()) => {
      if (node.depth !== undefined) return node.depth;
      if (visiting.has(node.element.name)) throw new Error(`Inheritance cycle: ${node.element.name}`);
      visiting.add(node.element.name);
      const parentNames = node.reference ? [] : declaredParents(node.element);
      // Place the assessed action below the assessment, without implying inheritance.
      if (slug === 'operational' && node.element.name === 'ScenarioStep') parentNames.push('TaskDifficultyAssessment');
      const parents = parentNames.filter((name) => byNodeName.has(name)).map((name) => byNodeName.get(name));
      node.depth = parents.length ? 1 + Math.max(...parents.map((parent) => depthOf(parent, new Set(visiting)))) : 0;
      return node.depth;
    };
    nodes.forEach((node) => depthOf(node));
    const connected = new Set();
    for (const node of nodes) {
      if (node.reference) continue;
      for (const name of declaredParents(node.element).filter((name) => byNodeName.has(name))) {
        connected.add(node.element.name); connected.add(name);
      }
    }
    if (slug === 'operational' && byNodeName.has('TaskDifficultyAssessment')) {
      connected.add('TaskDifficultyAssessment'); connected.add('ScenarioStep');
    }
    // Keep unrelated cards below each family, so arrows do not detour around them.
    if (connected.size) {
      const lastFamilyDepth = Math.max(...nodes.filter((node) => connected.has(node.element.name)).map((node) => node.depth));
      nodes.filter((node) => !connected.has(node.element.name)).forEach((node) => { node.depth = lastFamilyDepth + 1; });
    }
    const cards = [];
    cursor = y + 54;
    for (let depth = 0; depth <= Math.max(...nodes.map((node) => node.depth)); depth++) {
      const level = nodes.filter((node) => node.depth === depth);
      for (let i = 0; i < level.length; i += 3) {
        const row = level.slice(i, i + 3).map((node) => {
          const parents = declaredParents(node.element);
          const parentLines = node.reference ? [allNames.has(node.element.name) ? 'Reference · defined in another group' : `Reference · ${sectionFor(node.element.record).title}`]
            : wrap(parents.length ? `Extends: ${parents.join(', ')}` : 'No explicit parent', 41);
          return { ...node, parentLines, height: Math.max(90, 67 + parentLines.length * 17) };
        });
        const rowHeight = Math.max(...row.map((node) => node.height));
        const start = (width - (row.length * cardWidth + (row.length - 1) * 36)) / 2;
        row.forEach((card, column) => cards.push({ ...card, id: `element-${groupIndex}-${card.element.name}`,
          x: start + column * (cardWidth + 36), y: cursor, height: rowHeight }));
        cursor += rowHeight + 64;
      }
    }
    cursor -= 40;
    const cardByName = new Map(cards.map((card) => [card.element.name, card]));
    const edges = cards.filter((card) => !card.reference).flatMap((child) => declaredParents(child.element)
      .filter((name) => cardByName.has(name)).map((name) => ({ child, parent: cardByName.get(name) })));
    if (slug === 'operational' && cardByName.has('TaskDifficultyAssessment')) {
      edges.push({ child: cardByName.get('TaskDifficultyAssessment'), parent: cardByName.get('ScenarioStep'), relation: 'AssessesDifficulty' });
    }
    const height = cursor - y;
    cursor += 22;
    return { ...group, y, height, cards, edges };
  });
  const height = cursor + 8;
  const svg = [
    `<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}" viewBox="0 0 ${width} ${height}" role="img" aria-labelledby="title desc">`,
    `<title id="title">${xml(title)}: ${count} definition${count === 1 ? '' : 's'} and their inheritance</title>`,
    `<desc id="desc">Amber cards are abstract types. White cards are concrete types. Hollow-triangle arrows point from a child to its direct parent. Dashed cards repeat a parent defined in another group. Other direct parents are named on each card.</desc>`,
    `<defs><marker id="relationship-arrow" viewBox="0 0 12 12" refX="11" refY="6" markerWidth="11" markerHeight="11" orient="auto" markerUnits="userSpaceOnUse"><path d="M1 1 L11 6 L1 11 Z" fill="#176b68"/></marker><marker id="parent-arrow" viewBox="0 0 12 12" refX="11" refY="6" markerWidth="12" markerHeight="12" orient="auto" markerUnits="userSpaceOnUse"><path d="M1 1 L11 6 L1 11 Z" fill="#fff" stroke="#516477" stroke-width="1.5"/></marker></defs>`,
    `<style>text{font-family:Arial,Helvetica,sans-serif;fill:#182b40}.kind{font-size:14px;fill:#42566c}.name{font-size:19px;font-weight:700}.parent{font-size:13px;fill:#42566c}.edge{fill:none;stroke:#516477;stroke-width:1.7;stroke-linejoin:round;marker-end:url(#parent-arrow)}</style>`,
    `<rect width="${width}" height="${height}" fill="#fff"/>`,
    `<rect x="12" y="12" width="1116" height="${height - 24}" rx="9" fill="#fff" stroke="${color}" stroke-width="2"/>`,
    `<path d="M22 13H1118Q1127 13 1127 22V146H13V22Q13 13 22 13Z" fill="${fill}"/>`,
    `<text x="34" y="48" font-size="26" font-weight="700">${xml(title)}</text>`,
    `<text x="34" y="78" font-size="16">${moduleLabel} · ${count} definition${count === 1 ? '' : 's'} · ${slug === 'operational' ? 'inheritance and assessment link' : 'direct inheritance'}</text>`,
    `<rect x="34" y="101" width="18" height="18" rx="3" fill="${abstractFill}" stroke="${abstractStroke}"/><text x="61" y="115" font-size="14">Abstract type</text>`,
    `<rect x="190" y="101" width="18" height="18" rx="3" fill="${concreteFill}" stroke="${concreteStroke}"/><text x="217" y="115" font-size="14">Concrete type</text>`,
    `<path d="M354 111H400" class="edge"/><text x="414" y="115" font-size="14">Child → parent</text>`,
    `<rect x="576" y="101" width="18" height="18" rx="3" fill="#fff" stroke="${concreteStroke}" stroke-dasharray="4 3"/><text x="603" y="115" font-size="14">${extension ? 'Dashed card: parent defined outside this group' : 'Dashed card: parent shown elsewhere on this page'}</text>`,
  ];
  if (slug === 'operational') svg.push('<path d="M34 135H66" fill="none" stroke="#176b68" stroke-width="2" marker-end="url(#relationship-arrow)"/><text x="78" y="139" font-size="13">Filled green arrow: named relationship between model usages</text>');
  const cells = ['<mxCell id="0"/>', '<mxCell id="1" parent="0"/>'];
  const cell = (id, label, style, parent, x, y, w, h) => cells.push(`<mxCell id="${id}" value="${xml(label)}" style="${style}" vertex="1" parent="${parent}"><mxGeometry x="${x}" y="${y}" width="${w}" height="${h}" as="geometry"/></mxCell>`);
  cell('module', `${title} — ${moduleLabel} (${count} definition${count === 1 ? '' : 's'})<br><span style="font-size:14px">Amber: abstract · White: concrete · Hollow triangle: parent · Dashed: reference to another group</span>`,
    `swimlane;html=1;startSize=134;horizontal=1;fillColor=${fill};strokeColor=${color};fontSize=22;fontStyle=1;`, '1', 12, 12, 1116, height - 24);
  for (const [g, group] of layout.entries()) {
    svg.push(`<rect x="28" y="${group.y}" width="1084" height="${group.height}" rx="6" fill="#f8fafc" stroke="#c0ccda"/>`,
      `<path d="M29 ${group.y + 6}Q29 ${group.y + 1} 35 ${group.y + 1}H1105Q1111 ${group.y + 1} 1111 ${group.y + 6}V${group.y + 34}H29Z" fill="${fill}"/>`,
      `<text x="46" y="${group.y + 24}" font-size="17" font-weight="700">${xml(group.title)} (${group.elements.length})</text>`);
    cell(`group-${g}`, `${group.title} (${group.elements.length})`, `swimlane;html=1;startSize=34;fillColor=${fill};swimlaneFillColor=#f8fafc;strokeColor=#c0ccda;fontSize=17;fontStyle=1;`, 'module', 16, group.y - 12, 1084, group.height);
    for (const [edgeIndex, { child, parent, relation }] of group.edges.entries()) {
      if (relation) {
        const sx = child.x + cardWidth / 2, sy = child.y + child.height;
        const tx = parent.x + cardWidth / 2, ty = parent.y, middle = (sy + ty) / 2;
        svg.push(`<path data-relation="${relation}" data-source="${child.element.name}" data-target="${parent.element.name}" d="M${sx} ${sy}V${middle}H${tx}V${ty}" fill="none" stroke="#176b68" stroke-width="2" marker-end="url(#relationship-arrow)"/>`,
          `<rect x="${(sx + tx) / 2 - 80}" y="${middle - 23}" width="160" height="22" rx="3" fill="#f8fafc"/>`,
          `<text x="${(sx + tx) / 2}" y="${middle - 7}" text-anchor="middle" font-size="15" fill="#176b68">${relation}</text>`);
        cells.push(`<mxCell id="assessment-relationship" value="AssessesDifficulty" style="edgeStyle=orthogonalEdgeStyle;endArrow=block;endFill=1;strokeColor=#176b68;fontColor=#176b68;exitX=0.5;exitY=1;entryX=0.5;entryY=0;" edge="1" parent="group-${g}" source="${child.id}" target="${parent.id}"><mxGeometry relative="1" as="geometry"/></mxCell>`);
        continue;
      }
      const cx = child.x + cardWidth / 2, px = parent.x + cardWidth / 2;
      const py = parent.y + parent.height, cy = child.y;
      const nearby = cy - py <= 66;
      // Longer edges use the outside gutter, never the intervening cards.
      const gutter = cx <= width / 2 ? 40 : 1100;
      const points = nearby ? [[cx, cy], [cx, cy - 32], [px, cy - 32], [px, py]]
        : [[cx, cy], [cx, cy - 24], [gutter, cy - 24], [gutter, py + 24], [px, py + 24], [px, py]];
      svg.push(`<path data-child="${xml(child.element.name)}" data-parent="${xml(parent.element.name)}" d="${points.map(([x, y], i) => `${i ? 'L' : 'M'}${x} ${y}`).join(' ')}" class="edge"/>`);
      const waypoints = points.slice(1, -1).map(([x, y]) => `<mxPoint x="${x - 28}" y="${y - group.y}"/>`).join('');
      cells.push(`<mxCell id="inheritance-${g}-${edgeIndex}" value="" style="html=1;endArrow=block;endFill=0;strokeColor=#516477;strokeWidth=1.7;exitX=0.5;exitY=0;entryX=0.5;entryY=1;" edge="1" parent="group-${g}" source="${child.id}" target="${parent.id}"><mxGeometry relative="1" as="geometry"><Array as="points">${waypoints}</Array></mxGeometry></mxCell>`);
    }
    for (const card of group.cards) {
      const { element, x, y, height: h, parentLines, reference } = card;
      const kind = `«${element.abstract ? 'abstract ' : ''}${element.kind}»`;
      const cardFill = element.abstract ? abstractFill : concreteFill;
      const cardStroke = element.abstract ? abstractStroke : concreteStroke;
      svg.push(`<g data-element="${xml(element.name)}" data-reference="${reference}" data-abstract="${element.abstract}"><title>${xml(reference ? `Reference to ${element.name} in ${groupOf.get(element.name) ?? sectionFor(element.record).title}` : element.name)}</title>`,
        `<rect x="${x}" y="${y}" width="${cardWidth}" height="${h}" rx="6" fill="${cardFill}" stroke="${cardStroke}" stroke-width="1.5"${reference ? ' stroke-dasharray="6 4"' : ''}/>`,
        `<text x="${x + 14}" y="${y + 23}" class="kind">${xml(kind)}</text>`,
        `<text x="${x + 14}" y="${y + 49}" class="name"${element.name.length > 27 ? ` textLength="${cardWidth - 28}" lengthAdjust="spacingAndGlyphs"` : ''}>${xml(element.name)}</text>`);
      parentLines.forEach((line, l) => svg.push(`<text x="${x + 14}" y="${y + 72 + l * 17}" class="parent">${xml(line)}</text>`));
      svg.push('</g>');
      const label = `<span style="font-size:14px">${xml(kind)}</span><br><b>${xml(element.name)}</b><br><span style="font-size:13px">${parentLines.map(xml).join('<br>')}</span>`;
      cell(card.id, label, `rounded=1;html=1;whiteSpace=wrap;fillColor=${cardFill};strokeColor=${cardStroke};strokeWidth=1.5;${reference ? 'dashed=1;' : ''}fontSize=19;align=left;spacingLeft=14;`, `group-${g}`, x - 28, y - group.y, cardWidth, h);
    }
  }
  svg.push('</svg>');
  writePicture(join(output, `elements-${slug}.svg`), `${svg.join('\n')}\n`);
  (extension ? extensionDrawioPages : drawioPages).push(`<diagram id="${slug}" name="${xml(title)}"><mxGraphModel dx="1140" dy="${height}" grid="1" gridSize="10" page="1" pageWidth="1140" pageHeight="${height}"><root>${cells.join('')}</root></mxGraphModel></diagram>`);
  console.log(`${slug}: ${count} source-checked elements; ${layout.reduce((sum, group) => sum + group.edges.length, 0)} arrows`);
}
writeFileSync(join(output, 'layer-element-overviews.drawio'), `<?xml version="1.0" encoding="UTF-8"?>\n<mxfile host="app.diagrams.net">${drawioPages.join('\n')}</mxfile>\n`);

writeFileSync(join(output, 'extension-element-overviews.drawio'), `<?xml version="1.0" encoding="UTF-8"?>\n<mxfile host="app.diagrams.net">${extensionDrawioPages.join('\n')}</mxfile>\n`);
