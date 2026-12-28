# Next version

Not published yet.

## Document templates

- **ISO 14971 documents include cybersecurity.** The hazard analysis, the FMEA, the fault tree analysis, the risk matrix, the benefit-risk analysis, and the risk management plan and report list `CyberHazard`, `CyberRisk` and `CyberMitigation` elements with the others. A `kind` column shows which is which. Threats and attack paths stay in the threat model. Totals and tables in these documents can grow.
- **Tables of ports are grouped by component.** This covers 14 tables in the interface, architecture, hardware, software and usability documents and the FMEA. The vulnerability assessment lists its components first, then their interfaces and ports in groups. Grouping needs the next version of MEMO Architect: 1.1.0 puts all rows in one group named "Other".

## Sysand archives

- **`memo-ontology` resolves without the default methodology.** Its `memo` package named the methodology's packages, which are in the archive `memo-methodology-default`, so Sysand reported 14 names that it could not find. The archive no longer names them. In a project that uses the archives, `import memo::*` gives the ontology only, and `memo::methodology` is not available: import the methodology's packages by name, such as `memo_methodology_core::*`. The npm package does not change.
- **The build checks each archive with only the archives it depends on**, as Sysand does. `memo toolchain check --library <dir...>` resolves names in the given directories only.
- **AADL library:** Sysand still reports eight errors in it, for the word `standard` in `standard library package`. The files are unmodified copies under CC BY-ND 4.0, which does not allow sharing changed ones.
