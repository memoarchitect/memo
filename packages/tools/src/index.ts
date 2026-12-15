// @memoarchitect/tools — public API

// ─── Model (config, semantic, builder) ──────────────────────────────────────
export {
    type SysMLConstruct,
    type DiagramType,
    type MEMOConfig,
    type ToolchainConfig,
} from './model/config.js';
export * from './model/native-project.js';
export * from './model/project-conversion.js';
export * from './validator/builtin-rules.js';
export * from './model/methodology-resolver.js';
export * from './model/effective-scope.js';
export * from './model/settings-boundary.js';
export * from './model/config-loader.js';
export { mergeToolchain } from './model/toolchain-merge.js';
export { userToolchain, userSettingsPath, userSetting, setUserSetting, USER_COMPILER_ENV } from './model/user-settings.js';
export {
    applyUserSetting, applyProjectSetting, userToolchainStatus, userSettingReports, userLeaf, ConfigSettingError,
} from './toolchain/user-settings-status.js';
export { ProjectNamesUserSettingError } from './toolchain/ownership.js';
export * from './model/semantic.js';
export * from './model/element-index.js';
export * from './model/sysml-ir.js';
export * from './model/ir-identity.js';
export * from './model/source-graph.js';
export * from './model/source-provenance.js';
export * from './model/short-id.js';
export * from './stage2/package-metadata-from-api.js';
export * from './model/sysml-files.js';
export * from './model/complete-model.js';
export * from './model/layer-resolver.js';
export * from './model/kind-registry.js';
export * from './model/view-deriver.js';
export * from './model/selector-vocabulary.js';
export * from './model/relation-selection.js';
export * from './model/census.js';
export * from './model/census-projects.js';
export * from './model/view-kinds.js';
export * from './model/relationship-registry.js';
export * from './model/relationship-legality.js';
export * from './model/activity-notation.js';
export * from './model/ontology-loader.js';
export * from './model/manifest.js';
export * from './model/content-store.js';
export * from './toolchain/index.js';
export { RECOMMENDED_COMPILER } from './toolchain/providers/recommended.js';
export { memoVersion } from './version.js';
export * from './model/methodology-loader.js';
export * from './model/paths.js';

// ─── Validation + Completeness ──────────────────────────────────────────────
export * from './validator/types.js';
export * from './validator/rule-engine.js';
export * from './validator/behavior-validator.js';
export * from './validator/architecture-validator.js';
export * from './validator/view-validator.js';
export * from './validator/rule-registry.js';
export * from './validator/constraint-eval.js';
export * from './validator/constraint-loader.js';
export * from './validator/constraint-loader-api.js';
export * from './completeness/tracker.js';

// ─── Identity, workspaces and rule clauses ──────────────────────────────────
export { rebaseProvidedIds, rebaseRegistry, type IdChange } from './model/id-rebase.js';
export { IDENTITY_FILENAME, parseIdentityRegistry, serializeIdentityRegistry } from './model/identity-registry.js';
export { narrowModel } from './model/narrow-model.js';
export { computeSystemHomes, homeOfView, type HomePackage, type SystemHomes } from './model/system-home.js';
export { computeWorkspaceMembership, selectWorkspace, type WorkspaceScope } from './model/workspace-membership.js';
export { loadAndResolveConfig } from './toolchain/config-resolver.js';
export { clauseLabel, readClauseFacts } from './validator/rule-clauses.js';
export { bulkDecisions, tailoringRecord } from './validator/rule-tailoring.js';

// ─── Stage 2: the MEMO graph from a SysML compiler's API JSON ──────────────
export * from './stage2/api-model.js';
export * from './stage2/build-from-api.js';
export * from './stage2/handoff-files.js';
export * from './stage2/registries-from-api.js';
export * from './stage2/project-from-api.js';
export * from './stage2/sysml-names.js';

