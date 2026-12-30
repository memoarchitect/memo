// ─── MEMO 1.3: each layer and discipline is a package of its own ──────────────
//
// The ontology brings them in, so no model has to change. A `syside.toml` names folders, so it gets the folders of
// the new packages.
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

function change({ projectRoot, edit }: MigrationProject): void {
    const editor = join(projectRoot, 'syside.toml');
    if (!existsSync(editor)) return;
    const before = readFileSync(editor, 'utf8');
    const text = withPackageFolders(projectRoot, before);
    if (text !== before) edit(editor, text, ['names the folders of the packages the ontology brings in']);
}

export const packageFolders: Migration = { version: '1.3.0', change };
