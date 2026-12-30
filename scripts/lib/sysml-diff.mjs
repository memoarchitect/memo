// What changed between two versions of a package's SysML, as far as text shows it.
import { packagesOf, publicNames } from './public-names.mjs';

/** SysML without comments and `doc` texts; strings are kept, because a label or a query is content. */
export const codeOf = (text) => text
    .replace(/"(?:[^"\\]|\\.)*"|\/\*[\s\S]*?\*\/|\/\/[^\n]*/g, part => part[0] === '"' ? part : ' ')
    .replace(/\s+/g, ' ').trim();

/** Every definition of the files by name, with what it specializes, its member names and, for a rule, its severity. */
export function definitions(files) {
    const found = new Map();
    for (const text of files) {
        const code = codeOf(text).replace(/"(?:[^"\\]|\\.)*"/g, '""');
        const pkg = /^(?:standard |library )*package ([\w']+)/.exec(code)?.[1] ?? '';
        for (const match of code.matchAll(/\bdef (?:<[^>]+> )?([A-Za-z_]\w*)([^;{]*)([;{])/g)) {
            const definition = { name: match[1], pkg, members: new Map(), severity: undefined,
                general: (/(?::>|\bspecializes) ([^:{[]*(?:::[^:{[]*)*)/.exec(match[2])?.[1] ?? '').split(',').map(name => name.trim().split('::').at(-1)).filter(name => /^\w+$/.test(name)) };
            if (match[3] === '{') {
                let depth = 1;
                let statement = '';
                const body = match.index + match[0].length;
                const read = () => {
                    const member = /^(?:(?:public|private|protected|abstract|readonly|derived|in|out|inout|end|ref|constant) )*(?:(?:use case|attribute|part|item|port|action|state|connection|interface|enum|calc|constraint|requirement|occurrence|flow|allocation) )?(?:<[^>]+> )?('[^']+'|[A-Za-z_]\w*) ?(?=[:;[={]|$)(.*)$/.exec(statement.trim());
                    if (member) definition.members.set(member[1], /\[1(?:\.\.\*)?\]/.test(member[2]));
                    const severity = /\bseverity = [\w:]*?(\w+)$/.exec(statement.trim());
                    if (severity) definition.severity = severity[1];
                    statement = '';
                };
                for (let i = body; i < code.length && depth > 0; i += 1) {
                    const c = code[i];
                    if (c === '{') { if (depth === 1) read(); depth += 1; } else if (c === '}') { depth -= 1; if (depth <= 1) statement = ''; } else if (depth === 1) { if (c === ';') read(); else statement += c; }
                }
            }
            found.set(definition.name, definition);
        }
    }
    return found;
}

const RANK = ['info', 'warning', 'error'];

/** A table MEMO Tools reads. No model names an entry of it. */
const TABLES = new Set(['memo_core_relationships_workspace_membership']);

/**
 * The level a change needs and why. `available` holds the texts of the packages this one brings in: what moved
 * there is still there for a model, as long as every SysML package gives the names it gave and a definition has
 * its members and general types, its own or inherited.
 */
export function compareSysml(before, after, available = []) {
    const reasons = { major: [], minor: [], patch: [] };
    const [was, is, brought] = [definitions(before), definitions(after), definitions(available)];
    const find = (name) => is.get(name) ?? brought.get(name);
    /** A definition's members and general types, with those it inherits. */
    const whole = (definition, seen = new Set(), members = new Map()) => {
        for (const [member, required] of definition.members) if (!members.has(member)) members.set(member, required);
        for (const name of definition.general) if (!seen.has(name)) {
            seen.add(name);
            const general = find(name);
            if (general) whole(general, seen, members);
        }
        return { members, general: seen };
    };
    const given = publicNames(packagesOf([...after, ...available]));
    const gone = new Set();
    for (const [pkg, names] of publicNames(packagesOf(before))) {
        if (TABLES.has(pkg)) continue;
        const now = given.get(pkg);
        if (!now) { reasons.major.push(`the package ${pkg} is gone`); for (const name of names) gone.add(name); continue; }
        for (const name of names) if (!now.has(name)) { reasons.major.push(`${pkg}::${name} is gone`); gone.add(name); }
    }
    for (const [name, old] of was) {
        const now = find(name);
        if (!now) { if (!gone.has(name)) reasons.major.push(`${name} is gone`); continue; }
        const { members, general } = whole(now);
        for (const [member] of old.members) if (!members.has(member)) reasons.major.push(`${name}.${member} is gone`);
        for (const type of old.general) if (!general.has(type)) reasons.major.push(`${name} is no longer a ${type}`);
        for (const [member, required] of now.members) {
            if (!old.members.has(member)) reasons.minor.push(`${name}.${member} is new`);
            else if (required && !old.members.get(member)) reasons.major.push(`${name}.${member} is now required`);
        }
        if (old.severity !== now.severity && RANK.indexOf(now.severity) > RANK.indexOf(old.severity)) reasons.major.push(`${name} is now ${now.severity}`);
    }
    for (const name of is.keys()) if (!was.has(name)) reasons.minor.push(`${name} is new`);
    const code = (files) => files.map(codeOf).sort().join('\n');
    if (reasons.major.length + reasons.minor.length === 0) {
        if (code(before) !== code(after)) reasons.minor.push('the model text changed');
        else if ([...before].sort().join('\n') !== [...after].sort().join('\n')) reasons.patch.push('comments changed');
    }
    return reasons;
}