// ─── What a caller beyond `memo` builds on ──────────────────────────────────
export { validateProject } from './toolchain/project-validation.js';
export { pinnedTarget, type PinnedTarget } from './commands/pinned-target.js';
export type { PinnedInfo } from './model/pinned.js';
export { loadRulesContext } from './commands/rules.js';
export * from './model/lock.js';
export { importKpar, inspectKpar } from './model/kpar.js';
export * from './validator/standards-library.js';
export * from './validator/standards-report.js';
export { buildStandardsReport, standardsCheckCommand, type DocumentClaims, type StandardsCheckOptions } from './commands/standards.js';
export { loadModelForExport, modelExportDocument, type ModelForExport, type ModelExportDocument } from './model/model-export.js';
export { planProjectConversion, conversionPlanReport } from './model/project-conversion-plan.js';
export { registerValidateCommand, type ValidateCommandOptions } from './commands/validate-command.js';
export { MEMO_MODEL_MODULE } from './commands/compile.js';

// ─── The model's readings, for the workbench ────────────────────────────────
export { type DefinitionVersion, type HistoryPoint, definitionHistory } from './model/definition-history.js';
export { edgeAttachment } from './model/edge-attachment.js';
export { functionalDisplayIds, functionalScope } from './model/functional-scope.js';
export { functionTrees, functionalStructure } from './model/functional-structure.js';
export { type FunctionalWriteContext, canonicalFunctionId, functionalCatalog, functionalFlowFunctions, functionalFlowSteps, functionalFlowsInScope, functionalLinks, realizingFunctions } from './model/functional-work.js';
export { persistIdentities, persistRekeyedIdentities } from './model/identity-registry.js';
export { enumLiteralOf, enumLiteralValue } from './model/kind-attributes.js';
export { type DiffElement, type DiffInput, type DiffRelationship, type ModelDiff, type ModelDiffSummary, computeModelDiff, diffInputOf, summarizeDiff } from './model/model-diff.js';
export { definitionNameFor, toModelType, usageNameFor } from './model/naming.js';
export { operationalLevels } from './model/operational-level.js';
export { type OperationalWriteContext, operationalConforms, operationalWorkLevel, wouldIncludeCycle } from './model/operational-work.js';
export { readPackageManifest } from './model/package-manifest.js';
export { type BuildOptions, buildAt, buildForRecord, installLockedPackages, isAncestor, ontologyDrift, ontologyRootAt, pinWorktree, previousRelease, refInfo, releasesInOrder, resolveCommit } from './model/pinned.js';
export { convertQuantity, looksLikeQuantity } from './model/quantity-core.js';
export { libraryUnitTable, parseQuantity, unitTable } from './model/quantity.js';
export { defaultReleaseFile, isInSystemFolder } from './model/release-target.js';
export { excludedFor } from './model/variability.js';
export { satisfiesRange } from './model/version-range.js';
export { derivesFrom, workspaceHolds } from './model/workspace-membership.js';
export { type GuideLayer, type GuideRoleView, type GuideStep } from './stage2/guide-from-api.js';
export { stage2FromHandoff } from './stage2/stage2-from-handoff.js';
export { loadProjectConfig } from './toolchain/project-config.js';
export { checkWithOpenSysML, renameWithOpenSysML } from './toolchain/providers/opensysml-check.js';
export { compileWithOpenSysML, forgetOpenSysMLSession, openSysMLHandoff, openSysMLLastConversion } from './toolchain/providers/opensysml-lowering.js';
export { OPENSYSML_PROVIDER_ID } from './toolchain/providers/opensysml-names.js';
export { connectOpenSysML } from './toolchain/providers/opensysml.js';
export { type StagedSysandProject, declaredSources, packageUsages, stageSysandProject, sysandPackageFileName, sysandProjectIdentity } from './toolchain/providers/sysand-project.js';
export { type ClauseFact } from './validator/rule-clauses.js';
export { relationshipEndScopes } from './validator/relationship-end-scope.js';
export type { IdentityMove } from './model/identity-registry.js';
export { workspaceMembershipToDTO, type WorkspaceScopeKind } from './model/workspace-membership.js';
export { readGuideSources } from './stage2/guide-from-api.js';
export { kindAttributes } from './model/kind-attributes.js';
export type { UserToolchainStatus, UserSettingReport } from './toolchain/user-settings-status.js';
