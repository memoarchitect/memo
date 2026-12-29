// The table of each exchange format's mapping, from the ontology's own `ExchangeField` and `ExchangeTerm` parts.
// Run with --check to fail when the page is out of date.
import { readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { records, root } from './lib/sysml-source.mjs';

const PAGE = join(root, 'docs/ontology/spectra-mapping.md');
const START = '<!-- exchange-mapping:start -->', END = '<!-- exchange-mapping:end -->';
// Each package says how its own kinds are exchanged, in a file of the same folder.
const source = records.filter(({ relativeSource }) => relativeSource.startsWith('viewpoints/rendering/')).map((record) => record.source).join('\n');

const parts = (kind) => [...source.matchAll(new RegExp(`part \\w+ : ${kind} \\{(.*)\\}`, 'g'))].map(([, body]) => {
  const values = (name) => {
    const text = new RegExp(`:>> ${name} = (\\([^)]*\\)|"[^"]*")`).exec(body)?.[1] ?? '';
    return [...text.matchAll(/"([^"]*)"/g)].map(([, value]) => value);
  };
  return { values, first: (name) => values(name)[0], is: (name) => body.includes(`:>> ${name} = true`) };
});
const cell = (text) => text.replaceAll('|', '\\|');
const table = (heads, rows) => [`| ${heads.join(' | ')} |`, `| ${heads.map(() => '---').join(' | ')} |`, ...rows.map((row) => `| ${row.map(cell).join(' | ')} |`)].join('\n');
const code = (text) => `\`${text}\``;

const terms = new Map();
for (const term of parts('ExchangeTerm')) {
  const column = term.first('exchangeColumn');
  const value = term.first('attributeValue');
  terms.set(column, [...(terms.get(column) ?? []), { from: code(term.first('kindName')) + (value ? ` with ${code(value)}` : ''), word: term.first('exchangeValue'), first: term.is('importDefault') }]);
}
const tables = new Map();
for (const field of parts('ExchangeField')) {
  const [name] = field.first('exchangeColumn').split('.');
  tables.set(name, [...(tables.get(name) ?? []), field]);
}
const spaced = (name) => name.replace(/([a-z])([A-Z])/g, '$1 $2').toLowerCase().replace(/^./, (first) => first.toUpperCase());
const sections = [...tables].map(([name, fields]) => {
  const added = fields.every((field) => field.is('addedColumn'));
  const filled = fields.filter((field) => !field.first('blankReason'));
  const imported = fields.map((field) => field.first('importedKind')).find(Boolean);
  const lines = [`### ${spaced(name)}`, ''];
  if (added) lines.push('This table is MEMO\'s own. It is in the JSON file only.', '');
  if (!filled.length) return [...lines, `MEMO does not export this table. ${[...new Set(fields.map((field) => field.first('blankReason')))].join(' ')}`].join('\n');
  if (imported) lines.push(`An import makes each row a ${code(imported)}, unless the row says something more exact.`, '');
  lines.push(table(['Column', 'Stated in MEMO by', 'How it is filled'], fields.map((field) => {
    const own = field.is('addedColumn') && !added ? ' (added by MEMO)' : '', blank = field.first('blankReason');
    return [code(field.first('exchangeColumn').split('.')[1]) + own, blank ? 'Nothing' : field.values('sourceFeature').map(code).join(', ') || 'Worked out',
      blank ? `Left empty. ${blank}` : field.first('derivation') ?? 'As stated.'];
  })));
  return lines.join('\n');
});
const words = table(['Column', 'In MEMO', 'Word in the file'], [...terms].flatMap(([column, list]) => list.map(({ from, word, first }) =>
  [code(column), from, first ? `${word} (an import chooses this one)` : word])));

const page = readFileSync(PAGE, 'utf8');
const [before, rest] = [page.slice(0, page.indexOf(START)), page.slice(page.indexOf(END))];
const next = `${before}${START}\n${sections.join('\n\n')}\n\n## Words for kinds and values\n\nA word can stand for several MEMO elements. An import then uses the MEMO kind that the row names, or the element marked below. Where neither says it, the import reports the word.\n\n${words}\n${rest}`;
if (process.argv.includes('--check')) {
  if (next !== page) { console.error('docs/ontology/spectra-mapping.md is out of date. Run: node scripts/generate-exchange-mapping.mjs'); process.exit(1); }
} else if (next !== page) writeFileSync(PAGE, next);
console.log(`Exchange mapping: ${tables.size} tables, ${[...terms.values()].flat().length} words.`);
