// ─── Ontology Lock ────────────────────────────────────────────────────────────
//
// Reads and checks memo.lock.yaml, which locks the ontology identity so that
// accidental ontology changes are caught early. `memo validate` and `memo compile`
// check it; the project commands write it.
//
// No auto-migration: changing ontology is rare and high-risk in regulated
// medical device development (per platform-strategy.md §8).
// ─────────────────────────────────────────────────────────────────────────────

import { existsSync, readFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { createHash } from 'node:crypto';
import { bundledPackagesFirst, SCOPE } from './installed-packages.js';


/** A single package entry in the lock file */
export interface LockPackageEntry {
    name: string;
    version: string;
    type: string;
    checksum: string;
}

/** A dependency as a build used it: the range the project accepts, and the version that was found. */
export interface LockDependencyEntry {
    name: string;
    range: string;
    version: string;
    checksum: string;
}

/** The compiler recorded when the lock was written, so pinned builds can reproduce it or report drift. */
export interface LockCompilerEntry {
    id: string;
    version: string;
}

/** The full lock file structure */
export interface OntologyLock {
    ontology: string;
    version: string;
    lockedAt: string;
    /**
     * The compiler (provider id and version) that built the project when the lock was written.
     * Absent in locks that predate compiler recording.
     */
    compiler?: LockCompilerEntry;
    packages: LockPackageEntry[];
    /**
     * The project's `dependencies` as resolved when the lock was written. Absent in a lock that
     * predates dependency locking, which is then not checked for them; `memo lock` adds the section.
     */
    dependencies?: LockDependencyEntry[];
}

/** A `dependencies` entry of the manifest and the package it was found as (none: it was not found). */
export interface LockableDependency {
    name: string;
    range: string;
    root?: LockableRoot;
}

/** Result of lock check */
export interface LockCheckResult {
    ok: boolean;
    lockPath: string;
    message?: string;
    locked?: OntologyLock;
    current?: { ontology: string; version: string };
}

export const LOCK_FILENAME = 'memo.lock.yaml';

/**
 * Compute a SHA-256 checksum of the memo.package.yaml (or memo.config.yaml)
 * for a given config path. This captures identity + version changes.
 */
function checksumFile(filePath: string): string {
    const content = readFileSync(filePath, 'utf-8');
    return createHash('sha256').update(content).digest('hex');
}

/**
 * Parse a memo.lock.yaml file (hand-written parser for the simple format).
 */
function parseLock(content: string): OntologyLock {
    const getString = (key: string): string => {
        const m = content.match(new RegExp(`^${key}:\\s*"?([^"\\n]+)"?`, 'm'));
        return m ? m[1].trim() : '';
    };

    // Optional compiler block (id + version) before packages or after dependencies.
    let compiler: LockCompilerEntry | undefined;
    const compilerMatch = content.match(/^compiler:\s*\n((?:[ \t]+[^\n]+\n?)*)/m);
    if (compilerMatch) {
        const block = compilerMatch[1];
        const id = block.match(/id:\s*"?([^"\n]+)"?/)?.[1]?.trim() ?? '';
        const version = block.match(/version:\s*"?([^"\n]+)"?/)?.[1]?.trim() ?? '';
        if (id) compiler = { id, version };
    }

    // The dependencies section follows the packages and has its own entry key, so the two are read apart.
    const split = content.search(/^dependencies:/m);
    const packagesText = split === -1 ? content : content.slice(0, split);
    const dependenciesText = split === -1 ? undefined : content.slice(split);

    const packages: LockPackageEntry[] = [];
    // Split on "  - name:" to get each package block
    const blocks = packagesText.split(/\n\s+-\s+name:/);
    for (let i = 1; i < blocks.length; i++) {
        const block = 'name:' + blocks[i];
        const name = block.match(/name:\s*"?([^"\n]+)"?/)?.[1]?.trim() ?? '';
        const version = block.match(/version:\s*"?([^"\n]+)"?/)?.[1]?.trim() ?? '';
        const type = block.match(/type:\s*"?([^"\n]+)"?/)?.[1]?.trim() ?? '';
        const checksum = block.match(/checksum:\s*"?([^"\n]+)"?/)?.[1]?.trim() ?? '';
        if (name) packages.push({ name, version, type, checksum });
    }

    let dependencies: LockDependencyEntry[] | undefined;
    if (dependenciesText !== undefined) {
        dependencies = [];
        for (const block of dependenciesText.split(/\n\s+-\s+dependency:/).slice(1)) {
            const field = (key: string) => (key === 'dependency' ? block.match(/^\s*"?([^"\n]+)"?/) : block.match(new RegExp(`${key}:\\s*"?([^"\\n]+)"?`)))?.[1]?.trim() ?? '';
            const name = field('dependency');
            if (name) dependencies.push({ name, range: field('range'), version: field('version'), checksum: field('checksum') });
        }
    }

    return {
        ontology: getString('ontology'),
        version: getString('version'),
        lockedAt: getString('lockedAt'),
        ...(compiler ? { compiler } : {}),
        packages,
        ...(dependencies ? { dependencies } : {}),
    };
}

/**
 * Write memo.lock.yaml from what the project's imports actually resolved to.
 *
 * The lock is an application artifact, and section 5.3 is explicit about what
 * it may do: record the package, version, and hash a native import resolved to,
 * so a rebuild is reproducible. It may not introduce a package the import graph
 * never named — which is why it is generated from `selectedRoots` rather than
 * from an `extends` chain that could name packages the model never used.
 */
/** Numeric semver comparison; a missing version sorts lowest. */
export function compareVersions(a: string | undefined, b: string | undefined): number {
    const parts = (v: string | undefined) => (v ?? '0.0.0').split('.').map(n => Number.parseInt(n, 10) || 0);
    const [x, y] = [parts(a), parts(b)];
    for (let i = 0; i < Math.max(x.length, y.length); i++) {
        const d = (x[i] ?? 0) - (y[i] ?? 0);
        if (d !== 0) return d;
    }
    return 0;
}

/** The lock's view of the `dependencies` a resolution found (origin and depth do not matter to it). */
export function lockableDependencies(
    resolved: readonly { name: string; range: string; root?: { dir: string; sysmlDir: string; packageName: string; packageVersion?: string } }[],
): LockableDependency[] {
    return resolved.map(dep => ({
        name: dep.name,
        range: dep.range,
        root: dep.root ? { ...dep.root, origin: 'dependency', importDepth: 1 } : undefined,
    }));
}

/** What the lock needs to know about a resolved package. */
export interface LockableRoot {
    dir: string;
    sysmlDir: string;
    packageName: string;
    packageVersion?: string;
    origin: string;
    importDepth: number;
}

/**
 * Hash a resolved package's descriptor.
 *
 * The descriptor carries name and version, which is what the lock asserts. A
 * content hash over every `.sysml` file would be stricter but would also make
 * the lock fail on an unrelated comment change, and "review this ontology
 * change" is a claim that should mean something.
 */
export function checksumRoot(root: LockableRoot): string {
    for (const name of ['memo.package.yaml', 'memo.package.yml']) {
        const path = join(root.dir, name);
        if (existsSync(path)) return checksumFile(path);
    }
    return createHash('sha256').update(`${root.packageName}@${root.packageVersion ?? '0.0.0'}`).digest('hex');
}

/**
 * Check the lock against what the project resolves now.
 *
 * Returns ok when there is no lock file: a lock is recommended, not required.
 */
export function checkLockFile(
    projectRoot: string,
    selectedRoots: readonly LockableRoot[],
    dependencies: readonly LockableDependency[] = [],
): LockCheckResult {
    const lockPath = join(resolve(projectRoot), LOCK_FILENAME);
    if (!existsSync(lockPath)) return { ok: true, lockPath, message: undefined };

    const lock = parseLock(readFileSync(lockPath, 'utf-8'));
    const byName = new Map(selectedRoots.map(r => [r.packageName, r]));

    const primary = byName.get(lock.ontology);
    if (!primary) {
        return {
            ok: false,
            lockPath,
            locked: lock,
            message:
                `Locked ontology cannot be resolved!\n\n`
                + `  Locked:  ${lock.ontology} v${lock.version}\n`
                + `  Current: the project's imports do not resolve "${lock.ontology}" from this directory\n\n`
                + `  Install it, or run inside a workspace that contains it, then retry.`,
        };
    }

    const currentVersion = primary.packageVersion ?? '0.0.0';
    const current = { ontology: lock.ontology, version: currentVersion };

    // MEMO Architect uses the packages it comes with, so MEMO's own can be of another version than the lock says. That is
    // no change of the project, and `project-lists-other-versions` tells the user. The rest of the lock still counts.
    const comesWithArchitect = (name: string): boolean => name.startsWith(SCOPE) && bundledPackagesFirst(projectRoot);

    if (lock.version !== currentVersion && !comesWithArchitect(lock.ontology)) {
        return {
            ok: false,
            lockPath,
            locked: lock,
            current,
            message:
                `Ontology version changed!\n\n`
                + `  Locked:  ${lock.ontology} v${lock.version}\n`
                + `  Current: ${lock.ontology} v${currentVersion}\n\n`
                + `  Review the change, then update the lock:\n`
                + `    memo lock  (MEMO Architect's command)`,
        };
    }

    for (const locked of lock.packages) {
        const root = byName.get(locked.name);
        if (!root || comesWithArchitect(locked.name)) continue;
        if (checksumRoot(root) !== locked.checksum) {
            return {
                ok: false,
                lockPath,
                locked: lock,
                current,
                message:
                    `Package "${locked.name}" has changed since the lock was created.\n\n`
                    + `  Review the change, then update the lock:\n`
                    + `    memo lock  (MEMO Architect's command)`,
            };
        }
    }

    const dependencyProblem = checkDependencies(lock, dependencies.filter(({ name }) => !comesWithArchitect(name)));
    if (dependencyProblem) return { ok: false, lockPath, locked: lock, current, message: dependencyProblem };

    return { ok: true, lockPath, locked: lock, current };
}

/**
 * Check only the dependencies against the lock. A pinned build resolves them from the commit's own
 * `memo_packages/`, so a mismatch is the commit disagreeing with its own lock; the ontology is not
 * compared here because a pinned build installs the commit's own into its worktree (`installLockedPackages`), and `ontologyDrift` reports where that did not happen.
 */
export function checkDependencyLock(projectRoot: string, dependencies: readonly LockableDependency[]): LockCheckResult {
    const lockPath = join(resolve(projectRoot), LOCK_FILENAME);
    if (!existsSync(lockPath)) return { ok: true, lockPath };
    const locked = parseLock(readFileSync(lockPath, 'utf-8'));
    const message = checkDependencies(locked, dependencies);
    return message ? { ok: false, lockPath, locked, message } : { ok: true, lockPath, locked };
}

/**
 * Compare the dependencies a build resolves with the ones the lock recorded. A dependency that was not
 * found is the resolver's `dependency-missing`, not this check's. A lock with no dependencies section
 * predates dependency locking and says nothing about them.
 */
function checkDependencies(lock: OntologyLock, dependencies: readonly LockableDependency[]): string | undefined {
    if (!lock.dependencies) return undefined;
    const locked = new Map(lock.dependencies.map(d => [d.name, d]));
    for (const dep of dependencies) {
        if (!dep.root) continue;
        const entry = locked.get(dep.name);
        const found = dep.root.packageVersion ?? '0.0.0';
        const update = `\n\n  Review the change, then update the lock:\n    memo lock  (MEMO Architect's command)`;
        if (!entry) {
            return `Dependency "${dep.name}" (${dep.range}) is not in the lock.\n\n  Found: v${found}${update}`;
        }
        if (entry.version !== found) {
            return `Dependency "${dep.name}" changed version!\n\n  Locked: v${entry.version}\n  Found:  v${found} (the project accepts ${dep.range})${update}`;
        }
        if (entry.checksum !== checksumRoot(dep.root)) {
            return `Dependency "${dep.name}" v${found} has changed since the lock was created.${update}`;
        }
    }
    return undefined;
}

/**
 * Read an existing lock file. Returns undefined if not found.
 */
export function readLockFile(projectDir: string): OntologyLock | undefined {
    const lockPath = join(projectDir, LOCK_FILENAME);
    if (!existsSync(lockPath)) return undefined;
    return parseLock(readFileSync(lockPath, 'utf-8'));
}
