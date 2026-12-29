// Write the anatomy extension's SysML from its FMA index.
//
//     node extensions/anatomy/scripts/generate-fma.mjs
//
// The index (`data/fma-index.json.gz`) is the source and is in git; the SysML is 18 MB of generated text and is
// not. `pnpm install` and `npm publish` run this through the package's `prepare` script, so a checkout and the
// published package both hold it.
//
// EVERY class of the index is declared, so any structure FMA names can be used by name or by its FMA id. The
// organs, body parts, organ systems, arteries, veins and nerves are declared with the relations FMA states for
// them, and so is every part of one, all the way down. The rest (cells, tissues, development, boundaries) are
// declared without relations: with those in as well, SysML Toolkit 0.14 aborts on the library.
//
// Output is one package per home file under a facade: the facade publicly imports them and each privately imports
// the facade, so a stomach in one file names an artery in another and a model imports one name.
//
// `memo:reference-library` in the first line tells MEMO Tools that a model uses a few classes of a very large
// library: it loads the ones the model reaches (packages/tools/src/model/reference-library.ts). It relies on the
// layout written here: a declaration starts at four spaces and ends at `;` or at a line holding `    }`.
import { mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { gunzipSync } from 'node:zlib';

const PACKAGE = 'memo_extension_anatomy_fma';
/** The classes declared with their relations, with every class below them and every part of those. */
const WITH_RELATIONS = ['OrganSystem', 'CardinalBodyPart', 'Organ', 'Artery', 'Vein', 'Nerve'];

const root = dirname(dirname(fileURLToPath(import.meta.url)));
const index = JSON.parse(gunzipSync(readFileSync(join(root, 'data', 'fma-index.json.gz'))).toString('utf8'));
/** @type {Record<string, [string, string | null, string, string | null, [string, string][]]>} name, parent, home, definition, relations */
const classes = index.classes;
const { relations, source } = index;
const ids = Object.keys(classes);

const children = new Map();
for (const id of ids) {
    const parent = classes[id][1];
    if (parent) children.set(parent, [...(children.get(parent) ?? []), id]);
}
const idOf = new Map(ids.map(id => [classes[id][0], id]));

const detailed = new Set();
const queue = WITH_RELATIONS.map(name => {
    if (!idOf.has(name)) throw new Error(`The index has no class ${name}`);
    return idOf.get(name);
});
const below = new Set();
while (queue.length) {
    const id = queue.pop();
    if (below.has(id)) continue;
    below.add(id);
    queue.push(...(children.get(id) ?? []));
}
queue.push(...below);
while (queue.length) {
    const id = queue.pop();
    if (detailed.has(id)) continue;
    detailed.add(id);
    for (const [relation, target] of classes[id][4]) if (relations[relation]?.composite) queue.push(target);
}

// Names a feature may not have. Only a composite feature is named after its class alone, in camel case.
const KEYWORDS = new Set(['end', 'part', 'port', 'state', 'item', 'view', 'case', 'use', 'first', 'then', 'ref', 'in', 'out', 'all', 'do', 'if', 'or', 'and', 'not', 'action', 'flow', 'language', 'event', 'individual', 'occurrence', 'return', 'member', 'connection', 'interface']);
const camel = name => name.charAt(0).toLowerCase() + name.slice(1);

/** A class's own features, named and resolved against what it inherits. */
const owned = new Map();
const visible = new Map();
function featuresOf(id) {
    if (visible.has(id)) return visible.get(id);
    const parent = classes[id][1];
    const inherited = new Map(parent && id !== index.root ? featuresOf(parent) : []);
    const mine = [];
    if (detailed.has(id)) {
        const own = classes[id][4].filter(([relation]) => relations[relation]);
        const baseName = ([relation, target]) => {
            const { composite, prefix } = relations[relation];
            const name = composite ? camel(classes[target][0]) : prefix + classes[target][0];
            return KEYWORDS.has(name) ? `${name}_` : name;
        };
        const counts = new Map();
        for (const rel of own) counts.set(baseName(rel), (counts.get(baseName(rel)) ?? 0) + 1);
        const taken = new Set();
        for (const rel of own) {
            const [relation, target] = rel;
            const kind = relations[relation].composite ? 'part' : 'ref part';
            let name = baseName(rel);
            if (counts.get(name) > 1) name = `${name}As${relations[relation].suffix}`;
            const prior = inherited.get(name);
            if (prior && prior.relation === relation && prior.target === target) continue;
            let redefines = false;
            if (prior) {
                if (prior.kind === kind) redefines = true;
                else name = `${name}As${relations[relation].suffix}`;
            }
            if (taken.has(name)) continue;
            taken.add(name);
            mine.push({ name, kind, redefines, target, relation });
        }
    }
    owned.set(id, mine);
    for (const feature of mine) inherited.set(feature.name, feature);
    visible.set(id, inherited);
    return inherited;
}
for (const id of ids) featuresOf(id);

const docText = text => text.replaceAll('*/', '* /').replace(/\s+/g, ' ').trim();
const header = [
    '// memo:reference-library',
    `// GENERATED by extensions/anatomy/scripts/generate-fma.mjs from the ${source.title} ${source.version},`,
    `// ${source.publisher}, ${source.iri}, ${source.licence}.`,
    `// ${source.modification} Do not edit.`,
];
const homes = Map.groupBy(ids, id => classes[id][2]);
const names = [...homes.keys()].sort();
const files = new Map([[`${PACKAGE}.sysml`, [
    ...header,
    '//',
    '// Human anatomy: every class of the FMA, named in CamelCase with its FMA id as the short name (`<fma7148> Stomach`).',
    `package ${PACKAGE} {`,
    ...names.map(home => `    public import ${PACKAGE}_${home}::*;`),
    '}',
]]]);
for (const home of names) {
    const members = homes.get(home).sort((a, b) => (classes[a][0] < classes[b][0] ? -1 : 1));
    const lines = [...header, `package ${PACKAGE}_${home} {`, `    private import ${PACKAGE}::*;`];
    if (members.includes(index.root)) lines.push('    private import memo_extension_anatomy_vocabulary::*;');
    for (const id of members) {
        const [name, parent, , definition] = classes[id];
        const body = definition ? [`        doc /* ${docText(definition)} */`] : [];
        for (const f of owned.get(id)) {
            body.push(`        ${f.kind} ${f.redefines ? ':>> ' : ''}${f.name} : ${classes[f.target][0]}[1..*] :> ${relations[f.relation].feature};`);
        }
        const declaration = `    part def <${id}> ${name} :> ${id === index.root ? 'AnatomyEntity' : classes[parent][0]}`;
        lines.push(...(body.length ? [`${declaration} {`, ...body, '    }'] : [`${declaration};`]));
    }
    files.set(`${PACKAGE}_${home}.sysml`, [...lines, '}']);
}

const directory = join(root, 'src', 'fma');
mkdirSync(directory, { recursive: true });
for (const file of readdirSync(directory)) if (file.endsWith('.sysml') && !files.has(file)) rmSync(join(directory, file));
for (const [name, lines] of files) writeFileSync(join(directory, name), `${lines.join('\n')}\n`);
console.log(`anatomy: ${ids.length} FMA classes, ${detailed.size} with their relations, in ${files.size} files`);
