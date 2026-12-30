#!/usr/bin/env node
// ─── MEMO Tools CLI ────────────────────────────────────────────────────────
//
// `memo` compiles a model with the selected SysML compiler and validates it.
// Where MEMO Architect is installed beside it, the same `memo` also runs
// Architect's commands: they are handed over (architect-commands.ts).
// ─────────────────────────────────────────────────────────────────────────────

import { Command } from 'commander';
import { memoVersion } from '../version.js';
import { registerToolsCommands } from '../commands/tools-commands.js';
import { registerValidateCommand } from '../commands/validate-command.js';
import { architectCli, needsArchitect } from '../commands/architect-commands.js';
import { applyToolchainCliOptions, toolchainOverridesFromCliOptions } from '../toolchain/schema.js';
import { defaultRegistry } from '../toolchain/default-registry.js';
import chalk from 'chalk';
import { Stage1RejectedError } from '../toolchain/project-model.js';
import { ToolchainNotConfiguredError } from '../toolchain/effective.js';
import { UnknownProviderError } from '../toolchain/registry.js';
import { ProjectNamesUserSettingError } from '../toolchain/ownership.js';
import { setCommandLineToolchain } from '../model/config-loader.js';
import { nodeSecurityWarning } from '../model/content-store.js';

const program = new Command();

program
    .name('memo')
    .description('MEMO — Model-Based Systems Engineering for Medical Devices')
    .version(memoVersion());

registerToolsCommands(program);
// The commands that need nothing of Architect's. `validate` does: it also counts the clauses the documents claim.
const own = new Set([...program.commands.flatMap(command => [command.name(), ...command.aliases()]), '--version', '-V']);
registerValidateCommand(program);

// Every command takes the `--toolchain.*` flags, and the running command's
// flags apply to whatever settings it loads (model/config-loader.ts).
const allCommands = (command: Command): Command[] => [command, ...command.commands.flatMap(allCommands)];
for (const command of allCommands(program)) {
    if (command.commands.length > 0 || command === program) continue;
    if (!command.options.some(option => option.attributeName() === 'toolchain.compiler')) applyToolchainCliOptions(command, defaultRegistry);
}
program.hook('preAction', (_program, action) => {
    setCommandLineToolchain(toolchainOverridesFromCliOptions(action.opts(), defaultRegistry));
});

const asked = process.argv[2] ?? '--help';
const architect = own.has(asked) ? undefined : architectCli();
if (architect?.entry) {
    await import(architect.entry);
} else {
    // A Node missing a security release still runs; the warning says what to update.
    const nodeWarning = nodeSecurityWarning();
    if (nodeWarning) console.warn(`⚠️  ${nodeWarning}`);

    const known = asked === 'help' || asked.startsWith('-') || program.commands.some(command => command.name() === asked || command.aliases().includes(asked));
    if (!known) {
        console.error(chalk.red(`\n❌ ${needsArchitect(asked, architect?.version)}\n`));
        process.exit(1);
    }
    program.addHelpText('after', `\n${needsArchitect(undefined, architect?.version)}`);
    // A stage 1 that rejects the source is a verdict on the model, not a crash:
    // every command that loads one reports its diagnostics and fails, as
    // `memo validate` does. Anything else is still a crash, with its stack.
    program.parseAsync().catch((error: unknown) => {
        // So is a project whose settings name no compiler: MEMO chooses none.
        if (error instanceof Stage1RejectedError || error instanceof ToolchainNotConfiguredError || error instanceof UnknownProviderError || error instanceof ProjectNamesUserSettingError) {
            console.error(chalk.red(`\n❌ ${error.message}\n`));
            process.exit(1);
        }
        throw error;
    });
}
