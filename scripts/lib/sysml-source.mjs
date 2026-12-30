// ─── The ontology source, read once for every docs generator ─────────────
//
// A lightweight reading of every package's src/**/*.sysml: each file's packages, imports and
// definitions, with each definition's kind, supertypes, relationship ends
// (source first), enumeration values and description. generate-sysml-api.mjs
// and generate-ontology-figures.mjs both read the ontology through this, so
// what the API pages say exists and what the figures check against agree.

import { featuresOf, maskSource } from './sysml-features.mjs';
import { existsSync, readFileSync, readdirSync, statSync } from 'node:fs';
import { join, relative, sep } from 'node:path';
import { fileURLToPath } from 'node:url';

export const root = fileURLToPath(new URL('../../', import.meta.url));
// The methodology is a package of its own. Its pages and figures keep their place beside the ontology's.
const methodologyRoot = join(root, 'methodologies', 'default', 'src');

export const walk = (directory) => readdirSync(directory)
  .flatMap((name) => {
    const path = join(directory, name);
    return statSync(path).isDirectory() ? walk(path) : [path];
  });

/**
 * The `src/` folders of the ontology: its own, which only brings the packages together, and one for each package
 * in `packages/`. A file has the same path in its folder as it has in the `memo::` namespace, so the folders read
 * as one tree.
 */
export const ontologyRoots = [join(root, 'src'), ...readdirSync(join(root, 'packages'))
  .filter((name) => existsSync(join(root, 'packages', name, 'memo.package.yaml'))).map((name) => join(root, 'packages', name, 'src'))];

export const posix = (path) => path.split(sep).join('/');
export const escapeCell = (value) => String(value ?? '').replaceAll('|', '\\|').replaceAll('\n', ' ');
export const anchor = (value) => value.toLowerCase().replaceAll(/[^a-z0-9]+/g, '-').replaceAll(/^-|-$/g, '');
export const fenceSource = (source) => source.replaceAll('```', '``\u200b`');
const humanize = (value) => value
  .replaceAll('_', ' ')
  .replace(/([a-z0-9])([A-Z])/g, '$1 $2')
  .toLowerCase();

const precedingComment = (source, index, currentName, declarationNames) => {
  const lines = source.slice(0, index).split('\n');
  while (lines.length && !lines.at(-1).trim()) lines.pop();
  const comments = [];
  while (lines.length && lines.at(-1).trim().startsWith('//')) {
    comments.unshift(lines.pop().trim().replace(/^\/\/\s?/, ''));
  }
  const description = comments
    .filter((line) => line && !/[─]{3,}/.test(line) && !/^[\-=]+$/.test(line))
    .join(' ')
    .replace(/\s+/g, ' ')
    .trim();
  if (!description) return '';
  if (/\bmemo[- ](?:tools|architect)\b|\b[a-z-]+\.ts\b/i.test(description)) return '';
  const namesAnotherDeclaration = [...declarationNames]
    .some((name) => name !== currentName && new RegExp(`\\b${name}\\b`).test(description));
  if (namesAnotherDeclaration || /\b(now lives|renamed from|relocated|former|compatibility|retained name)\b/i.test(description)) return '';
  // A maintenance note (what was deleted, which plan or row moved it) is not a
  // description of the element; the generated one is used instead.
  if (/\b(deleted|stood here|no longer|used to|was removed|plan [A-Z]?\d|CR-ONT-\d|R\d+-S\d+|session \d|board row|open question)\b/i.test(description)) return '';
  // A fragment (a comment continued from above) or a history note does not
  // define the element either.
  if (!/^[A-Z`]/.test(description)) return '';
  if (/\b(before this|it was|was `|moved|every usage|target is|shadowed|stays part-based)\b/i.test(description)) return '';
  if (description.length <= 280) return description;
  const shortened = description.slice(0, 277);
  const sentence = shortened.lastIndexOf('. ');
  return `${sentence > 100 ? shortened.slice(0, sentence + 1) : shortened}…`;
};

