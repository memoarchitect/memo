# @memoarchitect/standards

The standards MEMO models are checked against, with their clauses: ISO 14971, IEC 62304, IEC 62366-1, ISO 13485, FDA cybersecurity and others. In SysML v2, part of [MEMO](https://memoarchitect.com/memo/).

`@memoarchitect/ontology` brings this package in together with the rest of MEMO, and most projects install that one. Install this package on its own if you need only this part, or if you extend it.

```bash
npm install @memoarchitect/standards
sysand add memoarchitect/memo-standards
```

Then import what you use in the model:

```sysml
public import memo_artifacts_standards_iso_14971::*;
```

It builds on [`documents`](https://www.npmjs.com/package/@memoarchitect/documents), which comes with it.

[Documentation](https://memoarchitect.com/memo/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/standards) · [Issues](https://github.com/memoarchitect/memo/issues)

## License

MIT.
