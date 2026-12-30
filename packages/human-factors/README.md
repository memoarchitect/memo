# @memoarchitect/human-factors

Human factors for MEMO models (IEC 62366-1): critical tasks, use errors and hazard-related use scenarios. In SysML v2, part of [MEMO](https://memoarchitect.com/memo/).

`@memoarchitect/ontology` brings this package in together with the rest of MEMO, and most projects install that one. Install this package on its own if you need only this part, or if you extend it.

```bash
npm install @memoarchitect/human-factors
sysand add memoarchitect/memo-human-factors
```

Then import what you use in the model:

```sysml
public import memo_assurance_human_factors::*;
```

It builds on [`operational`](https://www.npmjs.com/package/@memoarchitect/operational), which comes with it.

[Documentation](https://memoarchitect.com/memo/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/human-factors) · [Issues](https://github.com/memoarchitect/memo/issues)

## License

MIT.
