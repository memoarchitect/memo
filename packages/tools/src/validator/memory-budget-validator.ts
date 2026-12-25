// ─── Memory budget vs. device capacity validator (AR-MEM-001) ────────────────
//
// Sums `SoftwareComponent.memoryBudget` across every `MemoryBinding` targeting
// a `MemoryDevice` and compares the total against `MemoryDevice.capacityMB`.
// An overrun fails naming both figures and the contributing components.
// ─────────────────────────────────────────────────────────────────────────────

import type { MemoElement, MemoModel } from '../model/semantic.js';
import type { Violation } from './types.js';

export const MEMORY_BUDGET_RULE_ID = 'AR-MEM-001';

const UNIT_TO_MB: Record<string, number> = {
    b: 1 / (1024 * 1024),
    byte: 1 / (1024 * 1024),
    bytes: 1 / (1024 * 1024),
    kb: 1 / 1000,
    kib: 1 / 1024,
    mb: 1,
    mib: 1,
    gb: 1000,
    gib: 1024,
    tb: 1_000_000,
    tib: 1024 * 1024,
};

/** Parse a plain number or storage quantity (`96`, `96.0 [MB]`, `1 [GB]`, `512 [KB]`) into megabytes. */
export function parseMegabytes(raw: string | undefined): number | undefined {
    if (!raw) return undefined;
    const trimmed = raw.trim();
    if (!trimmed) return undefined;
    const quantity = /^([-+]?\d+(?:\.\d+)?(?:[eE][-+]?\d+)?)\s*(?:\[\s*([^\]]+?)\s*\]|\s+([A-Za-z]+))?$/.exec(trimmed);
    if (!quantity) return undefined;
    const num = Number(quantity[1]);
    if (!Number.isFinite(num)) return undefined;
    const unitRaw = (quantity[2] ?? quantity[3] ?? 'mb').trim().toLowerCase().replace(/^mebi\*/, 'mi').replace(/^mega\*/, 'm');
    const factor = UNIT_TO_MB[unitRaw] ?? (unitRaw.endsWith('b') ? UNIT_TO_MB[unitRaw] : undefined);
    if (factor === undefined) return undefined;
    return num * factor;
}

/** Read an attribute from an element, or from the definition it is typed by if unset on the usage. */
function readBudgetAttribute(model: MemoModel, element: MemoElement, key: string): string | undefined {
    if (element.attributes?.[key]) return element.attributes[key];
    const usageType = element.attributes?.usageType;
    if (!usageType) return undefined;
    const def = model.elements.get(usageType)
        ?? [...model.elements.values()].find(e => e.isDefinition && (e.shortName === usageType || e.id.endsWith(`::${usageType}`)));
    return def?.attributes?.[key];
}

function formatMB(value: number): string {
    return Number.isInteger(value) ? `${value} MB` : `${Number(value.toFixed(2))} MB`;
}

export function validateMemoryBudgets(model: MemoModel): Violation[] {
    const bindingsByDevice = new Map<string, MemoElement[]>();
    for (const rel of model.relationships) {
        const type = rel.type.toLowerCase();
        if (type !== 'memorybinding' && type !== 'memory_binding') continue;
        const sw = model.elements.get(rel.sourceId);
        const device = model.elements.get(rel.targetId);
        if (!sw || !device) continue;
        if (device.provenance?.declaration.origin === 'dependency') continue;
        const list = bindingsByDevice.get(device.id) ?? [];
        list.push(sw);
        bindingsByDevice.set(device.id, list);
    }

    const violations: Violation[] = [];
    for (const [deviceId, components] of bindingsByDevice) {
        const device = model.elements.get(deviceId);
        if (!device) continue;
        const capacityMB = parseMegabytes(readBudgetAttribute(model, device, 'capacityMB'));
        if (capacityMB === undefined || capacityMB <= 0) continue;

        let totalMB = 0;
        const breakdown: string[] = [];
        for (const sw of components) {
            const budgetMB = parseMegabytes(readBudgetAttribute(model, sw, 'memoryBudget'));
            if (budgetMB === undefined) continue;
            totalMB += budgetMB;
            breakdown.push(`${sw.name}: ${formatMB(budgetMB)}`);
        }

        if (totalMB > capacityMB) {
            violations.push({
                ruleId: MEMORY_BUDGET_RULE_ID,
                severity: 'error',
                elementId: device.id,
                elementKind: device.kind,
                elementName: device.name,
                layer: device.layer,
                description: `Memory device "${device.name}" has capacity ${formatMB(capacityMB)}, but bound software components require ${formatMB(totalMB)} (${breakdown.join(', ')})`,
            });
        }
    }
    return violations;
}
