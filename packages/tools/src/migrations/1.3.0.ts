// ─── MEMO 1.3: each layer and discipline is a package of its own ──────────────
//
// The ontology brings them in, so no model has to change. A `syside.toml` names folders, so it gets the folders of
// the new packages.
//
// The AADL library moved from the logical layer to the implementation layer, so a logical port no longer has AADL's
// attributes for data rate, latency and source. A port that sets one names `AADL::Feature` itself.
// ─────────────────────────────────────────────────────────────────────────────

import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { ontologyPackages } from '../model/installed-packages.js';
import type { Migration, MigrationProject } from './migration.js';

/** A `syside.toml` that names the ontology's folder, with the folders of the installed packages it brings in. */
function withPackageFolders(projectRoot: string, text: string): string {
    return text.replace(/^([ \t]*)(["'])((?:\.\/)?node_modules\/)@memoarchitect\/ontology\/src\/?\2,?[^\n]*$/m, (line, indent: string, quote: string, modules: string) => {
        const missing = [...ontologyPackages()].flatMap(name => ['src', 'externals'].map(folder => `${name}/${folder}`))
            .filter(folder => existsSync(join(projectRoot, 'node_modules', folder)) && !text.includes(`node_modules/${folder}`));
        if (missing.length === 0) return line;
        const first = /["'],/.test(line) ? line : line.replace(/(["'])(\s*(?:#.*)?)$/, '$1,$2');
        return [first, ...missing.map(folder => `${indent}${quote}${modules}${folder}${quote},`)].join('\n');
    });
}

const AADL_ATTRIBUTE = /(?::>>|\bredefines\b)\s*(?:[\w']+::)*(?:Actual_Latency|Data_Rate|Device_Register_Address|Latency|Source_Name|Source_Text|Transmission_Type)\b/;
/** Comments and strings blanked, so that a place in the result is the same place in the text. */
const maskOf = (text: string): string => text.replace(/\/\*[\s\S]*?\*\/|\/\/[^\n]*|"(?:[^"\\]|\\.)*"/g, part => part.replace(/[^\n]/g, ' '));

interface Port { file: string; name: string; isDefinition: boolean; types: string[]; body: string; headEnd: number }

/** The ports a file declares with a body or a type: what each specializes, and where its list of types ends. */
function portsIn(file: string, text: string): Port[] {
    const masked = maskOf(text);
    return [...masked.matchAll(/\bport\s+(def\s+)?([^:;{}=]*?)\s*(?::>|:|\bspecializes\b|\bdefined by\b)\s*((?:~?[\w:']+)(?:\s*,\s*~?[\w:']+)*)/g)].map(match => {
        const headEnd = match.index + match[0].length;
        let end = headEnd;
        const open = /^[^;{}]*\{/.exec(masked.slice(headEnd));
        if (open) {
            end += open[0].length;
            for (let depth = 1; end < masked.length && depth > 0; end++) depth += masked[end] === '{' ? 1 : masked[end] === '}' ? -1 : 0;
        }
        return {
            file, headEnd, name: match[2].trim().split(/\s+/).at(-1) ?? '', isDefinition: Boolean(match[1]),
            types: match[3].split(/\s*,\s*/), body: masked.slice(headEnd, end),
        };
    });
}

/** Name `AADL::Feature` on the logical ports that set its attributes, or on the port definition they come from. */
function nameAadl({ texts, edit }: MigrationProject): void {
    const ports = [...texts].flatMap(([file, text]) => portsIn(file, text));
    const simple = (type: string) => type.replace(/^~/, '').split('::').at(-1)!;
    const isLogical = (port: Port) => port.types.some(type => simple(type) === 'LogicalPort');
    const definitions = new Map(ports.filter(port => port.isDefinition).map(port => [port.name, port]));
    const origin = (port: Port, seen = new Set<Port>()): Port | undefined => {
        if (seen.has(port) || port.types.some(type => simple(type) === 'Feature')) return undefined;
        if (isLogical(port)) return port;
        seen.add(port);
        for (const type of port.types) {
            const definition = definitions.get(simple(type));
            const found = definition && origin(definition, seen);
            if (found) return found;
        }
        return undefined;
    };
    const changed = new Set(ports.filter(port => AADL_ATTRIBUTE.test(port.body)).map(port => origin(port)).filter(port => port !== undefined));
    for (const file of new Set([...changed].map(port => port.file))) {
        let text = texts.get(file)!;
        const here = [...changed].filter(port => port.file === file).sort((a, b) => b.headEnd - a.headEnd);
        for (const port of here) {
            const conjugated = port.types.some(type => type.startsWith('~')) ? '~' : '';
            text = `${text.slice(0, port.headEnd)}, ${conjugated}AADL::Feature${text.slice(port.headEnd)}`;
        }
        edit(file, text, here.reverse().map(port => `${port.name} names AADL::Feature, because it sets an AADL attribute`));
    }
}

function change(project: MigrationProject): void {
    const { projectRoot, edit } = project;
    nameAadl(project);
    const editor = join(projectRoot, 'syside.toml');
    if (!existsSync(editor)) return;
    const before = readFileSync(editor, 'utf8');
    const text = withPackageFolders(projectRoot, before);
    if (text !== before) edit(editor, text, ['names the folders of the packages the ontology brings in']);
}

export const packageFolders: Migration = { version: '1.3.0', change };
