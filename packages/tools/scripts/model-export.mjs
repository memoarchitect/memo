#!/usr/bin/env node
// ─── The model export of the project in the working directory ────────────────
//
//   node scripts/model-export.mjs <output.json>
//
// Loads the project as every command does and writes the export document
// (`loadModelForExport` and `modelExportDocument`): the model, its validation
// and its completeness. The baseline, corpus and timing scripts read it. A
// project that does not load exits 1 with the reason.
// ─────────────────────────────────────────────────────────────────────────────

import { writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { findProjectRoot, loadModelForExport, modelExportDocument } from '../lib/index.js';

const output = process.argv[2];
if (!output) {
    console.error('usage: node scripts/model-export.mjs <output.json>');
    process.exit(2);
}
const projectRoot = findProjectRoot(process.cwd());
if (!projectRoot) {
    console.error(`No MEMO project found at ${process.cwd()}.`);
    process.exit(1);
}
try {
    const document = modelExportDocument(await loadModelForExport(projectRoot));
    writeFileSync(resolve(output), JSON.stringify(document, null, 2));
} catch (error) {
    console.error(error instanceof Error ? error.message : String(error));
    process.exit(1);
}
