# @memoarchitect/operational

Operational layer of the MEMO ontology: use contexts, users, use cases, workflows, scenarios and steps, with the system as a black box. In SysML v2, part of [MEMO](https://memoarchitect.com/memo/).

`@memoarchitect/ontology` brings this package in together with the rest of MEMO, and most projects install that one. Install this package on its own if you need only this part, or if you extend it.

```bash
npm install @memoarchitect/operational
sysand add memoarchitect/memo-operational
```

Then import what you use in the model:

```sysml
public import memo_architecture_operational_use_cases::*;
```

It builds on [`diagrams`](https://www.npmjs.com/package/@memoarchitect/diagrams), [`documents`](https://www.npmjs.com/package/@memoarchitect/documents), [`standards`](https://www.npmjs.com/package/@memoarchitect/standards), which come with it.

[Documentation](https://memoarchitect.com/memo/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/operational) · [Issues](https://github.com/memoarchitect/memo/issues)

## License

MIT.
