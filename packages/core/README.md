# @memoarchitect/core

Basic elements every MEMO package builds on: identity, relationships, consistency rules, terms, units and quantities. In SysML v2, part of [MEMO](https://memoarchitect.com/memo/).

`@memoarchitect/ontology` brings this package in together with the rest of MEMO, and most projects install that one. Install this package on its own if you need only this part, or if you extend it.

```bash
npm install @memoarchitect/core
sysand add memoarchitect/memo-core
```

Then import what you use in the model:

```sysml
public import memo_core_elements::*;
```

It builds on no other package.

[Documentation](https://memoarchitect.com/memo/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/core) · [Issues](https://github.com/memoarchitect/memo/issues)

## License

MIT. Parts of `src/foundation/core/elements` are under Apache 2.0.
