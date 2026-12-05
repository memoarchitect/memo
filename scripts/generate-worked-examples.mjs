import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { join } from 'node:path';
import { root } from './lib/sysml-source.mjs';
import { maskSource } from './lib/sysml-features.mjs';
import { WORKED_EXAMPLES } from './worked-examples.mjs';
const output = join(root, 'docs/_snippets/examples');
mkdirSync(output, { recursive: true });
for (const example of WORKED_EXAMPLES) {
  const source = readFileSync(join(root, example.source), 'utf8'), syntax = maskSource(source, true);
  const excerpt = (name) => {
    const pattern = new RegExp(`^[ \\t]*(?:(?:in|out|inout)\\s+)?(?:part|action|verification|requirement|item|interface|flow|port|attribute|allocation)\\s+${name}\\b`, 'm');
    const match = pattern.exec(source);
    if (!match) throw new Error(`${example.slug}: missing usage ${name}`);
    let depth = 0, opened = false, end = match.index;
    for (; end < syntax.length; end++) {
      if (syntax[end] === '{') { opened = true; depth++; }
      if (syntax[end] === '}') { depth--; if (opened && depth === 0) { end++; break; } }
      if (syntax[end] === ';' && !opened) { end++; break; }
    }
    const lines = source.slice(match.index, end).split('\n'), indent = lines[0].match(/^\s*/)[0].length;
    return lines.map((line) => line.slice(Math.min(indent, line.match(/^\s*/)[0].length))).join('\n');
  };
  for (const node of example.nodes) {
    const text = excerpt(node.name);
    if (!new RegExp(`:\\s*${node.as ?? node.type}\\b`).test(text)) throw new Error(`${example.slug}: ${node.name} is not ${node.type}`);
  }
  const escaped = (value) => value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  for (const edge of example.edges) {
    const from = escaped(edge.from), to = escaped(edge.to);
    let pattern;
    if (edge.rel) pattern = `:\\s*${edge.rel}\\b[\\s\\S]*?(?:connect|allocate)\\s+${from}\\s+to\\s+${to}\\b`;
    else if (edge.native === 'perform') pattern = `\\bperform\\s+${to}\\b`;
    else if (edge.native === 'subject') pattern = `\\bsubject\\b[\\s\\S]*?${to}\\b`;
    else if (edge.native === 'flow') pattern = `\\bflow\\b[^;]*?from[^;]*?\\b${from}\\b[^;]*?to[^;]*?\\b${to}\\b`;
    else if (edge.native === 'satisfy') pattern = `\\bsatisfy\\s+${from}\\s+by\\s+${to}\\b`;
    else pattern = `\\b${edge.native === '#refinement' ? 'dependency' : edge.native}\\s+${from}\\s+to\\s+${to}\\b`;
    const scope = ['perform','subject'].includes(edge.native) ? excerpt(edge.from) : maskSource(source);
    if (!new RegExp(pattern).test(scope)) throw new Error(`${example.slug}: source no longer contains ${edge.from} → ${edge.to} (${edge.rel ?? edge.native})`);
  }
  // Include connecting statements as well as the selected records.
  const links = source.split('\n').filter((line) => /^\s*(?:#refinement|allocate |allocation |connection |satisfy |dependency |flow )/.test(line) && /;\s*$/.test(line));
  writeFileSync(join(output, `${example.slug}.sysml`), example.selected.map(excerpt).join('\n\n') + '\n\n' + links.map((line) => line.trim()).join('\n') + '\n');
}
console.log(`Updated ${WORKED_EXAMPLES.length} source-checked worked-example excerpts.`);
