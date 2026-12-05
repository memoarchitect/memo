import { existsSync, readFileSync } from "node:fs";
import { join, relative } from "node:path";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("../", import.meta.url));

import { records } from './lib/sysml-source.mjs';

const apiRoot = join(root, "docs", "sysml-api");

const declarationPattern =
  /^\s*(?:abstract\s+)?(?:use case|part|item|action|requirement|verification|constraint|connection|interface|flow|allocation|port|attribute|view|viewpoint|metadata|enum|state|concern|occurrence|calc|analysis|case)\s+def\s+(?:<[^>\n]+>\s*)?([A-Za-z_][A-Za-z0-9_]*)/gm;

const missingPages = [];
const missingDeclarations = [];

for (const {path, source, outputPath} of records) {
  const apiPage = join(apiRoot, outputPath);
  if (!existsSync(apiPage)) {
    missingPages.push(relative(root, apiPage));
    continue;
  }

  const page = readFileSync(apiPage, "utf8");
  for (const match of source.matchAll(declarationPattern)) {
    if (!page.includes(`\n## ${match[1]}\n`)) {
      missingDeclarations.push({ name: match[1], path: relative(root, path) });
    }
  }
}

for (const page of missingPages) console.error(`Missing API page: ${page}`);
if (missingDeclarations.length) {
  for (const declaration of missingDeclarations) {
    console.error(`Missing from API page: ${declaration.name} (${declaration.path})`);
  }
}

if (missingPages.length || missingDeclarations.length) process.exitCode = 1;
else {
  console.log("Reference declaration coverage check passed.");
}
