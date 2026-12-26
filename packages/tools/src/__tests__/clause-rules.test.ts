// ─── Rules written for clauses of ISO 14971, IEC 62304 and FDA guidance ──────
//
// The examples carry no ChangeRequest, no SOUP-with-gaps, no vulnerability
// assessment and no software item without units, so a rule over them runs on nothing there. This puts one of
// each, flawed and sound, in a copy of temperature-alarm and reads what
// `memo validate` reports.
// ─────────────────────────────────────────────────────────────────────────────

import { execFileSync } from 'node:child_process';
import { cpSync, mkdtempSync, realpathSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { describe, expect, it } from 'vitest';

import { EXAMPLES } from '../testing/compile-source.js';
const example = join(EXAMPLES, 'temperature-alarm');
const cli = resolve(__dirname, '../../lib/bin/memo.js');

const MODEL = `package org_lifecycle {
    private import ScalarValues::*;
    private import memo_core_enumerations::*;
    private import memo_core_common::*;
    private import memo_core_common::MemoIdentity;
    private import memo_architecture_implementation_software_structure::*;
    private import memo_artifacts_configuration_management::*;
    private import memo::*;

    part itemWithoutUnits : SoftwareModule {
        @MemoIdentity { :>> providedId = "T-001"; :>> label = "ItemWithoutUnits"; }
        attribute :>> moduleKind = ModuleKind::'item';
        attribute :>> safetyClass = SafetyClassKind::B;
    }
    part itemWithUnits : SoftwareModule {
        @MemoIdentity { :>> providedId = "T-002"; :>> label = "ItemWithUnits"; }
        attribute :>> moduleKind = ModuleKind::'item';
        attribute :>> safetyClass = SafetyClassKind::B;
        part unitOne : SoftwareModule {
            @MemoIdentity { :>> providedId = "T-003"; :>> label = "UnitOne"; }
            attribute :>> moduleKind = ModuleKind::unit;
            attribute :>> safetyClass = SafetyClassKind::B;
        }
    }
    part bareSoup : SOUPSoftwareModule {
        @MemoIdentity { :>> providedId = "T-004"; :>> label = "BareSoup"; }
        attribute :>> supplier = "vendor";
    }
    part bareOts : OTSSoftwareModule {
        @MemoIdentity { :>> providedId = "T-006"; :>> label = "BareOts"; }
        attribute :>> supplier = "vendor";
        part otsComponent : OTSSoftwareModule { @MemoIdentity { :>> providedId = "T-019"; :>> label = "OtsComponent"; } attribute :>> libraryName = "ots.component"; }
    }
    part identifiedSoup : SOUPSoftwareModule {
        @MemoIdentity { :>> providedId = "T-007"; :>> label = "IdentifiedSoup"; }
        attribute :>> supplier = "vendor";
    }
    part v1 : SOUPVersion {
        @MemoIdentity { :>> providedId = "T-008"; :>> label = "IdentifiedSoupV1"; }
        attribute :>> revision = "1.2.3";
        attribute :>> knownAnomalies = "none affecting the device";
    }
    #ReleaseOf dependency from v1 to identifiedSoup;
    part v2 : SOUPVersion {
        @MemoIdentity { :>> providedId = "T-009"; :>> label = "IdentifiedSoupV2"; }
        attribute :>> revision = "1.3.0";
        attribute :>> knownAnomalies = "none affecting the device";
    }
    #ReleaseOf dependency from v2 to identifiedSoup;
    part ots1 : SOUPVersion {
        @MemoIdentity { :>> providedId = "T-010"; :>> label = "UnreviewedVersion"; }
        attribute :>> revision = "1.0";
    }
    #ReleaseOf dependency from ots1 to bareOts;
    part ots2 : SOUPVersion {
        @MemoIdentity { :>> providedId = "T-011"; :>> label = "UnusedVersion"; }
        attribute :>> revision = "0.9";
    }
    #ReleaseOf dependency from ots2 to bareOts;
    part def ProjectSoup specializes OTSSoftwareModule { @MemoIdentity { :>> label = "ProjectSoup"; } attribute projectKey : String[0..1]; }
    part extendedSoup : ProjectSoup { @MemoIdentity { :>> providedId = "T-016"; :>> label = "ExtendedSoup"; } attribute :>> projectKey = "K-1"; }
    part productSoftware : SoftwareSystem {
        @MemoIdentity { :>> providedId = "T-012"; :>> label = "ProductSoftware"; }
        part subsystem : SoftwareSystem { @MemoIdentity { :>> providedId = "T-013"; :>> label = "Subsystem"; } }
    }
    connection : DependsOnSoup connect component ::> productSoftware.subsystem to soupItem ::> bareOts.otsComponent;
    part relA : ReleaseRecord {
        @MemoIdentity { :>> providedId = "T-014"; :>> label = "CompleteRelease"; }
        attribute :>> revision = "A";
        attribute :>> status = ElementStatusKind::released;
    }
    #ReleaseOf dependency from relA to productSoftware;
    #Contains dependency from relA to v1, ots1, plan_B;
    // Held elsewhere: the definition is on the list, and only a revision says the document exists.
    part docPlan : DocumentDefinition { @MemoIdentity { :>> providedId = "T-017"; :>> label = "Plan"; } attribute :>> documentNumber = "DOC-1"; }
    #InDesignHistoryOf dependency from docPlan to productSoftware;
    part plan_B : DocumentRevision {
        @MemoIdentity { :>> providedId = "T-018"; :>> label = "PlanRevB"; }
        attribute :>> revision = "B";
        attribute :>> status = ElementStatusKind::released;
        attribute :>> uri = "https://plm.example/DOC-1/B";
    }
    #ReleaseOf dependency from plan_B to docPlan;
    part relB : ReleaseRecord {
        @MemoIdentity { :>> providedId = "T-015"; :>> label = "IncompleteRelease"; }
        attribute :>> revision = "B";
        attribute :>> status = ElementStatusKind::released;
    }
    #ReleaseOf dependency from relB to productSoftware;
    #Contains dependency from relB to v1, v2, waived1, waivedBlank1;
    part waivedSoup : SOUPSoftwareModule {
        @MemoIdentity { :>> providedId = "T-020"; :>> label = "WaivedSoup"; }
        attribute :>> anomalyReviewRequired = false;
        attribute :>> riskAcceptance = "Writes a log that nothing reads during use.";
    }
    part waived1 : SOUPVersion { @MemoIdentity { :>> providedId = "T-021"; :>> label = "WaivedVersion"; } attribute :>> revision = "1"; }
    #ReleaseOf dependency from waived1 to waivedSoup;
    part waivedBlank : SOUPSoftwareModule {
        @MemoIdentity { :>> providedId = "T-022"; :>> label = "WaivedWithoutReason"; }
        attribute :>> anomalyReviewRequired = false;
    }
    part waivedBlank1 : SOUPVersion { @MemoIdentity { :>> providedId = "T-023"; :>> label = "WaivedWithoutReasonVersion"; } attribute :>> revision = "1"; }
    #ReleaseOf dependency from waivedBlank1 to waivedBlank;
    item judged : Vulnerability { @MemoIdentity { :>> providedId = "T-024"; :>> label = "JudgedVulnerability"; } attribute :>> cveReference = "CVE-0000-0001"; ref :>> affectedElement = v1; }
    item unjudged : Vulnerability { @MemoIdentity { :>> providedId = "T-025"; :>> label = "UnjudgedVulnerability"; } }
    connection : AssessesVulnerability connect absentCode to judged;
    connection : AssessesSoftware connect absentCode to v1;
    part absentCode : VulnerabilityAssessment { @MemoIdentity { :>> providedId = "T-026"; :>> label = "ReasonGiven"; } attribute :>> exploitabilityStatus = ExploitabilityStatusKind::notAffected; attribute :>> notAffectedReason = NotAffectedReasonKind::vulnerableCodeNotPresent; }
    part looking : VulnerabilityAssessment { @MemoIdentity { :>> providedId = "T-027"; :>> label = "StillInvestigating"; } attribute :>> exploitabilityStatus = ExploitabilityStatusKind::underInvestigation; }
    part noReason : VulnerabilityAssessment { @MemoIdentity { :>> providedId = "T-028"; :>> label = "NoReasonGiven"; } attribute :>> exploitabilityStatus = ExploitabilityStatusKind::notAffected; }
    part noAction : VulnerabilityAssessment { @MemoIdentity { :>> providedId = "T-029"; :>> label = "NoActionGiven"; } attribute :>> exploitabilityStatus = ExploitabilityStatusKind::affected; }
    part fixedIn : VulnerabilityAssessment { @MemoIdentity { :>> providedId = "T-030"; :>> label = "FixedVersionGiven"; } attribute :>> exploitabilityStatus = ExploitabilityStatusKind::fixed; attribute :>> fixedInVersion = "1.3.0"; }
    action sortReadings : ComponentFunction {
        @MemoIdentity { :>> providedId = "T-031"; :>> label = "SortReadings"; }
        perform tracedCall;
        perform callWithoutVersion;
        perform callToItem;
    }
    allocate sortReadings to identifiedSoup;
    action ownFunction : ComponentFunction { @MemoIdentity { :>> providedId = "T-032"; :>> label = "OwnFunction"; } perform callFromOwnFunction; }
    allocate ownFunction to itemWithUnits;
    action tracedCall : APICall { @MemoIdentity { :>> providedId = "T-033"; :>> label = "TracedCall"; } }
    #CallsVersion dependency from tracedCall to v1, v2;
    action callWithoutVersion : APICall { @MemoIdentity { :>> providedId = "T-034"; :>> label = "CallWithoutVersion"; } }
    action callToItem : APICall { @MemoIdentity { :>> providedId = "T-035"; :>> label = "CallToItem"; } }
    #CallsVersion dependency from callToItem to identifiedSoup;
    action callWithoutFunction : APICall { @MemoIdentity { :>> providedId = "T-036"; :>> label = "CallWithoutFunction"; } }
    #CallsVersion dependency from callWithoutFunction to v1;
    action callFromOwnFunction : APICall { @MemoIdentity { :>> providedId = "T-037"; :>> label = "CallFromOwnFunction"; } }
    #CallsVersion dependency from callFromOwnFunction to v1;
    part unrecordedChange : ChangeRequest {
        @MemoIdentity { :>> providedId = "T-005"; :>> label = "UnrecordedChange"; }
        attribute :>> changeType = ChangeTypeKind::corrective;
    }
}
`;

function run(root: string, args: string[], flags: string[]): string {
    try {
        return execFileSync(process.execPath, [cli, ...args, ...flags], { cwd: root, encoding: 'utf8', env: process.env });
    } catch (error) {
        return String((error as { stdout?: string }).stdout ?? '');
    }
}

function clauseRules(name: string, flags: string[]): void {
    // Always registered: without a configured compiler it reports as skipped, not as an empty file.
    describe(`the clause rules, through ${name}`, () => {
        it('flag what is missing and not what is there', () => {
            const root = realpathSync(mkdtempSync(join(tmpdir(), 'memo-clause-rules-')));
            try {
                cpSync(example, root, { recursive: true, filter: source => !source.includes(`${example}/.memo`) });
                writeFileSync(join(root, 'model/catalog/org_lifecycle.sysml'), MODEL);
                const report = run(root, ['validate', '.'], flags);
                const flagged = (rule: string, label: string) => report.includes(`[${rule}] `) && new RegExp(`\\[${rule}\\] [A-Za-z]+/${label}:`).test(report);

                expect(flagged('CR-MED-018', 'ItemWithoutUnits')).toBe(true);
                expect(flagged('CR-MED-018', 'ItemWithUnits')).toBe(false);
                // An OTS module is SOUP (IEC 62304 §3.29), so the SOUP rules reach it.
                for (const label of ['BareSoup', 'BareOts']) expect(flagged('CR-MED-017', label)).toBe(true);
                expect(flagged('CR-MED-016', 'BareSoup')).toBe(true);
                // A project's own SOUP kind is not an item; the items typed by it are judged.
                for (const rule of ['CR-MED-016', 'CR-MED-017', 'CR-MED-020', 'CR-MED-021']) {
                    expect(flagged(rule, 'ProjectSoup')).toBe(false);
                    expect(flagged(rule, 'ExtendedSoup')).toBe(true);
                }
                // An item can state that its anomaly list is not reviewed, if it says why.
                expect(flagged('CR-MED-015', 'WaivedVersion')).toBe(false);
                expect(flagged('CR-MED-015', 'WaivedWithoutReasonVersion')).toBe(true);
                // A component is identified, classified and versioned with the SOUP item that holds it.
                for (const rule of ['CR-MED-016', 'CR-MED-017', 'CR-MED-020', 'CR-MED-021', 'CR-ONT-114', 'CR-ONT-117']) expect(flagged(rule, 'OtsComponent')).toBe(false);
                // The anomaly list is judged per version, and only for a version a release contains.
                expect(flagged('CR-MED-015', 'UnreviewedVersion')).toBe(true);
                for (const label of ['UnusedVersion', 'IdentifiedSoupV1']) expect(flagged('CR-MED-015', label)).toBe(false);
                // A release contains a version of each SOUP item its system depends on, or depends on a component of, and one version of each,
                // and a revision of each document in its design history.
                for (const rule of ['CR-MED-114', 'CR-MED-115', 'CR-MED-116']) {
                    expect(flagged(rule, 'CompleteRelease')).toBe(false);
                    expect(flagged(rule, 'IncompleteRelease')).toBe(true);
                }
                expect(flagged('CR-MED-016', 'IdentifiedSoup')).toBe(false);
                for (const rule of ['CR-MED-019', 'CR-MED-025', 'CR-MED-026']) expect(flagged(rule, 'UnrecordedChange')).toBe(true);
                // A vulnerability is judged, and a judgement says why.
                expect(flagged('CR-MED-042', 'UnjudgedVulnerability')).toBe(true);
                expect(flagged('CR-MED-042', 'JudgedVulnerability')).toBe(false);
                for (const label of ['NoReasonGiven', 'NoActionGiven']) expect(flagged('CR-MED-043', label)).toBe(true);
                for (const label of ['ReasonGiven', 'StillInvestigating', 'FixedVersionGiven']) expect(flagged('CR-MED-043', label)).toBe(false);
                // An API call names a SOUP version, and a function allocated to a SOUP item performs it.
                expect(report).not.toMatch(/\[[A-Z-]+\d+\] [A-Za-z]+\/TracedCall:/);
                for (const label of ['CallWithoutVersion', 'CallToItem', 'CallWithoutFunction', 'CallFromOwnFunction']) expect(flagged('CR-MED-117', label)).toBe(true);
                // The temperature-alarm hazard reaches a hazardous situation now, so the rule is quiet about it.
                expect(report).not.toMatch(/\[CR-MED-005\] Hazard\/Undetected temperature deviation/);
            } finally {
                rmSync(root, { recursive: true, force: true });
            }
        }, 240_000);
    });
}

clauseRules(process.env.MEMO_TOOLCHAIN_COMPILER!, [`--toolchain.compiler=${process.env.MEMO_TOOLCHAIN_COMPILER}`]);
