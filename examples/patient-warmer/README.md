# Patient warmer

A small MEMO model to query from Python. It holds a hardware system with typed ports, two software modules, three requirements and a risk trace.

- `package.json` lists the MEMO packages the model uses. Run `npm install` to get them.
- `model/methodology/project.sysml` selects the methodology and imports the model.
- `model/systems/patient_warmer/arch/` holds the model elements.
- `model/systems/patient_warmer/viewpoints/` holds a diagram view.
- `analysis/` holds the starter scripts, and `analysis/expected/` what each one prints.

Two gaps are left in on purpose, so that a query has something to find: a hazard with no risk control, and a requirement that nothing satisfies. `memo validate` reports both, with warnings about what a model this small leaves out.

## Run the scripts

Each script needs Python 3 and no other Python package. It reads the model through `memo_model.py`, which ships in `@memoarchitect/tools`. The page "Query a model from Python" in the MEMO documentation explains the setup.

## Read in Architect

Open **Books → Patient warmer overview**.
