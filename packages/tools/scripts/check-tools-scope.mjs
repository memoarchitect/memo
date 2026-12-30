#!/usr/bin/env node
// ─── Tools scope check ───────────────────────────────────────────────────────
//
// MEMO Tools compiles and validates. What lists, draws, writes or exports a
// model is Architect's. This fails the build when tools grows past that:
//
//   modules   every module with code in it is used by the `memo` command. One
//             that is not has no part in validation, so it belongs in Architect.
//   exports   every name the package offers is in tools-scope.json.
//   settings  every project setting (`MEMOConfig`) is in tools-scope.json.
//
// The last two catch a small addition to a module `memo` does use. Listing a
// new name is a visible line in the pull request, where a reviewer can ask which
// rule needs it.
//
// `unusedModules` in tools-scope.json are the ones that were here before the
// check. The list only shrinks: `--update` never adds to it.
//
//   node scripts/check-tools-scope.mjs [--update]
// ─────────────────────────────────────────────────────────────────────────────

import { readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import ts from 'typescript';

const toolsRoot = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const srcRoot = join(toolsRoot, 'src');
const listFile = join(toolsRoot, 'scripts/tools-scope.json');
const ENTRY = 'bin/memo.ts';
const SURFACES = { '.': 'index.ts', './browser': 'browser/index.ts' };
/** Barrels hold no code of their own, test support is not shipped as an API, and an ontology version brings its migration. */
const NOT_MODULES = /(^|\/)index\.ts$|^testing\/|^migrations\/|(^|\/)__tests__\/|\.test\.ts$/;

const config = ts.parseJsonConfigFileContent(
    ts.readConfigFile(join(toolsRoot, 'tsconfig.json'), ts.sys.readFile).config, ts.sys, toolsRoot);
const program = ts.createProgram(config.fileNames, config.options);
const checker = program.getTypeChecker();
const nameOf = file => relative(srcRoot, file.fileName).replaceAll('\\', '/');
const sources = new Map(program.getSourceFiles()
    .filter(file => !file.isDeclarationFile && !nameOf(file).startsWith('..'))
    .map(file => [nameOf(file), file]));

const resolved = symbol => (symbol.flags & ts.SymbolFlags.Alias ? checker.getAliasedSymbol(symbol) : symbol);
const isValue = symbol => Boolean(resolved(symbol).flags & ts.SymbolFlags.Value);
const exportsOf = file => {
    const symbol = checker.getSymbolAtLocation(file);
    return symbol ? checker.getExportsOfModule(symbol) : [];
};

/** The modules whose code this one runs. A name is followed to where it is declared, so a barrel hides nothing. */
function usedBy(file) {
    const used = new Set();
    const declaring = symbol => {
        for (const declaration of resolved(symbol).declarations ?? []) used.add(nameOf(declaration.getSourceFile()));
    };
    const wholeModule = specifier => {
        const symbol = checker.getSymbolAtLocation(specifier);
        if (!symbol) return;
        for (const declaration of symbol.declarations ?? []) used.add(nameOf(declaration.getSourceFile()));
        for (const exported of checker.getExportsOfModule(symbol)) if (isValue(exported)) declaring(exported);
    };
    const visit = node => {
        if (ts.isImportDeclaration(node)) {
            const clause = node.importClause;
            if (!clause) wholeModule(node.moduleSpecifier);
            else if (!clause.isTypeOnly) {
                if (clause.name) declaring(checker.getSymbolAtLocation(clause.name));
                if (clause.namedBindings && ts.isNamespaceImport(clause.namedBindings)) wholeModule(node.moduleSpecifier);
                else for (const name of clause.namedBindings?.elements ?? []) {
                    const symbol = checker.getSymbolAtLocation(name.name);
                    if (!name.isTypeOnly && symbol && isValue(symbol)) declaring(symbol);
                }
            }
        } else if (ts.isCallExpression(node) && node.expression.kind === ts.SyntaxKind.ImportKeyword) {
            // `const { name } = await import('…')` uses that name; any other form may use all of it.
            const holder = ts.isAwaitExpression(node.parent) ? node.parent.parent : undefined;
            if (holder && ts.isVariableDeclaration(holder) && ts.isObjectBindingPattern(holder.name)) {
                const module = checker.getSymbolAtLocation(node.arguments[0]);
                const offered = module ? checker.getExportsOfModule(module) : [];
                for (const element of holder.name.elements) {
                    const symbol = offered.find(candidate => candidate.name === (element.propertyName ?? element.name).getText());
                    if (symbol) declaring(symbol);
                }
            } else wholeModule(node.arguments[0]);
        }
        ts.forEachChild(node, visit);
    };
    visit(file);
    return used;
}

const used = new Set();
for (const queue = [ENTRY]; queue.length > 0;) {
    const name = queue.pop();
    if (used.has(name) || !sources.has(name)) continue;
    used.add(name);
    // A barrel is only passed through: what is taken from it was followed to its own module.
    if (!/(^|\/)index\.ts$/.test(name)) queue.push(...usedBy(sources.get(name)));
}

const unused = [...sources.keys()]
    .filter(name => !NOT_MODULES.test(name) && !used.has(name) && exportsOf(sources.get(name)).some(isValue)).sort();
const exported = Object.fromEntries(Object.entries(SURFACES).map(([surface, file]) =>
    [surface, exportsOf(sources.get(file)).map(symbol => symbol.name).sort()]));
const settingsType = exportsOf(sources.get('model/config.ts')).find(symbol => symbol.name === 'MEMOConfig');
const settings = checker.getDeclaredTypeOfSymbol(settingsType).getProperties().map(symbol => symbol.name).sort();

const listed = JSON.parse(readFileSync(listFile, 'utf8'));
if (process.argv.includes('--update')) {
    const unusedModules = listed.unusedModules.filter(name => unused.includes(name));
    writeFileSync(listFile, `${JSON.stringify({ unusedModules, settings, exports: exported }, null, 2)}\n`);
    Object.assign(listed, { unusedModules, settings, exports: exported });
}

const problems = [];
const compare = (now, before, added, gone) => {
    for (const name of now) if (!before.includes(name)) problems.push(added(name));
    for (const name of before) if (!now.includes(name)) problems.push(gone(name));
};
const update = 'run `pnpm check:scope --update`';
compare(unused, listed.unusedModules,
    name => `src/${name} is not used by the \`memo\` command. Tools only compiles and validates: put this in memo-architect (src/engine).`,
    name => `src/${name} is listed as unused, and is now used or gone: ${update}.`);
compare(settings, listed.settings,
    name => `The setting \`${name}\` is new. If a rule or the compiler reads it, list it (${update}). If not, Architect reads its own settings.`,
    name => `The setting \`${name}\` is listed and gone: ${update}.`);
for (const [surface, names] of Object.entries(exported)) {
    compare(names, listed.exports[surface] ?? [],
        name => `\`${name}\` is a new export of "${surface}". If validation needs it, list it (${update}). If not, it belongs in memo-architect.`,
        name => `\`${name}\` is listed as an export of "${surface}" and gone: ${update}.`);
}

if (problems.length > 0) {
    console.error(`✖ tools scope: ${problems.length} problem(s)\n`);
    for (const problem of problems) console.error(`  ${problem}`);
    process.exit(1);
}
console.log(`✔ tools scope: no new unused module, export or setting (${unused.length} unused modules still listed).`);
