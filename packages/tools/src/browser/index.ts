// Browser-safe @memoarchitect/tools surface. Keep this entrypoint free of parser,
// filesystem, server, and other Node-only dependencies.
export * from '../model/naming.js';
export * from '../model/edge-attachment.js';
export * from '../model/quantity-format.js';
export * from '../model/quantity-core.js';
export * from '../model/relation-selection.js';
export * from '../model/semantic.js';
export type { WorkspaceMembershipDTO } from '../model/workspace-membership.js';
export type { OperationalLevel } from '../model/operational-level.js';
export * from '../model/source-affinity.js';
export * from '../model/relationship-legality.js';
export * from '../model/activity-notation.js';
// The SysML metaclass names, generated from SysML.ecore. A consumer asking
// "is this kind SysML, or is it undefined entirely?" needs the vocabulary the
// standard declares, not a list someone typed. The names-only module is here
// on purpose: `sysml-metamodel.js` answers the same question and costs every
// metaclass descriptor to do it.
export * from '../sysml-ir/generated/sysml-metaclass-names.js';
export * from '../model/view-deriver.js';
export * from '../model/view-kinds.js';
export * from '../model/variability.js';
export * from '../model/model-diff.js';
export * from '../model/definition-history.js';
export { defaultReleaseFile, isInSystemFolder } from '../model/release-target.js';
export type * from '../validator/types.js';
export { ruleStatus } from '../validator/types.js';
export { layersWithRules, standardsWithRules, rulesSelectedBy } from '../model/methodology-resolver.js';
export type { StandardsReport } from '../validator/standards-report.js';
export type { ClauseFact } from '../validator/rule-clauses.js';
export type { MethodologyDescriptor } from '../model/methodology-loader.js';
export type { OntologyPackageInfo } from '../model/ontology-loader.js';

// Types only: the module reads settings files, but `export type` is erased at
// compile time, so nothing Node-only reaches the bundle.
export type { UserToolchainStatus, UserSettingReport } from '../toolchain/user-settings-status.js';

export * from '../model/variant-overlay.js';

export { functionalStructure, functionTrees, treeMembers } from '../model/functional-structure.js';
// The data flow worked out from functions' inputs and outputs: what the trace and the data-flow rules read.
export { dataFlow, linksBetween } from '../model/data-flow.js';
export type { DataFlow, DataLink, FlowEnd } from '../model/data-flow.js';
export { functionalScope, functionalScopes, functionalDisplayIds } from '../model/functional-scope.js';
export { completenessPercent, healthNumbers, healthTrend, idsInWorkspace, validationForWorkspace, workspaceElementIds, type HealthHistory, type HealthNumbers, type HealthPoint, type HealthTrend } from '../model/model-health.js';

export { canonicalFunctionId, exchangeItem, exchangeItemDefinitions, functionalCatalog, functionalFlowFunctions, functionalFlowsInScope, functionalFlowSteps, functionalPath, functionalScenarios, functionalLinks, itemDefinitionId, realizingFunctions, type FunctionalLink, type FunctionalStep, type FunctionalWriteContext, type FunctionalStepInput, type StepPasses } from '../model/functional-work.js';
export { operationalCatalog, operationalChildren, operationalConforms, operationalTree, operationalWorkLevel, includedUseCases, useCasesUnder, usableByStep, usableKinds, workflowCases, workflowCaseLinks, wouldIncludeCycle } from '../model/operational-work.js';
export type { OperationalTree, OperationalTreeKinds, OperationalWriteContext, OperationalWorkLevel } from '../model/operational-work.js';
export { groupUseCases, useCaseListView } from '../model/use-case-view.js';
export type { UseCaseEntry, UseCaseFolder, UseCaseGroup, UseCaseListRow } from '../model/use-case-view.js';
export { enumLiteralOf, enumLiteralValue, kindAttributes, type OfferedAttribute } from '../model/kind-attributes.js';
export { textualName } from '../stage2/sysml-names.js';
