# @memoarchitect/realization

Realization layer of the MEMO ontology: deployment, physical parts and middleware. In SysML v2, part of [MEMO](https://memoarchitect.com/memo/).

`@memoarchitect/ontology` brings this package in together with the rest of MEMO, and most projects install that one. Install this package on its own if you need only this part, or if you extend it.

```bash
npm install @memoarchitect/realization
sysand add memoarchitect/memo-realization
```

Then import what you use in the model:

```sysml
public import memo_architecture_realization::*;
```

It builds on [`implementation`](https://www.npmjs.com/package/@memoarchitect/implementation), which comes with it.

[Documentation](https://memoarchitect.com/memo/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/realization) · [Issues](https://github.com/memoarchitect/memo/issues)

## License

MIT.
