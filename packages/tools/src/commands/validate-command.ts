// ─── memo validate ───────────────────────────────────────────────────────────
//
// The validate command, with its reports (--rules, --explain-rule, --standards).
// `memo` registers it as is; a program that reads the project's documents
// registers it with their claims, so the standards report counts them too and
// the options stay one list.
// ─────────────────────────────────────────────────────────────────────────────

import chalk from 'chalk';
import type { Command } from 'commander';
import { validateCommand } from './validate.js';
import { rulesExplainCommand, rulesListCommand } from './rules.js';
import { standardsCheckCommand, type DocumentClaims } from './standards.js';
import { pinnedTarget } from './pinned-target.js';
import { applyToolchainCliOptions } from '../toolchain/schema.js';
import { defaultRegistry } from '../toolchain/default-registry.js';

export interface ValidateCommandOptions {
    /** The clauses the project's documents claim, added to `--standards`. MEMO Tools reads no documents. */
    documentClauses?: DocumentClaims;
}

export function registerValidateCommand(program: Command, options: ValidateCommandOptions = {}): Command {
    return applyToolchainCliOptions(
        program
            .command('validate')
            .description('Validate the model against closure rules and show completeness')
            .argument('[dir]', 'Model directory', '.')
            .option('--format <format>', 'Output format: text, junit, json', 'text')
            .option('-o, --output <file>', 'Write output to file instead of stdout')
            .option('--at <ref>', 'Validate the model as it was at this commit, tag or branch; writes nothing into the project')
            .option('--release <record>', 'Validate the SoS version a release record names; writes nothing into the project')
            .option('--strict-ontology', 'With --at or --release: refuse when the commit was made with another ontology version than this run would use')
            .option('--workspace <name>', 'Validate one workspace: a System or the SystemOfSystems definition. Rules run on its elements over the whole model')
            .option('--rules', 'Instead of validating, list the consistency rules in effect (--format text or json)')
            .option('--rules-domain <domain>', 'With --rules: modelling, medicalDevice, organisation')
            .option('--rules-obligation <obligation>', 'With --rules: required, recommended, bestPractice')
            .option('--rules-category <category>', 'With --rules: invariant, assurance, methodology')
            .option('--explain-rule <id>', 'Instead of validating, show one rule in detail (e.g. CR-MED-001)')
            .option('--standards', 'Instead of validating, report clause coverage: required, claimed, evidenced')
            .option('--standard <designation>', 'With --standards: only this standard (substring of the designation)')
            .option('--regime <regime...>', 'With --standards: scope to these regimes, overriding what the model declares')
            .option('--gaps-only', 'With --standards: only clauses nothing claims'),
        defaultRegistry,
    ).action(async (dir: string, opts: Record<string, unknown>) => {
        // The read-only reports are flags of compile and validate, not commands of their own.
        const reportFormat = opts.format === 'json' ? 'json' : 'text';
        if (opts.format === 'junit' && (opts.rules || opts.explainRule || opts.standards)) {
            console.error(chalk.red('✖ the rule and standards reports are text or json, not junit.'));
            process.exitCode = 1;
            return;
        }
        if (opts.rules) return rulesListCommand(dir, { format: reportFormat, category: opts.rulesCategory as string | undefined, domain: opts.rulesDomain as string | undefined, obligation: opts.rulesObligation as string | undefined });
        if (opts.explainRule) return rulesExplainCommand(String(opts.explainRule), dir, { format: reportFormat });
        if (opts.standards) {
            return standardsCheckCommand({
                standard: opts.standard as string | undefined, regime: opts.regime as string[] | undefined,
                gapsOnly: opts.gapsOnly === true, json: reportFormat === 'json', documentClauses: options.documentClauses,
            });
        }
        const pinned = await pinnedTarget(dir, opts);
        if (pinned) console.error(chalk.gray(`(${pinned.label})`));
        await validateCommand(pinned ? pinned.dir : dir, {
            ...opts, at: undefined, release: undefined, readOnly: pinned ? true : undefined,
            format: opts.format as any, output: opts.output as string,
        });
    });
}
