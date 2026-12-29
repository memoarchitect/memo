// ─── memo migrate-packages ───────────────────────────────────────────────────
//
// Moves a project made with an earlier first number of MEMO, or with 1.1 or earlier,
// to the current packages (model/package-migration.ts). It edits the project's own files and names every
// change; it installs nothing.
// ─────────────────────────────────────────────────────────────────────────────

import { existsSync, readFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import chalk from 'chalk';
import { applyPackageMigration, planPackageMigration } from '../model/package-migration.js';
import { bundledVersions } from '../model/installed-packages.js';
import { findProjectRoot } from '../model/native-project.js';

/** The version of MEMO Tools. The ontology and the other packages have versions of their own. */
export function toolsVersion(): string {
    return (JSON.parse(readFileSync(new URL('../../package.json', import.meta.url), 'utf8')) as { version: string }).version;
}

export function migratePackagesCommand(dir: string | undefined, options: { dryRun?: boolean } = {}): void {
    const projectRoot = findProjectRoot(resolve(dir ?? process.cwd()));
    if (!projectRoot) {
        console.error(chalk.red('❌ No MEMO project found. Run this inside one, or name its folder.'));
        process.exitCode = 1;
        return;
    }
    const versions = bundledVersions();
    const plan = planPackageMigration(projectRoot, name => versions.get(name) ?? toolsVersion());
    if (plan.changes.length === 0 && plan.manual.length === 0) {
        console.log(chalk.green('✔ Nothing to change: the project imports and lists the packages it uses.'));
        return;
    }
    if (!options.dryRun) applyPackageMigration(plan);
    if (plan.changes.length > 0) console.log(options.dryRun ? 'Would change:' : chalk.green('✔ Changed:'));
    for (const change of plan.changes) console.log(`  ${change}`);
    if (plan.manual.length > 0) console.log(chalk.yellow('Change these yourself:'));
    for (const line of plan.manual) console.log(`  ${line}`);
    // A lock file records the versions the project had, and refuses others until it is written again.
    const lock = existsSync(join(plan.projectRoot, 'memo.lock.yaml')) ? '`memo lock` (MEMO Architect\'s command), then ' : '';
    if (plan.install) console.log(`Next: run \`${plan.install}\` in ${plan.projectRoot}, then ${lock}\`memo validate\`.`);
}
