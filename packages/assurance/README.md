# @memoarchitect/assurance

What spans the disciplines of the MEMO ontology: traceability rules, change control, releases of regulated devices and clinical evaluation. In SysML v2, part of [MEMO](https://memoarchitect.com/memo/).

`@memoarchitect/ontology` brings this package in together with the rest of MEMO, and most projects install that one. Install this package on its own if you need only this part, or if you extend it.

```bash
npm install @memoarchitect/assurance
sysand add memoarchitect/memo-assurance
```

Then import what you use in the model:

```sysml
public import memo_assurance_verification_validation_clinical_evaluation::*;
```

It builds on [`architecture`](https://www.npmjs.com/package/@memoarchitect/architecture), [`cybersecurity`](https://www.npmjs.com/package/@memoarchitect/cybersecurity), [`human-factors`](https://www.npmjs.com/package/@memoarchitect/human-factors), which come with it.

[Documentation](https://memoarchitect.com/memo/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/assurance) · [Issues](https://github.com/memoarchitect/memo/issues)

## License

MIT.
