// ─── memo rules ──────────────────────────────────────────────────────────────
//
// CLI subcommands for consistency rule management:
//   memo validate --rules     — list all rules with category and severity
//   memo validate --explain-rule  — show detailed info for a specific rule
// `memo validate` evaluates the rules; `memo validate --standards` reports which
// clauses they enforce.
// ─────────────────────────────────────────────────────────────────────────────

import { isAbsolute, relative, resolve, sep } from 'node:path';
import chalk from 'chalk';
import {
    findConfigFile, findProjectRoot, loadProjectSettings, RuleRegistry,
    loadMethodologyDescriptor, BUILTIN_RULES,
} from '@memoarchitect/tools';
import type { EffectiveRule, RuleResolutionDiagnostic } from '@memoarchitect/tools';
import { loadProjectModel, projectConstraints } from '../toolchain/project-model.js';
import { handoffFileOf } from '../stage2/handoff-files.js';
import { clauseLabel, readClauseFacts } from '../validator/rule-clauses.js';
import { inactiveRules, resolveProjectRules, type InactiveRule } from '../model/effective-scope.js';
import { isProjectSource, resolutionLoads } from '../stage2/project-from-api.js';

const RULE_DOMAINS = ['modelling', 'medicalDevice', 'organisation'];
const RULE_OBLIGATIONS = ['required', 'recommended', 'bestPractice'];

// ─── Helpers ─────────────────────────────────────────────────────────────────


/** The project's rules as `memo validate` resolves them: the catalogue, the effective set, and the clauses. */
export async function loadRulesContext(projectDir?: string) {
    const cwd = resolve(projectDir || process.cwd());

    // The loader resolves a PROJECT ROOT, not a settings file. Passing the
    // config path resolved no documents, so `memo validate --rules` reported "No
    // rules found" on a project `memo validate` was evaluating 61 rules
    // against. The two commands must agree about what the effective rule set
    // is — that is the whole point of section 10.4.
    const projectRoot = findProjectRoot(cwd);
    if (!projectRoot) {
        console.error(chalk.red(
            '❌ No MEMO project found. A project is located by the `entrypoint` in its '
            + '`memo.package.yaml`, which names the SysML file declaring its identity '
            + 'and method binding — the `init` command scaffolds one.'));
        process.exit(1);
    }

    // A package descriptor is an optional LOCATOR, not a requirement. Demanding
    // one made `memo validate --rules` refuse to run on a project `memo validate`
    // handles fine — GPCA has no `memo.package.yaml` and does not need one,
    // because the entrypoint and the binding decide what the model contains.
    const configPath = findConfigFile(projectRoot);
    const config = loadProjectSettings(projectRoot);

    // The project as every command loads it, from the selected compiler:
    // the model, the registries, the resolution and the rule definitions.
    const project = await loadProjectModel({ projectRoot, config });
    const ontologyRegistries = project.registries;
    const filePackages: ReadonlyMap<string, string> = project.resolution?.filePackages ?? new Map<string, string>();
    const constraints = projectConstraints(project);
    // The rule catalogue: the rule parts the project's closure declares, from
    // the compiler's handoff.
    const ruleRegistry = new RuleRegistry();
    {
        const loads = project.resolution ? resolutionLoads(project.resolution) : () => true;
        const fileOf = handoffFileOf(project.api, project.resolution?.filePackages);
        const catalogue = new RuleRegistry();
        catalogue.populateFromApi(project.api, fileOf);
        for (const entry of catalogue.entries()) if (loads(entry.file)) ruleRegistry.register(entry);
    }

    // The EFFECTIVE rule set, resolved exactly as `memo validate` and the dev
    // server resolve it. `ruleRegistry` above is a discovery catalogue of
    // methodology closure rules; it is not the set that governs this project,
    // and reporting it as though it were is what made `rules list` disagree
    // with `validate` about how many rules exist.
    let effectiveRules: EffectiveRule[] = [];
    let ruleDiagnostics: RuleResolutionDiagnostic[] = [];
    let inactive: InactiveRule[] = [];
    try {
        const descriptor = await loadMethodologyDescriptor(projectRoot, project.resolution, project.api);

        // The same activation `memo validate` and the dev server apply
        // (`resolveProjectRules`). Reporting every resolved constraint instead
        // would describe a rule set the project does not have: GPCA's methodology
        // excludes cybersecurity, and listing its rules as effective is the exact
        // claim the scope work exists to stop. A rule the project wrote in its own
        // files always counts; the rules the methodology leaves out are listed
        // with the reason, so an absent rule is never mistaken for a passing one.
        const kindRegistry = ontologyRegistries?.kindRegistry;
        const kindSourceFile = (kindName: string) => kindRegistry?.getKind(kindName)?.sourceFile;
        const isOwnFile = project.resolution ? isProjectSource(project.resolution) : () => false;
        const { rules: resolved, scope } = resolveProjectRules({
            constraints, effective: descriptor.effective, filePackages, kindSourceFile, isOwnFile,
        });
        effectiveRules = resolved.rules;
        ruleDiagnostics = resolved.diagnostics;
        if (scope) inactive = inactiveRules(constraints, scope, filePackages, kindSourceFile, isOwnFile);
    } catch {
        // Rule resolution is reported, not fatal: a bad policy is a diagnostic
        // about the methodology, not a reason the command cannot run.
    }

    // The clauses the model carries, to name what a rule enforces. Only a
    // compiler that builds the model states them.
    const clauseFacts = project.api ? readClauseFacts(project.api) : [];

    return {
        cwd, projectRoot, configPath, config, ontologyRegistries, ruleRegistry, constraints, model: project.model,
        effectiveRules, ruleDiagnostics, inactive, clauseFacts,
    };
}

