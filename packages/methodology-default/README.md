# @memoarchitect/methodology-default

The default [MEMO](https://memoarchitect.com/memo/) methodology for medical devices, in SysML v2: layers and work tasks, rules, quality gates, modeling patterns and profiles over the MEMO ontology.

Install it from npm or from Sysand, whichever your project uses. It depends on the MEMO ontology, which comes with it.

```bash
npm install @memoarchitect/methodology-default
sysand add memoarchitect/memo-methodology-default
```

Then import it in the model:

```sysml
package my_device_project {
    public import memo::*;
    public import memo_methodology::*;

    part projectBinding : ModelMethodBinding {
        ref :>> selectedMethodology = mdDefaultDefinition;
    }
}
```

[Documentation](https://memoarchitect.com/memo/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/methodology-default) · [Issues](https://github.com/memoarchitect/memo/issues)

## License

MIT.
