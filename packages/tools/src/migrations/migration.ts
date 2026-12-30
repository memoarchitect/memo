// What a script in this folder gets and may do. A script is a file named after the MEMO version that needs it, and is
// listed in index.ts. `pnpm changes:check` refuses a breaking change without one.

import type { LibraryRoot } from '../model/native-project.js';

export interface MigrationProject {
    projectRoot: string;
    libraryRoots: readonly LibraryRoot[];
    /** The project's own SysML files by absolute path, as the scripts of earlier versions left them. */
    texts: ReadonlyMap<string, string>;
    /** Give a file new text, with one line for each thing that changed in it. */
    edit(file: string, text: string, what: readonly string[]): void;
    /** Delete a folder that MEMO generated, never one that can hold the person's own work. */
    remove(folder: string, what: string): void;
}

export interface Migration {
    /** The version from which a project needs the change. */
    version: string;
    /** Finds what to change by what is in the project, so it does nothing in a project that has the change. */
    change(project: MigrationProject): void;
}

/** SysML text without its comments and strings, for finding the names it uses. */
export const codeOf = (text: string): string => text.replace(/\/\*[\s\S]*?\*\/|\/\/[^\n]*|"(?:[^"\\]|\\.)*"/g, ' ');

