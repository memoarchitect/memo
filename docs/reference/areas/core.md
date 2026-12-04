# Core foundations

Core supplies the shared constructs used by architecture and assurance. It does not describe a device by itself. Choose the domain definition that expresses your intent, then use its inherited identity, status and other shared features.

The key distinction is the native SysML kind. A component is a part, a function is an action, a payload is an item and a boundary feature is a port. Giving them a common display label does not make them interchangeable.

<a id="elements"></a>

## Choose the correct native family

<a id="memopart"></a>

`MemoPart` is the abstract structural foundation. Systems, components, risk evaluations and many records derive from it. It carries lifecycle and classification properties, applicable standards, terminology codes and optional part identity such as part number and revision.

<a id="memoaction"></a>

<a id="memousecase"></a>

<a id="memoverificationcase"></a>

<a id="memostate"></a>

`MemoAction` is the behavior foundation for operational and functional actions. `MemoState` is the native state foundation. `MemoUseCase` and `MemoVerificationCase` provide the separate native case families. These behaviors do not inherit from `MemoPart`, because they are different metaclass families.

<a id="memoport"></a>

<a id="memointerface"></a>

<a id="memoitem"></a>

`MemoPort` is the foundation for boundary features. `MemoInterface` is the abstract foundation for contracts between ends. `MemoItem` is the abstract foundation for content such as exchanged data and safety-analysis items. A port exposes content, an interface states an agreement, and an item is the content. None is a substitute for the structural owner.

<a id="memoelement"></a>

<a id="memoexchangeitem"></a>

<a id="calculation"></a>

The diagram's `MemoElement` is a conceptual label for these shared semantics, not a root type that every metaclass specializes. The current item root is `MemoItem`, not a separate `MemoExchangeItem`. A native SysML calculation uses `calc def`; there is no MEMO type named `Calculation`.

## Keep identity separate from the code name

<a id="memoidentity"></a>

`MemoIdentity` is metadata that can annotate any metaclass. Use `label` for readable display text and `providedId` for an identifier assigned outside MEMO. Keep prose in native `doc`. The element's native name remains the reference used by source code.

Generated number IDs belong to the identity registry. `uuid` is technical identity and can be pinned when an element must retain identity across a move or rename. Do not confuse these with the label or the externally supplied identifier.

```sysml
package condition_monitor_identity {
    private import memo::*;

    part monitorHousing : HardwareComponent {
        @MemoIdentity {
            :>> label = "Monitor housing";
            :>> providedId = "PART-101";
        }
        doc /* Physical housing for the condition monitor. */
    }
}
```

The code name `monitorHousing`, display label and provided identifier have separate purposes. Another part can have the same readable label without becoming the same element.

<a id="memokind"></a>

`MemoKind` marks a definition that extends the ontology's vocabulary. Its `idPrefix` supplies the display-ID family for the new kind. A project-specific definition for one product does not need to become a new ontology kind merely because it uses `part def`.

## Distinguish obligations, constraints and purpose

<a id="memorequirementelement"></a>

<a id="memoneed"></a>

<a id="memorequirement"></a>

`MemoRequirementElement` is the shared requirement-family base. `MemoNeed` records a problem-space expectation with source and priority. `MemoRequirement` adds acceptance criteria for a testable solution obligation. The domain `Need` and `Requirement` definitions add their specific meaning; use them for normal requirements work.

<a id="memomission"></a>

`MemoMission` is the abstract top-level purpose family. `IntendedUse` specializes it for the medical-device purpose. It carries success criteria and context because the design must answer that declared purpose.

<a id="memoconstraint"></a>

<a id="memoconstrainedoccurrence"></a>

`MemoConstraint` is the abstract native constraint foundation. It supports reusable expressions rather than another prose statement of the design. `MemoConstrainedOccurrence` supplies native precondition and postcondition constraints for behaviors that inherit it. Redefine those constraints with expressions when the condition can be checked. A prose summary of a condition does not execute it.

## Use shared records for their intended role

<a id="memoresource"></a>

`MemoResource` is the abstract family for things whose capacity or use the work consumes. It carries a capacity cost rate and unit cost. `User` and `WorkflowResource` apply that concept to people and other operational resources. Product-specific estimates belong to the selected operational variant.

<a id="memoevidence"></a>

<a id="analysisartifact"></a>

`MemoEvidence` records general evidence, including version, result and assessment context. Use a concrete subtype such as `TestRun` or `ScreenCapture` when it matches the evidence. `AnalysisArtifact` is the abstract foundation for analysis containers such as an FMEA worksheet or fault tree.

<a id="requirementdriver"></a>

<a id="verifiableelement"></a>

<a id="interfaceelement"></a>

`RequirementDriver` describes a structural source of requirements. `VerifiableElement` is a structural family for elements that can be checked, not the verification case itself. `InterfaceElement` is a structural interface-related record; a native interface contract instead derives from `MemoInterface`. The kind of statement determines which family fits.

<a id="citation"></a>

`Citation` gives a source reference its own structured identity, with source, section, URI and year. It locates supporting material. The engineering claim must still state what the material supports.

## Use relationships without duplicating the language

<a id="memorelationship"></a>

`MemoRelationship` supplies the shared binary relationship family. Domain connections and allocations specialize it where MEMO needs their particular meaning. Its connector and trace flags classify the relationship's role in the model.

Use the native SysML relationship when it already expresses the claim. `allocate`, `satisfy`, `perform`, `flow`, `interface` and `bind` retain their own syntax and semantics. A generic connection with a similar label does not recover the language checks of the original construct.

<a id="workspacemembershipentry"></a>

`WorkspaceMembershipEntry` is ontology infrastructure. Each entry states how a relation places elements in a system workspace: source follows target, target follows source, or neither. Ordinary model authors use the supplied decisions. An ontology extension introducing a relationship must decide the membership direction.

<a id="environmentelement"></a>

The diagram's `EnvironmentElement` has no current declaration. [Operational context](../../ontology/operational.md#establish-the-purpose-and-setting) uses `UseContext` and `UseEnvironment`; native constraints handle executable conditions.

[How MEMO builds on SysML](../../ontology/foundations/index.md#how-memo-builds-on-sysml) explains the notation policy. The [core API](../../sysml-api/core/common/memo_common.md) gives the exact shared declarations.