function severityIcon(severity: string): string {
    switch (severity) {
        case 'error': return chalk.red('✖');
        case 'warning': return chalk.yellow('⚠');
        case 'info': return chalk.blue('ℹ');
        default: return ' ';
    }
}

// ─── memo validate --rules ─────────────────────────────────────────────────────────

export type RulesFormat = 'text' | 'json';

/**
 * Where a rule is written: in this project (a rule its users made), or in a library it imports
 * (the ontology, a methodology). Both kinds are rules; only the first is the project's to edit.
 */
function originOf(rule: { sourceFile?: string }, projectRoot: string): 'project' | 'library' {
    if (!rule.sourceFile) return 'library';
    const relativePath = relative(projectRoot, resolve(projectRoot, rule.sourceFile));
    return relativePath.startsWith('..') || isAbsolute(relativePath) || relativePath.split(sep).includes('node_modules')
        ? 'library' : 'project';
}

export async function rulesListCommand(
    projectDir?: string,
    options?: { format?: RulesFormat; category?: string; domain?: string; obligation?: string }
): Promise<void> {
    const format = options?.format || 'text';
    const { effectiveRules, ruleDiagnostics, inactive, clauseFacts } = await loadRulesContext(projectDir);
    const projectRoot = resolve(projectDir ?? process.cwd());

    if (options?.domain && !RULE_DOMAINS.includes(options.domain)) {
        console.error(chalk.red(`❌ --domain expects one of ${RULE_DOMAINS.join(', ')}, got "${options.domain}".`));
        process.exit(1);
    }

    if (options?.obligation && !RULE_OBLIGATIONS.includes(options.obligation)) {
        console.error(chalk.red(`❌ --rules-obligation expects one of ${RULE_OBLIGATIONS.join(', ')}, got "${options.obligation}".`));
        process.exit(1);
    }

    // Section 19 asks that the effective rule SET be auditable: identity,
    // disposition, severity, and policy chain. That is what this reports —
    // governance, not evidence that anything was validated (section 10.4).
    const filteredRules = effectiveRules
        .filter(r => !options?.category || r.tailoring === options.category)
        .filter(r => !options?.domain || r.domain === options.domain)
        .filter(r => !options?.obligation || r.obligation === options.obligation);
    // A domain filter narrows to MEMO's tailorable rules: the built-in ones state no domain.
    const narrowed = Boolean(options?.category || options?.domain || options?.obligation);

    if (format === 'json') {
        console.log(JSON.stringify({
            tailorable: filteredRules.map(rule => ({
                ...rule,
                clauses: (rule.enforces ?? []).map(clause => ({ qualifiedName: clause, label: clauseLabel(clauseFacts, clause) })),
                origin: originOf(rule, projectRoot),
            })),
            builtin: narrowed ? [] : BUILTIN_RULES,
            total: filteredRules.length + (narrowed ? 0 : BUILTIN_RULES.length),
            diagnostics: ruleDiagnostics,
            inactive,
        }, null, 2));
        return;
    }

    console.log(chalk.bold('\n📏 Effective rule set\n'));

    if (filteredRules.length === 0) {
        console.log(chalk.gray('  No rules resolved for this project.'));
        for (const diagnostic of ruleDiagnostics) {
            console.log(chalk.yellow(`  [${diagnostic.code}] ${diagnostic.message}`));
        }
        return;
    }

    const byTailoring = new Map<string, typeof filteredRules>();
    for (const rule of filteredRules) {
        const cat = rule.tailoring || 'uncategorized';
        if (!byTailoring.has(cat)) byTailoring.set(cat, []);
        byTailoring.get(cat)!.push(rule);
    }

    for (const [tailoring, rules] of byTailoring) {
        console.log(chalk.bold.cyan(`  ${tailoring.toUpperCase()} (${rules.length})`));
        for (const rule of rules) {
            const icon = severityIcon(rule.effectiveSeverity);
            const disposition = rule.disposition === 'enabled'
                ? '' : chalk.yellow(` [${rule.disposition}]`);
            const overridden = rule.effectiveSeverity !== rule.declaredSeverity
                ? chalk.gray(` (declared ${rule.declaredSeverity})`) : '';
            const own = originOf(rule, projectRoot) === 'project' ? chalk.green(' [this project\'s own]') : '';
            const domain = rule.domain === 'medicalDevice'
                ? chalk.magenta(' [medical device]') : rule.domain === 'organisation' ? chalk.blue(' [organisation]') : '';
            const obligation = rule.obligation ? chalk.gray(` [${rule.obligation}]`) : '';
            console.log(`    ${icon} ${chalk.white(rule.sourceRuleId)} ${rule.sourceRuleType}`
                + `${domain}${obligation}${own}${disposition}${overridden}`);
            if (rule.rationaleText) {
                console.log(`      ${chalk.gray(rule.rationaleText)}`);
            }
            for (const clause of rule.enforces ?? []) {
                console.log(`      ${chalk.gray(`enforces ${clauseLabel(clauseFacts, clause)}`)}`);
            }
            if (rule.authority) {
                console.log(`      ${chalk.gray(`authority: ${rule.authority}`)}`);
            }
        }
        console.log();
    }

    // Built-in rules evaluate against the model but are not tailorable: a
    // RulePolicy references a rule by its `constraint def` name and these have
    // none. Listing them here is what makes this command's total reconcile
    // with `memo validate` — the two used to report different numbers because
    // only one of them knew these rules existed.
    if (!narrowed) {
        console.log(chalk.bold.cyan(`  BUILT-IN — not tailorable (${BUILTIN_RULES.length})`));
        for (const rule of BUILTIN_RULES) {
            console.log(`    ${severityIcon(rule.severity)} ${chalk.white(rule.id)} ${rule.name}`);
            console.log(`      ${chalk.gray(rule.description)}`);
        }
        console.log();
    }

    const disabled = filteredRules.filter(r => r.disposition !== 'enabled').length;
    const builtinShown = options?.category ? 0 : BUILTIN_RULES.length;
    console.log(chalk.gray(
        `  Total: ${filteredRules.length + builtinShown} rules`
        + ` (${filteredRules.length} tailorable`
        + (disabled > 0 ? `, ${disabled} tailored` : '')
        + (builtinShown > 0 ? `; ${builtinShown} built-in` : '')
        + ')'));
    console.log(chalk.gray('  Tailorable rules are the set a methodology governs (design section 10).'));
    for (const diagnostic of ruleDiagnostics) {
        console.log(chalk.yellow(`  [${diagnostic.code}] ${diagnostic.message}`));
    }
    // A rule that does not run for this project says so, with the reason: a rule
    // that is silently absent reads as one that passed.
    if (!narrowed && inactive.length > 0) {
        console.log(chalk.bold.cyan(`\n  NOT RUNNING IN THIS PROJECT (${inactive.length})`));
        for (const rule of inactive) {
            console.log(chalk.gray(`    ${rule.id} ${rule.typeName ?? ''} — ${rule.detail}`));
        }
    }
}

