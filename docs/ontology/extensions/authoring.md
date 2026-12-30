# Create an extension

Create an extension when several models need the same additional definitions. For a single model's device parts, functions or requirements, declare project definitions in that model instead.

## Start from the template

Copy `templates/extension/` into your own package directory. Replace the descriptor's name and description, rename `memo_extension_template`, and replace the `Template` definition prefix with the PascalCase form of your extension name.

The descriptor records package identity and the location of the SysML source. The template uses `sysmlDir: ./model`; the extensions of MEMO name their folder in `src/`. Select model content through SysML imports. Do not add semantic selection fields such as `extends`, `ontologies` or `modules` to the descriptor.

State the packages your extension uses as dependencies: the ontology, and each extension it imports. Use `dependencies` in `package.json` to publish on npm, and `usage` in `.project.json` to publish on Sysand.

## Specialize the base definitions

Do not repeat what the base already expresses, and do not declare a name that the base or another extension declares.

Choose the base type that already represents the element. Add fields that apply to every instance of your specialized type. Preserve its inherited meaning and relationships.

[![The facility service inherits its software component features and adds a string for the owner.](../../assets/modeling/facility-type.svg){ .memo-presentation-graphic }](../../assets/modeling/facility-type.svg)

```sysml
package memo_extension_facility {
    private import memo::*;

    part def FacilityService specializes SoftwareComponent {
        attribute serviceOwner : ScalarValues::String;
    }
}
```

`FacilityService` remains a software component and inherits its component features. The extension adds the service owner. It does not introduce a second software architecture.

## Publish one public package

Use `memo_extension_<name>` as the extension's public package. Publicly import every package the extension ships and each extension on which it depends. Import base packages privately where their names are needed inside a declaration.

Prefix all definition names with the extension name. This prevents two extensions from introducing an ambiguous name such as `Node`. Enumeration values do not need the prefix.

Use native SysML ports, interfaces, flows, allocations, references and dependencies where they express the required relationship. If a new named relationship is necessary, specialize an existing MEMO relationship or `MemoRelationship`; do not introduce an unrelated relationship root. The new definition must obey the SysML v2 constraints for its kind and feature its connector ends correctly.

Check the extension together with the base ontology and its dependencies using a SysML v2 compiler. Add a model that demonstrates the added definitions and their connections. Keep that example separate from the reusable extension source.
