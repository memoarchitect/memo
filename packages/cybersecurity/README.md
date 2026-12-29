# @memoarchitect/cybersecurity

Cybersecurity for MEMO models: assets, threats, attack paths, controls and vulnerabilities (FDA guidance, AAMI TIR57, STRIDE). In SysML v2, part of [MEMO](https://memoarchitect.com/memo/).

`@memoarchitect/ontology` brings this package in together with the rest of MEMO, and most projects install that one. Install this package on its own if you need only this part, or if you extend it.

```bash
npm install @memoarchitect/cybersecurity
sysand add memoarchitect/memo-cybersecurity
```

Then import what you use in the model:

```sysml
public import memo_assurance_cybersecurity::*;
```

It builds on [`implementation`](https://www.npmjs.com/package/@memoarchitect/implementation), [`requirements`](https://www.npmjs.com/package/@memoarchitect/requirements), [`risk`](https://www.npmjs.com/package/@memoarchitect/risk), [`verification`](https://www.npmjs.com/package/@memoarchitect/verification), which come with it.

[Documentation](https://memoarchitect.com/memo/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/cybersecurity) · [Issues](https://github.com/memoarchitect/memo/issues)

## License

MIT.
