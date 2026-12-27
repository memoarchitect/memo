// ─── Architect's commands, run as `memo` ─────────────────────────────────────
//
// MEMO Tools does not depend on MEMO Architect. Where a person installed both
// side by side, `memo` finds Architect and runs its command line, which offers
// these tools' commands as well. Architect says in its package.json which file
// that is (`memo.commandLine`); one that says nothing is too old for it.
//
// Only an Architect installed beside this package is run, never one that merely
// lies in the folder the command is run in.
// ─────────────────────────────────────────────────────────────────────────────

import { readFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const ARCHITECT = '@memoarchitect/architect';

export interface ArchitectCli {
    version: string;
    /** The module that runs the command line; absent when this Architect is too old to be run as `memo`. */
    entry?: string;
}

/** The nearest `node_modules` copy above a file. Node's own lookup also searches NODE_PATH, which is not beside anything. */
function installedAbove(file: string): { manifest: string; text: string } | undefined {
    for (let folder = dirname(file); ; folder = dirname(folder)) {
        const manifest = join(folder, 'node_modules', ARCHITECT, 'package.json');
        try { return { manifest, text: readFileSync(manifest, 'utf-8') }; } catch { /* not in this folder */ }
        if (folder === dirname(folder)) return undefined;
    }
}

/**
 * The Architect installed beside `memo`. The path the command was started by is tried first: a package
 * manager that keeps packages in a store of its own links them side by side there, and not in the store.
 */
export function architectCli(startedFrom: readonly string[] = [resolve(process.argv[1] ?? '.'), fileURLToPath(import.meta.url)]): ArchitectCli | undefined {
    for (const from of startedFrom) {
        const found = installedAbove(from);
        if (!found) continue;
        const { version, memo } = JSON.parse(found.text) as { version: string; memo?: { commandLine?: string } };
        return { version, entry: memo?.commandLine && pathToFileURL(resolve(dirname(found.manifest), memo.commandLine)).href };
    }
    return undefined;
}

/** What to do for a command of Architect's: `installed` is the version found, when it is too old. */
export function needsArchitect(command: string | undefined, installed: string | undefined): string {
    const why = installed
        ? `MEMO Architect ${installed} is installed, but it is too old to run as \`memo\`. Update it:`
        : `${command ? 'MEMO Tools has no such command. ' : ''}MEMO Architect adds more commands, such as init, dev, view and export. To install it:`;
    return `${command ? `\`memo ${command}\` cannot run. ` : ''}${why}
  for this computer: npm install -g @memoarchitect/tools@latest ${ARCHITECT}@latest
  for one project:   npm install --save-exact ${ARCHITECT}, then npx memo ${command ?? '<command>'}`;
}
