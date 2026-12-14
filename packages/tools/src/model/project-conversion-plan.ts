// ─── Restructuring a project into the native layout ─────────────────────────
//
// The conversion plan as a project is converted: the plan, with the reusable
// packages' viewpoints indexed so the project's viewpoint folders line up with
// the ontology's, and the plan as a machine-readable report.
// ─────────────────────────────────────────────────────────────────────────────

import { readFileSync } from 'node:fs';
import { discoverLibraryRoots } from './native-project.js';
import { planConversion, readSourceFacts, type ConversionPlan, type PlanOptions } from './project-conversion.js';
import { findSysmlFiles } from './sysml-files.js';

/**
 * Index the viewpoint usages the reusable packages declare.
 *
 * A view says which viewpoint governs it; the conversion needs to know where
 * that viewpoint's own source lives so the project's `viewpoints/<group>/`
 * directory lines up with the ontology's. This reads the resolvable library
 * roots directly rather than going through full project resolution, because a
 * pre-conversion project may have no entrypoint to resolve from — which is
 * precisely the state the command exists to fix.
 */
function indexReusableViewpoints(projectRoot: string): PlanOptions {
    const viewpointDeclarations = new Map<string, string>();
    const viewpointPackages = new Map<string, string>();

    for (const root of discoverLibraryRoots(projectRoot)) {
        for (const file of findSysmlFiles(root.sysmlDir)) {
            let text: string;
            try { text = readFileSync(file, 'utf-8'); } catch { continue; }
            const facts = readSourceFacts(text);
            for (const usage of facts.viewpointUsages) {
                if (viewpointDeclarations.has(usage)) continue;
                viewpointDeclarations.set(usage, file);
                if (facts.packageName) viewpointPackages.set(usage, facts.packageName);
            }
        }
    }
    return { viewpointDeclarations, viewpointPackages };
}

/** Plan the conversion of the project at `projectRoot`, its reusable viewpoints indexed. */
export function planProjectConversion(projectRoot: string, options: { normalizeNames?: boolean } = {}): ConversionPlan {
    return planConversion(projectRoot, { ...indexReusableViewpoints(projectRoot), normalizeNames: options.normalizeNames });
}

/** The plan as JSON: what moves, what is rewritten or created, and what clashes. */
export function conversionPlanReport(plan: ConversionPlan) {
    return {
        projectRoot: plan.projectRoot,
        projectPrefix: plan.projectPrefix,
        alreadyConverted: plan.alreadyConverted,
        changes: plan.changes.map(c => ({
            from: c.from, to: c.to,
            fromPackage: c.fromPackage, toPackage: c.toPackage,
            rewritten: c.content !== undefined,
            reasons: c.reasons,
        })),
        newFiles: plan.newFiles.map(f => ({ path: f.path, reason: f.reason })),
        removals: plan.removals,
        packageRenames: Object.fromEntries(plan.packageRenames),
        collisions: plan.collisions,
        warnings: plan.warnings,
    };
}
