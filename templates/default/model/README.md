# Model layout

- **`model/` holds only SysML and Architect artifacts** (`.sysml`, viewpoint markdowns, and Architect metadata). Images, `.drawio` diagrams, spreadsheets, and other non-SysML reference files stay in `assets/`.
- **`model/sos/`** holds content spanning multiple systems: `clinical/`, `arch/` (operational, functional, logical, realization), `assurance/` (risk, cybersecurity, human_factors, traceability), `dhf/`, and `viewpoints/`.
- **`model/systems/<system>/`** holds one self-contained workspace per system, segregated by functional team:
  - `arch/`: `functional/`, `logical/`, `hardware/`, `software/`, `realization/`
  - `assurance/`: `requirements/`, `risk/`, `cybersecurity/`, `human_factors/`, `verification/`, `traceability/`
  - `dhf/`: system-scoped DHF documents, releases, and manifest overrides
  - `viewpoints/`: system-scoped diagrams and viewpoint books
- **`CODEOWNERS`** maps each functional team to its folders for parallel, conflict-free work.
