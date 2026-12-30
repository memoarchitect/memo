// ─── The commands MEMO Tools owns ────────────────────────────────────────────
//
//   memo compile          — is this valid SysML (stage 1)
//   memo toolchain check  — the validator over files that are not a model
//   memo ship-library     — a package's compiled library, for the package to carry
//   memo migrate-packages — change a project made with an older MEMO to fit the installed version (also `memo migrate`)
//   memo prune            — the cached pinned worktrees and assemblies
//
// `memo validate` is registered on its own (validate-command.ts), because a
// program that reads the project's documents registers it with their claims.
// ─────────────────────────────────────────────────────────────────────────────

import chalk from 'chalk';
import type { Command } from 'commander';
import { inspectCommand } from './inspect.js';
import { configEffectiveCommand, toolchainCheckCommand, toolchainProbeCommand } from './toolchain.js';
import { compileCommand } from './compile.js';
import { pinnedTarget } from './pinned-target.js';
import { migratePackagesCommand } from './migrate-packages.js';
import { pruneCommand } from './prune.js';
import { shipLibraryCommand } from './ship-library.js';
import { applyToolchainCliOptions } from '../toolchain/schema.js';
import { defaultRegistry } from '../toolchain/default-registry.js';

/** Add them to a program, so every program named `memo` has the same ones. */
export function registerToolsCommands(program: Command): void {
    /**
     * Add the generated `--toolchain.*` options to a command.
     *
     * Generated from the registry's schema, so a provider that contributes a
     * settings leaf gets its flag without anyone editing this file — which is what
     * makes "adding a provider touches one file" true of the CLI too.
     */
    const withToolchainOptions = (command: Command): Command =>
        applyToolchainCliOptions(command, defaultRegistry);

    withToolchainOptions(
        program
            .command('ship-library')
            .description("Export a package's library set with the selected compiler, for the package to carry (stage1/)")
            .argument('[dir]', 'Package directory whose manifest offers the library roots', '.')
            .option('--out <dir>', 'Directory to write the shipped files to (default: <dir>/stage1)'),
    ).action(async (dir: string, opts: Record<string, unknown>) => {
        await shipLibraryCommand(dir, opts);
    });

    withToolchainOptions(
        program
            .command('compile')
            .description('Check the model is valid SysML with the selected compiler (stage 1); no MEMO rules')
            .argument('[dir]', 'Model directory', '.')
            .option('--at <ref>', 'Compile the model as it was at this commit, tag or branch (a cached worktree under .memo/pinned)')
            .option('--release <record>', 'Compile the SoS version a release record names: the version\'s commit with each system from its own release\'s commit')
            .option('--strict-ontology', 'With --at or --release: refuse when the commit was made with another ontology version than this run would use')
            .option('--force', 'Compile even when the stage 1 output in .memo/stage1 is fresh')
            .option('--out <file>', 'Write the compiled SysML v2 model (API JSON, diagnostics, element index) to this file')
            .option('--inspect <id>', 'Instead of compiling, show a model element or relationship')
            .option('--provenance', 'With --inspect: only the declaration and classifier provenance')
            .option('--probe', 'Instead of compiling, show which provider fills each role, its executable and version')
            .option('--effective', 'Instead of compiling, print the settings that are in effect, after flags and the environment')
            .option('--format <format>', 'With --probe or --effective: text, json, yaml', undefined),
    ).action(async (dir: string, opts: Record<string, unknown>) => {
        // The read-only reports are flags of compile and validate, not commands of their own.
        if (opts.inspect) return inspectCommand(String(opts.inspect), { provenance: opts.provenance === true, dir });
        if (opts.probe) return toolchainProbeCommand(dir, { ...opts, format: opts.format as any });
        if (opts.effective) return configEffectiveCommand(dir, { ...opts, format: (opts.format as any) ?? 'yaml' });
        const pinned = await pinnedTarget(dir, opts);
        if (pinned) console.error(chalk.gray(`(${pinned.label})`));
        await compileCommand(pinned ? pinned.dir : dir, pinned ? { ...opts, at: undefined, release: undefined } : opts);
    });

    program
        .command('migrate-packages')
        .alias('migrate')
        .description('Change a project made with an older MEMO to fit the installed version: runs the script of every version that needs one')
        .argument('[dir]', 'Model directory', '.')
        .option('--dry-run', 'Print the changes and make none')
        .action((dir: string, opts: { dryRun?: boolean }) => migratePackagesCommand(dir, opts));

    // ─── memo toolchain ─────────────────────────────────────────────────────────

    const toolchainCmd = program
        .command('toolchain')
        .description('Inspect the configured SysML toolchain');

    withToolchainOptions(
        toolchainCmd
            .command('check')
            .description('Run the selected validator over these SysML paths, less the listed exceptions')
            .argument('[paths...]', 'Files or directories, relative to the model directory', [])
            .option('-p, --project <dir>', 'Model directory: settings, exceptions and relative paths', '.')
            .option('--exceptions <file>', 'Exceptions register, relative to the model (default validator-exceptions.json)')
            .option('--library <dir...>', 'Resolve names in these directories only, not in the libraries found around the model'),
    ).action(async (paths: string[], opts: Record<string, unknown>) => {
        await toolchainCheckCommand(paths, opts);
    });

    program
        .command('prune')
        .description('Remove the pinned worktrees (.memo/pinned) and assemblies (.memo/assembled) not used lately; both are rebuilt on demand')
        .argument('[dir]', 'Model directory', '.')
        .option('--keep <n>', 'How many of each to keep, most recently used first', '5')
        .option('--dry-run', 'List what would be removed and remove nothing')
        .action(async (dir: string, opts: { keep?: string; dryRun?: boolean }) => {
            await pruneCommand(dir, opts);
        });
}
