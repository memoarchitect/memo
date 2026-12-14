#!/usr/bin/env node
// ─── MEMO Tools CLI ────────────────────────────────────────────────────────
//
// Compile a model with the selected SysML compiler and validate it.
//   memo compile          — is this valid SysML (stage 1)
//   memo validate         — the model against the rules, and completeness
//   memo toolchain check  — the validator over files that are not a model
//   memo ship-library     — a package's compiled library, for the package to carry
//   memo prune            — the cached pinned worktrees and assemblies
// ─────────────────────────────────────────────────────────────────────────────

import { Command } from 'commander';
import { memoVersion } from '../version.js';
import { registerValidateCommand } from '../commands/validate-command.js';
import { inspectCommand } from '../commands/inspect.js';
import {
    configEffectiveCommand,
    toolchainCheckCommand,
    toolchainProbeCommand,
} from '../commands/toolchain.js';
import { applyToolchainCliOptions, toolchainOverridesFromCliOptions } from '../toolchain/schema.js';
import { compileCommand } from '../commands/compile.js';
import { pinnedTarget } from '../commands/pinned-target.js';
import { pruneCommand } from '../commands/prune.js';
import { shipLibraryCommand } from '../commands/ship-library.js';
import { defaultRegistry } from '../toolchain/default-registry.js';
import chalk from 'chalk';
import { Stage1RejectedError } from '../toolchain/project-model.js';
import { ToolchainNotConfiguredError } from '../toolchain/effective.js';
import { UnknownProviderError } from '../toolchain/registry.js';
import { ProjectNamesUserSettingError } from '../toolchain/ownership.js';
import { setCommandLineToolchain } from '../model/config-loader.js';
import { nodeSecurityWarning } from '../model/content-store.js';

const program = new Command();

/**
 * Add the generated `--toolchain.*` options to a command.
 *
 * Generated from the registry's schema, so a provider that contributes a
 * settings leaf gets its flag without anyone editing this file — which is what
 * makes "adding a provider touches one file" true of the CLI too.
 */
const withToolchainOptions = (command: Command): Command =>
    applyToolchainCliOptions(command, defaultRegistry);

program
    .name('memo')
    .description('MEMO — Model-Based Systems Engineering for Medical Devices')
    .version(memoVersion());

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

registerValidateCommand(program);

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
        .option('--exceptions <file>', 'Exceptions register, relative to the model (default validator-exceptions.json)'),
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


// Every command takes the `--toolchain.*` flags, and the running command's
// flags apply to whatever settings it loads (model/config-loader.ts).
const allCommands = (command: Command): Command[] => [command, ...command.commands.flatMap(allCommands)];
for (const command of allCommands(program)) {
    if (command.commands.length > 0 || command === program) continue;
    if (!command.options.some(option => option.attributeName() === 'toolchain.compiler')) withToolchainOptions(command);
}
program.hook('preAction', (_program, action) => {
    setCommandLineToolchain(toolchainOverridesFromCliOptions(action.opts(), defaultRegistry));
});

// A stage 1 that rejects the source is a verdict on the model, not a crash:
// every command that loads one reports its diagnostics and fails, as
// `memo validate` does. Anything else is still a crash, with its stack.
// A Node missing a security release still runs; the warning says what to update.
const nodeWarning = nodeSecurityWarning();
if (nodeWarning) console.warn(`⚠️  ${nodeWarning}`);

program.parseAsync().catch((error: unknown) => {
    // So is a project whose settings name no compiler: MEMO chooses none.
    if (error instanceof Stage1RejectedError || error instanceof ToolchainNotConfiguredError || error instanceof UnknownProviderError || error instanceof ProjectNamesUserSettingError) {
        console.error(chalk.red(`\n❌ ${error.message}\n`));
        process.exit(1);
    }
    throw error;
});
