# @memoarchitect/documents

Document basics of the MEMO ontology: controlled artifacts, document sections, glossary and tracing to the clauses of a standard. In SysML v2, part of [MEMO](https://memoarchitect.com/memo/).

`@memoarchitect/ontology` brings this package in together with the rest of MEMO, and most projects install that one. Install this package on its own if you need only this part, or if you extend it.

```bash
npm install @memoarchitect/documents
sysand add memoarchitect/memo-documents
```

Then import what you use in the model:

```sysml
public import memo_artifacts_core::*;
```

It builds on [`core`](https://www.npmjs.com/package/@memoarchitect/core), which comes with it.

[Documentation](https://memoarchitect.com/memo/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/documents) · [Issues](https://github.com/memoarchitect/memo/issues)

## License

MIT.
