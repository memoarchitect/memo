# Patient warmer

A small MEMO model to query from Python. It holds a hardware system with typed ports, two software modules, three requirements and a risk trace.

- `model/methodology/project.sysml` selects the methodology and imports the model.
- `model/catalog/` holds the canonical model elements.
- `model/catalog/viewpoints/` holds a diagram view of that catalog.
- `analysis/` holds the starter scripts, and `analysis/expected/` what each one prints.

Two gaps are left in on purpose, so that a query has something to find: a hazard with no risk control, and a requirement that nothing satisfies. `memo validate` reports both, with warnings about what a model this small leaves out.

## Run the scripts

Each script needs Python 3 and no other Python package. It reads the model through `memo_model.py`, which ships in `@memoarchitect/tools`. The page "Query a model from Python" in the MEMO documentation explains the setup.

## Read in Architect

Open **Books → Patient warmer overview**.
