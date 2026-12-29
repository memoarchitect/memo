# @memoarchitect/architecture

What spans the five layers of the MEMO ontology: architecture decisions, variants and allocation. In SysML v2, part of [MEMO](https://memoarchitect.com/memo/).

`@memoarchitect/ontology` brings this package in together with the rest of MEMO, and most projects install that one. Install this package on its own if you need only this part, or if you extend it.

```bash
npm install @memoarchitect/architecture
sysand add memoarchitect/memo-architecture
```

Then import what you use in the model:

```sysml
public import memo_architecture_decisions::*;
```

It builds on [`realization`](https://www.npmjs.com/package/@memoarchitect/realization), which comes with it.

[Documentation](https://memoarchitect.com/memo/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/architecture) · [Issues](https://github.com/memoarchitect/memo/issues)

## License

MIT.
