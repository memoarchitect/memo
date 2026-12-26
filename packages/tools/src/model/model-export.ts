// ─── The model as one exportable document ────────────────────────────────────
//
// The project loaded as every command loads it, from the selected compiler, and
// written out as one JSON document: the model, its validation and completeness.
// Viewpoints are derived from the model's own view usages, so an export carries
// what the model says rather than what a sidecar said about it.
// ─────────────────────────────────────────────────────────────────────────────

import { loadProjectSettings } from './config-loader.js';
import { ownProjectFiles } from './native-project.js';
import { deriveModelViews } from './view-deriver.js';
import type { MEMOConfig } from './config.js';
import { modelToDTO, type ArchLayerDTO, type MemoModel, type MemoModelDTO, type ViewpointDTO } from './semantic.js';
import type { KindRegistry } from './kind-registry.js';
import { withToolchainOverrides } from '../toolchain/schema.js';
import { defaultRegistry } from '../toolchain/default-registry.js';
import { loadProjectModel } from '../toolchain/project-model.js';
import { validateModel } from '../validator/rule-engine.js';
import { computeCompleteness } from '../completeness/tracker.js';

export interface ModelForExport {
    projectRoot: string;
    config: MEMOConfig;
    model: MemoModel;
    /** The kinds the project resolves, so an element is judged as what its type specializes. */
    kindRegistry?: KindRegistry;
    viewpoints?: ViewpointDTO[];
    architectureLayers?: ArchLayerDTO[];
}

/**
 * Load a project for export. `toolchain.compiler` decides where the model comes
 * from, as it does for `memo validate`; a stage 1 that reports an error throws.
 * Export carries the project's own library roots, its methodology among them,
 * which `memo validate` leaves out; like every command it reads only what
 * `include` names.
 */
export async function loadModelForExport(projectRoot: string, toolchainOptions: Record<string, unknown> = {}): Promise<ModelForExport> {
    const config = withToolchainOverrides(loadProjectSettings(projectRoot), toolchainOptions, defaultRegistry);
    const { model, registries } = await loadProjectModel({ projectRoot, config, files: ownProjectFiles(projectRoot), cache: false });
    const derived = deriveModelViews(model, registries?.kindRegistry);
    return { projectRoot, config, model, kindRegistry: registries?.kindRegistry, viewpoints: derived.viewpoints, architectureLayers: undefined };
}

export interface ModelExportDocument {
    modelName: string;
    /** Deprecated alias of `modelName`. */
    projectName: string;
    projectType: string | undefined;
    exportedAt: string;
    model: MemoModelDTO;
    validation: ReturnType<typeof validateModel>;
    completeness: ReturnType<typeof computeCompleteness>;
}

/** The JSON document a model export writes: the model, its validation and its completeness. */
export function modelExportDocument(loaded: ModelForExport): ModelExportDocument {
    const validation = validateModel(loaded.model, [], loaded.kindRegistry);
    const completeness = computeCompleteness(loaded.model, validation);
    return {
        modelName: loaded.config.modelName,
        projectName: loaded.config.modelName,
        projectType: undefined,
        exportedAt: new Date().toISOString(),
        model: modelToDTO(loaded.model, { viewpoints: loaded.viewpoints, architectureLayers: loaded.architectureLayers }),
        validation,
        completeness,
    };
}
