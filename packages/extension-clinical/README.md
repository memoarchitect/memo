# @memoarchitect/extension-clinical

Clinical procedures for [MEMO](https://memoarchitect.com/memo/) models, in SysML v2: procedures as use cases with their workflows, scenarios, steps, instruments and target anatomy.

Install it from npm or from Sysand, whichever your project uses. It is part of the MEMO ontology: `import memo::*` brings it in. On its own it depends on the operational layer and on `extension-anatomy-base`.

```bash
npm install @memoarchitect/extension-clinical
sysand add memoarchitect/memo-extension-clinical
```

Then import it in the model:

```sysml
public import memo_extension_clinical::*;
```

[Documentation](https://memoarchitect.com/memo/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/extension-clinical) · [Issues](https://github.com/memoarchitect/memo/issues)

## License

MIT. It depends on `@memoarchitect/extension-anatomy`, whose anatomy is derived from the Foundational Model of Anatomy under CC BY 4.0.