// ─── memo validate --explain-rule ──────────────────────────────────────────────────────

export async function rulesExplainCommand(
    ruleId: string,
    projectDir?: string,
    options?: { format?: RulesFormat }
): Promise<void> {
    const format = options?.format || 'text';
    const { ruleRegistry, constraints } = await loadRulesContext(projectDir);

    // Look up in registry first (catalog metadata), then in native constraint defs.
    const registryEntry = ruleRegistry?.getRule(ruleId);
    const constraint = constraints.find(c => c.id === ruleId);

    if (!registryEntry && !constraint) {
        console.error(chalk.red(`❌ Rule "${ruleId}" not found.`));
        process.exit(1);
    }

    if (format === 'json') {
        const payload = registryEntry ?? (constraint && { id: constraint.id, description: constraint.description, appliesTo: constraint.appliesToKind, severity: constraint.severity });
        console.log(JSON.stringify(payload, null, 2));
        return;
    }

    console.log(chalk.bold(`\n📏 Rule: ${ruleId}\n`));

    if (registryEntry) {
        console.log(`  ${chalk.cyan('Name:')}         ${registryEntry.name}`);
        console.log(`  ${chalk.cyan('Description:')}  ${registryEntry.description}`);
        console.log(`  ${chalk.cyan('Applies to:')}   ${registryEntry.appliesTo}`);
        console.log(`  ${chalk.cyan('Predicate:')}    ${registryEntry.predicate}`);
        console.log(`  ${chalk.cyan('Strength:')}     ${registryEntry.strength}`);
        console.log(`  ${chalk.cyan('Severity:')}     ${registryEntry.severity}`);
        console.log(`  ${chalk.cyan('Category:')}     ${registryEntry.category}`);
        console.log(`  ${chalk.cyan('Rationale:')}    ${registryEntry.rationaleText}`);
        console.log(`  ${chalk.cyan('Source:')}       ${registryEntry.file}`);

        // Show type-specific attributes
        const attrs = registryEntry.attributes;
        if (attrs['relationshipType']) {
            console.log(`  ${chalk.cyan('Relationship:')} ${attrs['relationshipType']}`);
            console.log(`  ${chalk.cyan('Min count:')}    ${attrs['minCount'] ?? '-'}`);
            console.log(`  ${chalk.cyan('Max count:')}    ${attrs['maxCount'] || 'unlimited'}`);
            console.log(`  ${chalk.cyan('Direction:')}    ${attrs['direction'] ?? 'any'}`);
            if (attrs['relatedKinds']) {
                console.log(`  ${chalk.cyan('Related:')}      ${attrs['relatedKinds']}`);
            }
        }
        if (attrs['targetAttribute']) {
            console.log(`  ${chalk.cyan('Attribute:')}    ${attrs['targetAttribute']}`);
        }
        if (attrs['standard']) {
            console.log(`  ${chalk.cyan('Standard:')}     ${attrs['standard']}`);
            console.log(`  ${chalk.cyan('Clause:')}       ${attrs['clause'] ?? '-'}`);
        }
        if (attrs['conditionAttribute']) {
            console.log(`  ${chalk.cyan('Condition:')}    ${attrs['conditionAttribute']} ${attrs['conditionOperator']} ${attrs['conditionValues']}`);
        }
    } else if (constraint) {
        console.log(`  ${chalk.cyan('Description:')}  ${constraint.description}`);
        console.log(`  ${chalk.cyan('Applies to:')}   ${constraint.appliesToKind}`);
        console.log(`  ${chalk.cyan('Severity:')}     ${constraint.severity}`);
        console.log(`  ${chalk.cyan('Source:')}       native constraint def`);
    }
}

