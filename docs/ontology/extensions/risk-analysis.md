# Risk analysis extension

This extension is part of the ontology now. Essential performance, clinical adverse events, clinical study hazards and post-market signals are described in [Safety and risk](../safety-risk.md), and `import memo::*` brings them in.

The package `@memoarchitect/extension-risk-analysis` is deprecated. It declares nothing and keeps `import memo_extension_risk_analysis::*` working. `memo migrate-packages` replaces the import and removes the dependency.
