---
id: model-health-report
title: Model Health and Completeness Report
category: Reports & Studies
standard: ISO 13485:2016
clauses: ["4.2.4", "7.3.5", "7.3.10", "21 CFR Part 820 §820.10(c)"]
required_for: ["CE", "FDA_510k", "FDA_PMA", "MDR"]
---

{{include:shared/snippets/document-control-header.md}}

{{toc}}

---

## 1. Purpose and Scope

This Model Health and Completeness Report summarizes the structural integrity, traceability coverage, and regulatory readiness of the **{{project.product}}** MEMO model prior to a formal Design Review (ISO 13485 §7.3.5, required by 21 CFR 820.10(c)) or DHF baseline freeze.

### 1.1 What Belongs in This Document
- Live inventory counts across architecture, requirements, risk management, SOUP, and verification model elements.
- Traceability link summaries (`allocatedTo`, `mitigates`, `dependsOnSoup`, `conformsTo`, `decides`).
- Model quality gate checklist (compiler/validator status, closure rules, orphan detection, and action items).

### 1.2 Explicitly Out of Scope (Where It Lives)
- **Detailed requirement-to-test pass/fail evidence** → *Verification and Validation Report* (`21cfr820/vv-report`).
- **Overall residual risk acceptability determination** → *Risk Management Report* (`iso-14971/rmr`).
- **Clause-by-clause standards conformance matrix** → *Standards Traceability Matrix* (`system/standards-traceability`).

---

## 2. Executive Health Summary

| Gate / Check | Status (Pass / Warn / Fail) | Owner | Notes / Action Item |
| --- | --- | --- | --- |
| **SysML Compilation & Validation (`memo toolchain check`)** | _TBD_ | _Systems Eng_ | _0 errors required for baseline_ |
| **Architecture-to-Requirements Coverage** | _TBD_ | _Systems Eng_ | _All SyRS/SRS/HRS allocated & satisfied_ |
| **Risk Control Closure (ISO 14971)** | _TBD_ | _Risk Mgr_ | _0 unmitigated hazards; all controls verified_ |
| **SOUP & SBOM Completeness (IEC 62304)** | _TBD_ | _SW Lead_ | _All SOUP versions & anomalies evaluated_ |
| **DHF Template Lint (`memo-architect dhf lint`)** | _TBD_ | _QA / RA_ | _0 template query or frontmatter findings_ |

---

## 3. Model Element Inventory

### 3.1 Architecture Elements

```memo-query
kind: [SystemOfSystems, System, Subsystem, LogicalComponent]
display: count
label: Logical & system elements
```

```memo-query
kind: [SoftwareSystem, SoftwareSubsystem, SoftwareModule, SoftwareComponent]
except: SOUPSoftwareModule
display: count
label: Software elements
```

```memo-query
kind: [HardwareSystem, HardwareSubsystem, HardwareAssembly, PhysicalAssembly, PhysicalSubassembly, HardwareComponent, PhysicalComponent]
display: count
label: Hardware & physical elements
```

### 3.2 Needs, Requirements, and Risk Elements

```memo-query
kind: Need
display: count
label: User needs
```

```memo-query
kind: Requirement
display: count
label: Requirements (SyRS / SRS / HRS)
```

```memo-query
kind: [Hazard, HazardousSituation, Harm]
except: CyberHazard
display: count
label: Hazards, situations, and harms
```

```memo-query
kind: RiskControlMeasure
except: CyberMitigation
display: count
label: Risk control measures
```

### 3.3 SOUP, Decisions, and Verification Evidence

```memo-query
kind: [SOUPSoftwareModule, OTSSoftwareModule]
display: count
label: SOUP / OTS software modules
```

```memo-query
kind: DesignDecision
display: count
label: Recorded design decisions
```

```memo-query
kind: TestRun
display: count
label: Verification test runs
```

---

## 4. Traceability Snapshot

### 4.1 Architecture Allocations

```memo-query
select: relationships
kind: allocatedTo
display: table
columns: source, source.kind, target, target.kind
sort: target
empty: "No AllocatedTo links defined."
```

### 4.2 Risk Control Mitigations

```memo-query
select: relationships
kind: mitigates
display: table
columns: source, source.kind, target, target.kind
sort: target
empty: "No Mitigates links defined."
```

### 4.3 Standards Conformance Coverage

```memo-query
select: relationships
kind: conformsTo
display: table
columns: source, source.kind, target.clauseNumber, target.title
sort: target.clauseNumber
empty: "No ConformsTo links defined."
```

---

## 5. Open Model Findings and Remediation Plan

| Finding ID | Category (Orphan / Unmitigated / Unverified / Schema / Naming) | Affected Element | Severity | Target Closure Milestone | Owner |
| --- | --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _Blocker / Major / Minor_ | _e.g., Design Freeze_ | _TBD_ |

---

## 6. Baseline Readiness Conclusion

_[Summarize whether the model meets phase-gate entry/exit criteria for the target milestone, or list blocking findings that must be resolved prior to approval.]_

---

{{include:shared/snippets/revision-history-table.md}}

{{include:shared/snippets/approval-block.md}}

{{include:shared/snippets/references-section.md}}

{{include:shared/snippets/attributions.md}}