const fallbackDescription = ({ name, kind, supertype, ends = [], enumValues = [] }) => {
  const subject = humanize(name.replace(/Kind$/, ''));
  if (kind === 'enum def') return enumValues.length
    ? `Controlled values for ${subject}: ${enumValues.map((value) => `\`${value}\``).join(', ')}.`
    : `Controlled values for ${subject}.`;
  if (RELATIONSHIP_KINDS.has(kind)) return ends.length >= 2
    ? `Typed relationship from \`${ends[0]}\` to \`${ends[1]}\`.`
    : `Typed relationship for ${subject}.`;
  if (kind === 'constraint def') return `Constraint that checks ${subject}.`;
  return `${subject[0].toUpperCase()}${subject.slice(1)} definition${supertype ? ` specializing \`${supertype}\`` : ''}.`;
};

// A definition's own `doc` comment, the native place for its prose.
const docOf = (body) => {
  const match = body.match(/^\s*doc\s*\/\*([\s\S]*?)\*\//);
  if (!match) return '';
  const text = match[1].split('\n').map((line) => line.replace(/^\s*\*\s?/, '')).join(' ').replace(/\s+/g, ' ').trim();
  if (text.length <= 280) return text;
  const shortened = text.slice(0, 277);
  const sentence = shortened.lastIndexOf('. ');
  return `${sentence > 100 ? shortened.slice(0, sentence + 1) : shortened}…`;
};

const declarationBody = (source, match) => {
  const searchStart = match.index + match[0].length;
  const open = source.indexOf('{', searchStart);
  const semicolon = source.indexOf(';', searchStart);
  if (open < 0 || (semicolon >= 0 && semicolon < open)) return '';
  const syntax = maskSource(source, true);
  let depth = 0;
  for (let index = open; index < source.length; index += 1) {
    if (syntax[index] === '{') depth += 1;
    if (syntax[index] === '}') depth -= 1;
    if (depth === 0) return source.slice(open + 1, index);
  }
  return '';
};

const declarationPattern = /^\s*(abstract\s+)?(use case|part|item|action|requirement|verification|constraint|connection|interface|flow|allocation|port|attribute|viewpoint|view|metadata|enum|state|concern|occurrence|calc|analysis|case)\s+def\s+(?:<[^>\n]+>\s*)?([A-Za-z_][A-Za-z0-9_]*)([^\n{;]*)/gm;

// The kinds of definition that relate two elements: their ends are the edge.
export const RELATIONSHIP_KINDS = new Set(['connection def', 'interface def', 'flow def', 'allocation def']);

/**
 * A relationship definition's ends, source first: `end <name> [: <Type>] :>> source;`.
 * An end with no type accepts any element.
 */
const endsOf = (body) => {
  const ends = [...body.matchAll(/^\s*end\s+(?:part\s+|item\s+|port\s+|occurrence\s+)?([A-Za-z_][A-Za-z0-9_]*)\s*(?::\s*([A-Za-z_][A-Za-z0-9_:]*))?([^;]*);/gm)]
    .map(([, name, type, rest]) => ({ name, type: type ? type.split('::').at(-1) : '', role: /:>>\s*source\b/.test(rest) ? 'source' : /:>>\s*target\b/.test(rest) ? 'target' : '' }));
  const order = { source: 0, '': 1, target: 2 };
  return ends.sort((left, right) => order[left.role] - order[right.role]);
};
const packagePattern = /^\s*package\s+([A-Za-z_][A-Za-z0-9_]*)\s*\{/gm;
const importPattern = /^\s*(public|private)?\s*import\s+([^;]+);/gm;

// The FMA classes (extensions/anatomy*/src/fma) are generated and number more than 100,000: they are described, not listed.
const extensionSources = readdirSync(join(root, 'extensions')).map((name) => join(root, 'extensions', name, 'src')).filter(existsSync).flatMap(walk)
  .filter((path) => !/\/anatomy\w*\/src\/fma\//.test(posix(path)));
const sourceFiles = [...ontologyRoots.flatMap(walk), ...walk(methodologyRoot), ...extensionSources]
  .filter((path) => path.endsWith('.sysml'))
  .sort();

const clinicalRoot = join(root, 'extensions', 'clinical', 'src');

export const records = sourceFiles.map((path) => {
  const source = readFileSync(path, 'utf8');
  const sourcePath = posix(relative(root, path));
  // The clinical package adds types to folders of the ontology's own tree, such as `architecture/operational/`.
  const ontologyRoot = [...ontologyRoots, clinicalRoot].find((folder) => path.startsWith(folder + sep));
  const inTree = ontologyRoot && (ontologyRoot !== clinicalRoot || /^(?:architecture|rules|viewpoints)$/.test(relative(ontologyRoot, path).split(sep)[0]));
  const isExtension = !inTree && sourcePath.startsWith('extensions/');
  const isMethodology = sourcePath.startsWith('methodologies/');
  const relativeSource = isExtension ? sourcePath : isMethodology ? `methodology/${posix(relative(methodologyRoot, path))}` : posix(relative(ontologyRoot, path));
  const outputPath = relativeSource.replace(/\.sysml$/, '.md');
  const directoryParts = relativeSource.split('/').slice(0, -1);
  const publicNamespace = isExtension ? [...source.matchAll(packagePattern)][0]?.[1] : !directoryParts.length && !isMethodology
    ? 'memo'
    : isMethodology ? ['memo_methodology', ...directoryParts.slice(1)].join('::')
    : ['memo', ...directoryParts].join('::');
  const packages = [...source.matchAll(packagePattern)].map((match) => match[1]);
  const imports = [...source.matchAll(importPattern)].map((match) => ({
    visibility: match[1] || 'private',
    target: match[2].trim(),
  }));
  const declarationMatches = [...source.matchAll(declarationPattern)];
  const declarationNames = new Set(declarationMatches.map((match) => match[3]));
  const declarations = declarationMatches.map((match) => {
    const suffix = match[4].trim();
    const shortName = match[0].match(/\bdef\s+<([^>]+)>/)?.[1];
    // Every supertype the declaration names after `:>` or `specializes`.
    const written = (suffix.match(/(?::>|specializes)\s+([^{;]+)/)?.[1] ?? '')
      .split(',').map((name) => name.trim().split(/\s+/)[0]).filter(Boolean);
    const supertype = written[0] ?? '';
    const supertypes = written.map((name) => name.split('::').at(-1));
    const body = declarationBody(source, match);
    const relationEnds = endsOf(body);
    const ends = relationEnds.map((end) => end.type || 'any element');
    // Typed reference features (`ref name : Type`), which figures may draw.
    // Typed reference features (`ref name : Type`), and untyped ones (`ref name[1];`), which accept anything.
    const refs = [...body.matchAll(/^\s*ref\s+([A-Za-z_][A-Za-z0-9_]*)\s*(?::\s*([A-Za-z_][A-Za-z0-9_:]*)|\[[^\]]*\]\s*;|;)/gm)]
      .map(([, name, type]) => ({ name, type: type ? type.split('::').at(-1) : undefined }));
    const enumBody = body.replace(/\/\/[^\n]*|\/\*[\s\S]*?\*\//g, '');
    const enumValues = [...enumBody.matchAll(/\benum\s+(?:'([^']+)'|([A-Za-z_][A-Za-z0-9_]*))\s*;/g)]
      .map((value) => value[1] ?? value[2]);
    const declaration = {
      abstract: Boolean(match[1]),
      kind: `${match[2]} def`,
      name: match[3],
      shortName,
      suffix,
      supertype,
      supertypes,
      parentNames: written,
      features: featuresOf(body),
      ends,
      relationEnds,
      refs,
      enumValues,
      signature: `${match[1] ?? ''}${match[2]} def ${shortName ? `<${shortName}> ` : ''}${match[3]}${suffix ? ` ${suffix}` : ''}`.trim(),
    };
    declaration.description = docOf(body)
      || precedingComment(source, match.index, declaration.name, declarationNames)
      || fallbackDescription(declaration);
    return declaration;
  });
  return {
    path,
    source,
    sourcePath,
    relativeSource,
    outputPath,
    publicNamespace,
    packages,
    imports,
    declarations,
  };
});

export const declarationRecords = records.flatMap((record) =>
  record.declarations.map((declaration) => ({ ...declaration, record })),
);

/** Supertypes declared by vendored external libraries (for `conformsTo` checks without registering them as MEMO kinds). */
const externalSupertypes = new Map();
const externalAadlDir = join(root, 'packages', 'implementation', 'externals', 'sysmlv2-aadl', 'aadl.library');
if (existsSync(externalAadlDir)) {
  for (const name of readdirSync(externalAadlDir).filter((f) => f.endsWith('.sysml'))) {
    const src = readFileSync(join(externalAadlDir, name), 'utf8');
    const re = /^\s*(?:abstract\s+)?(?:part|port|item|connection|allocation|interface|flow|attribute|action|state|occurrence)\s+def\s+([A-Za-z_][A-Za-z0-9_]*)\s*(?::>|specializes)\s*([^{;]+)/gm;
    let m;
    while ((m = re.exec(src)) !== null) {
      const supers = m[2].split(',').map((s) => s.trim().split('::').pop()).filter(Boolean);
      externalSupertypes.set(m[1], [...(externalSupertypes.get(m[1]) ?? []), ...supers]);
    }
  }
}

/** Every supertype of a definition, transitively, by name. */
export const byName = new Map(declarationRecords.map((declaration) => [declaration.name, declaration]));
export const conformsTo = (name, superName) => {
  const seen = new Set();
  const visit = (current) => {
    if (current === superName) return true;
    if (seen.has(current)) return false;
    seen.add(current);
    const parents = [...(byName.get(current)?.supertypes ?? []), ...(externalSupertypes.get(current) ?? [])];
    return parents.some(visit);
  };
  return visit(name);
};
