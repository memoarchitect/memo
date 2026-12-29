# @memoarchitect/verification

Verification and validation for MEMO models: test workflows, cases, evidence and coverage. In SysML v2, part of [MEMO](https://memoarchitect.com/memo/).

`@memoarchitect/ontology` brings this package in together with the rest of MEMO, and most projects install that one. Install this package on its own if you need only this part, or if you extend it.

```bash
npm install @memoarchitect/verification
sysand add memoarchitect/memo-verification
```

Then import what you use in the model:

```sysml
public import memo_assurance_verification_validation::*;
```

It builds on [`functional`](https://www.npmjs.com/package/@memoarchitect/functional), [`requirements`](https://www.npmjs.com/package/@memoarchitect/requirements), which come with it.

[Documentation](https://memoarchitect.com/memo/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/verification) · [Issues](https://github.com/memoarchitect/memo/issues)

## License

MIT.
