// The names a set of SysML packages gives to a model, by text: `package::name` for every member, and for what a
// package passes on with a public import.
import { codeOf } from './sysml-diff.mjs';

const MEMBER = /^(?:(?:public|abstract|variation|ref|in|out|inout|readonly|derived|standard|library|individual) )*(package|alias|(?:use case|enum|attribute|part|item|port|action|state|connection|interface|calc|constraint|requirement|occurrence|flow|allocation|metadata|concern|view|viewpoint|rendering|case|analysis|verification|use case)(?: def)?) (?:<('[^']+'|\w+)> ?)?('[^']+'|[A-Za-z_]\w*)?/;

/** Each package's own names and what it imports publicly, from the texts of the files. */
export function packagesOf(texts) {
    const packages = new Map();
    const read = (code, start, qualified) => {
        const found = { names: new Set(), imports: [] };
        packages.set(qualified, found);
        let depth = 0;
        let statement = '';
        let i = start;
        for (; i < code.length; i += 1) {
            const c = code[i];
            if (c === '}' && depth === 0) break;
            if (depth === 0 && (c === '{' || c === ';')) {
                const text = statement.trim();
                statement = '';
                const imported = /^public import (?:all )?([\w:']+?)(::\*\*|::\*)?$/.exec(text);
                if (imported) found.imports.push({ target: imported[1], all: Boolean(imported[2]) });
                const member = /^(?:private|#|@)/.test(text) ? undefined : MEMBER.exec(text);
                for (const name of member ? [member[2], member[3]] : []) if (name && name !== 'def' && name !== 'redefines') found.names.add(name.replace(/^'|'$/g, ''));
                if (c === '{') {
                    if (member?.[1] === 'package') { i = read(code, i + 1, `${qualified}::${member[3]}`); continue; }
                    depth = 1;
                }
            } else if (depth > 0) {
                if (c === '{') depth += 1; else if (c === '}') depth -= 1;
            } else statement += c;
        }
        return i;
    };
    for (const text of texts) {
        // Strings are emptied, so that a brace in one is not taken for the end of a body.
        const code = codeOf(text).replace(/"(?:[^"\\]|\\.)*"/g, '""');
        let end = 0; // Of the package read last: one inside it has been read with it.
        for (const match of code.matchAll(/(?:^|[;}] ?)(?:standard |library )*package ([\w']+) ?\{/g)) {
            if (match.index >= end) end = read(code, match.index + match[0].length, match[1]);
        }
    }
    return packages;
}

/** Every name a package gives, its own and what it passes on. */
export function publicNames(packages) {
    const resolve = (target, from) => {
        for (let scope = from.split('::'); ; scope = scope.slice(0, -1)) {
            const name = [...scope, target].join('::');
            if (packages.has(name)) return name;
            if (scope.length === 0) return undefined;
        }
    };
    const given = new Map([...packages].map(([name, { names }]) => [name, new Set(names)]));
    for (let grew = true; grew;) {
        grew = false;
        for (const [name, { imports }] of packages) {
            const own = given.get(name);
            const before = own.size;
            for (const { target, all } of imports) {
                if (all) for (const each of given.get(resolve(target, name)) ?? []) own.add(each);
                else own.add(target.split('::').at(-1));
            }
            if (own.size > before) grew = true;
        }
    }
    return given;
}
