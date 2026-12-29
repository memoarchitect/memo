# @memoarchitect/requirements

Requirements for MEMO models: needs, requirements and what they are derived from and satisfied by. In SysML v2, part of [MEMO](https://memoarchitect.com/memo/).

`@memoarchitect/ontology` brings this package in together with the rest of MEMO, and most projects install that one. Install this package on its own if you need only this part, or if you extend it.

```bash
npm install @memoarchitect/requirements
sysand add memoarchitect/memo-requirements
```

Then import what you use in the model:

```sysml
public import memo_assurance_requirements::*;
```

It builds on [`operational`](https://www.npmjs.com/package/@memoarchitect/operational), which comes with it.

[Documentation](https://memoarchitect.com/memo/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/requirements) · [Issues](https://github.com/memoarchitect/memo/issues)

## License

MIT.
