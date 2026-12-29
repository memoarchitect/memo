# @memoarchitect/risk

Risk management for MEMO models (ISO 14971): hazards, harms, risk controls, FMEA, essential performance and post-market surveillance. In SysML v2, part of [MEMO](https://memoarchitect.com/memo/).

`@memoarchitect/ontology` brings this package in together with the rest of MEMO, and most projects install that one. Install this package on its own if you need only this part, or if you extend it.

```bash
npm install @memoarchitect/risk
sysand add memoarchitect/memo-risk
```

Then import what you use in the model:

```sysml
public import memo_assurance_safety_risk::*;
```

It builds on [`diagrams`](https://www.npmjs.com/package/@memoarchitect/diagrams), [`documents`](https://www.npmjs.com/package/@memoarchitect/documents), [`standards`](https://www.npmjs.com/package/@memoarchitect/standards), which come with it.

[Documentation](https://memoarchitect.com/memo/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/risk) · [Issues](https://github.com/memoarchitect/memo/issues)

## License

MIT.
