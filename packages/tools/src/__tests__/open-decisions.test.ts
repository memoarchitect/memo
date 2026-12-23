// ─── Ontology & rule decisions: threat mitigation, BT.CPP, state-function, ──
// ─── LeadsToHarm, Contains, logical containment, Derives label, data items, ──
// ─── and compiler version locking.                                          ──
// ─────────────────────────────────────────────────────────────────────────────

import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { describe, expect, it } from 'vitest';
import { readLockFile } from '../model/lock.js';
import { compilerDrift } from '../model/pinned.js';
import { flaggedBy, rulesCompilers, validateWithFixture } from './helpers/rule-fixture.js';

const FIXTURE = `package fixture_open_decisions {
    private import memo::*;

    // 1. Threat mitigation (CR-MED-040): mitigated threat passes; unmitigated threat fails even with derived requirement.
    part asset1 : CybersecurityAsset;
    part threatMitigated : Threat;
    part threatUnmitigated : Threat;
    part ctrl1 : CyberMitigation;
    requirement secReq1 : SecurityRequirement;
    requirement secReq2 : SecurityRequirement;
    connection : ThreatenedBy connect asset1 to threatMitigated;
    connection : ThreatenedBy connect asset1 to threatUnmitigated;
    connection : DerivesCyberRequirement connect threatMitigated to secReq1;
    connection : DerivesCyberRequirement connect threatUnmitigated to secReq2;
    connection : Mitigates connect ctrl1 to threatMitigated;

    // 2 & 5. LogicalComponent containing StateMachine, BehaviorTree (BehaviorTree.CPP), and IsolationBoundary (CR-ONT-078),
    // with InvokesFunction connecting state and BT leaf node to functions (not performs).
    action fnDeliver : SystemFunction;
    action fnCheckBattery : SystemFunction;
    part sysComp : LogicalComponent {
        state smMode : StateMachine {
            state delivering;
        }
        action btControl : BehaviorTree {
            attribute :>> treeId = "InfusionTree";
            attribute :>> tickRateHz = 10.0;
            action rootSeq : BehaviorTreeControlNode {
                attribute :>> controlKind = BehaviorTreeControlKind::sequence;
                action retryCheck : BehaviorTreeDecoratorNode {
                    attribute :>> decoratorKind = BehaviorTreeDecoratorKind::retryUntilSuccessful;
                    attribute :>> numAttempts = 3;
                    action condBattery : BehaviorTreeConditionNode {
                        attribute :>> registrationName = "CheckBattery";
                    }
                }
                action actDeliver : BehaviorTreeActionNode {
                    attribute :>> registrationName = "DeliverDose";
                    attribute :>> isStateful = true;
                }
            }
        }
        part isoBound : IsolationBoundary {
            attribute :>> boundaryKind = "process";
        }
        part innerComp : LogicalComponent;
    }
    connection : InvokesFunction connect sysComp.smMode.delivering to fnDeliver;
    connection : InvokesFunction connect sysComp.btControl.rootSeq.actDeliver to fnDeliver;
    connection : InvokesFunction connect sysComp.btControl.rootSeq.retryCheck.condBattery to fnCheckBattery;
    connection : ContainsPart connect sysComp.isoBound to sysComp.innerComp;

    // 3. HazardousSituation -> Harm via LeadsToHarm (CR-MED-006).
    item hz1 : Hazard;
    item hsLinked : HazardousSituation;
    item hsTracedOnly : HazardousSituation;
    item harm1 : Harm;
    connection : TracesRisk connect hz1 to hsLinked;
    connection : TracesRisk connect hz1 to hsTracedOnly;
    connection : LeadsToHarm connect hsLinked to harm1;
    connection : TracesRisk connect hsTracedOnly to harm1;

    // 9. Data-carrying item keeps unit/encoding/timestampRequired.
    item measuredFlow : LogicalExchangeItem {
        attribute :>> unit = "mL/h";
        attribute :>> encoding = "IEEE-754";
        attribute :>> timestampRequired = true;
    }
}
`;

for (const { name, flags } of rulesCompilers) {
    describe(`Ontology decisions, through ${name}`, () => {
        it('enforces threat mitigation, LeadsToHarm, logical containment of SM/BT/boundaries, and InvokesFunction', () => {
            const report = validateWithFixture('fixture_open_decisions', FIXTURE, flags);
            expect(flaggedBy(report, 'CR-MED-040')).toEqual(['threatUnmitigated']);
            expect(flaggedBy(report, 'CR-MED-006')).toEqual(['hsTracedOnly']);
            expect(flaggedBy(report, 'CR-ONT-078')).toEqual([]);
            expect(flaggedBy(report, 'CR-ONT-068')).toEqual([]);
        }, 240_000);
    });
}

describe('Lockfile compiler recording and drift', () => {
    it('reads compiler id and version from memo.lock.yaml and detects drift', () => {
        const dir = mkdtempSync(join(tmpdir(), 'memo-lock-compiler-'));
        try {
            writeFileSync(join(dir, 'memo.lock.yaml'), [
                'ontology: "@memoarchitect/ontology"',
                'version: "0.9.0"',
                'lockedAt: "2026-12-23"',
                'compiler:',
                '  id: "sysml-toolkit"',
                '  version: "0.4.1"',
                'packages:',
                '  - name: "@memoarchitect/ontology"',
                '    version: "0.9.0"',
                '    type: "ontology"',
                '    checksum: "abc"',
                '',
            ].join('\n'));
            const lock = readLockFile(dir);
            expect(lock?.compiler).toEqual({ id: 'sysml-toolkit', version: '0.4.1' });
            expect(compilerDrift(dir, { id: 'sysml-toolkit', version: '0.4.1' })).toBeUndefined();
            expect(compilerDrift(dir, { id: 'sysml-toolkit', version: '0.5.0' })).toEqual({
                locked: { id: 'sysml-toolkit', version: '0.4.1' },
                used: { id: 'sysml-toolkit', version: '0.5.0' },
            });
            expect(compilerDrift(dir, { id: 'syside', version: '1.0.0' })).toEqual({
                locked: { id: 'sysml-toolkit', version: '0.4.1' },
                used: { id: 'syside', version: '1.0.0' },
            });
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    });
});
