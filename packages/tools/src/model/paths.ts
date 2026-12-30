// ─── Repo Layout Paths ─────────────────────────────────────────────────────────
//
// Legacy nested-checkout paths.
// Runtime resolution uses the installed @memoarchitect/ontology dependency.
// These constants remain temporarily for compatibility with older source
// checkouts and will not be used in the sibling-submodule meta workspace.
// ───────────────────────────────────────────────────────────────────────────────

import { AsyncLocalStorage } from 'node:async_hooks';
import { createRequire } from 'node:module';
import { existsSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { withDependencies } from './installed-packages.js';
import { readPackageManifest } from './package-manifest.js';

const require = createRequire(import.meta.url);

const contentRootScope = new AsyncLocalStorage<string>();

/**
 * Run `run` with `root` as the ontology package that content (DHF templates, standards packs) is read
 * from, in place of the one this installation selects. A pinned build uses it so a release's documents
 * come from the ontology its commit locked. Callers cache by `contentRootKey()`, not globally.
 */
export function withContentPackageRoot<T>(root: string | undefined, run: () => T): T {
    return root ? contentRootScope.run(root, run) : run();
}

/** The scoped ontology root, or '' when this installation's own is in force: the key content caches use. */
export function contentRootKey(): string {
    return contentRootScope.getStore() ?? '';
}

/** Resolve the ontology package selected by this tools installation, or by an enclosing `withContentPackageRoot`. */
export function resolveContentPackageRoot(): string {
    const scoped = contentRootScope.getStore();
    if (scoped) return scoped;
    try {
        return dirname(require.resolve('@memoarchitect/ontology/package.json'));
    } catch (error) {
        throw new Error(
            'Could not resolve @memoarchitect/ontology. Install the dependency before using MEMO content.',
            { cause: error },
        );
    }
}

/**
 * A folder of MEMO's content, such as `src/artifacts/templates/dhf`, in every package of the ontology that has it:
 * each layer and discipline brings its own documents and views. An ontology before 1.3 is one package and has them all.
 */
export function contentFolders(path: string): string[] {
    return withDependencies(resolveContentPackageRoot()).flatMap(root => {
        const { sysmlDir } = readPackageManifest(root).manifest;
        const below = /^src(?:\/|$)(.*)$/.exec(path)?.[1];
        return [...new Set([
            join(root, path),
            // From 1.3 `src/` holds SysML only, below the folder the package's descriptor names, and the document
            // templates are beside it.
            ...below !== undefined && sysmlDir ? [resolve(root, sysmlDir, below)] : [],
            ...path.startsWith('src/artifacts/templates/') ? [join(root, path.slice('src/artifacts/'.length))] : [],
        ])].filter(folder => existsSync(folder));
    });
}

/** Relative path (from a legacy tools checkout) to the ontology repository. */
export const VENDOR_ONTOLOGY_DIR = 'memo';

/**
 * Relative path (from a legacy tools checkout) to the ontology `src/` root.
 * All SysML v2 ontology/methodology/example content lives under `src/`, organized
 * to mirror the `memo::` namespace hierarchy (e.g. `src/architecture/context/`).
 * Package manifests point `sysmlDir` here; the loader walks it for catalog layers.
 */
export const VENDOR_ONTOLOGY_SRC_DIR = `${VENDOR_ONTOLOGY_DIR}/src`;

/**
 * Relative path (from a legacy tools checkout) to the DHF templates shipped with
 * the ontology. They are artifact templates — document payloads governed by the
 * artifacts taxonomy — and live in the ontology repo, not the engine.
 *
 * They used to sit under `src/compliance/`, a namespace the V-model taxonomy
 * removed. That directory was also absent from the package's `files` list, so
 * the templates shipped to nobody: DHF template resolution worked in a linked
 * workspace and failed for every installed user. `src/artifacts/` is published,
 * which fixes both the name and the packaging.
 */
export const VENDOR_DHF_TEMPLATES_DIR = `${VENDOR_ONTOLOGY_DIR}/src/artifacts/templates/dhf`;
