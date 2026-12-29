# @memoarchitect/logical

Logical layer of the MEMO ontology: systems, subsystems, components, interfaces, states and behavior trees. In SysML v2, part of [MEMO](https://memoarchitect.com/memo/).

`@memoarchitect/ontology` brings this package in together with the rest of MEMO, and most projects install that one. Install this package on its own if you need only this part, or if you extend it.

```bash
npm install @memoarchitect/logical
sysand add memoarchitect/memo-logical
```

Then import what you use in the model:

```sysml
public import memo_architecture_logical::*;
```

It builds on [`functional`](https://www.npmjs.com/package/@memoarchitect/functional), which comes with it.

[Documentation](https://memoarchitect.com/memo/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/logical) · [Issues](https://github.com/memoarchitect/memo/issues)

## License

MIT. The AADL library in `externals/` is unchanged and under CC BY-ND 4.0; see its NOTICE.
