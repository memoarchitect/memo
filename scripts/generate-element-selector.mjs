import { writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { byName, root } from './lib/sysml-source.mjs';
const rows = [
  ['A person / a non-human participant', ['User', 'MemoActor', 'OperationalEntity']],
  ['A clinical use case / a use case with a selected system', ['ClinicalUseCase', 'OperationalUseCase']],
  ['The work that carries out a use case', ['ClinicalWorkflow', 'OperationalWorkflow']],
  ['One path through that work', ['ClinicalScenario', 'OperativeScenario']],
  ['A step in that path', ['ClinicalStep', 'OperativeAction']],
  ['A stakeholder expectation / a design obligation', ['Need', 'Requirement']],
  ['Required system behavior / behavior assigned to a component', ['SystemFunction', 'ComponentFunction']],
  ['A solution block and its responsibility', ['LogicalComponent']],
  ['Code structure / runtime behavior', ['SoftwareModule', 'SoftwareComponent']],
  ['A built unit / its execution target', ['SoftwareDeploymentUnit', 'ProcessingNode']],
  ['A potential source of harm / a risk control', ['Hazard', 'RiskControlMeasure']],
  ['A verification plan / an execution result', ['VerificationCase', 'TestRun']],
  ['Another supporting evidence record', ['MemoEvidence']],
];
for (const [, names] of rows) for (const name of names) if (!byName.has(name)) throw new Error(`Undeclared selector type: ${name}`);
const height = 120 + rows.length * 94;
const esc = (text) => text.replaceAll('&', '&amp;').replaceAll('<', '&lt;');
const svg = [`<svg xmlns="http://www.w3.org/2000/svg" width="1140" height="${height}" viewBox="0 0 1140 ${height}" role="img" aria-labelledby="title desc"><title id="title">Choose a MEMO element</title><desc id="desc">Match the information you need to record with a definition from the current ontology. Alternatives separated by a slash are different modeling choices.</desc><rect width="1140" height="${height}" fill="#fff"/><g font-family="Arial,sans-serif" fill="#19354b"><text x="30" y="45" font-size="27" font-weight="700">What are you recording?</text><text x="590" y="45" font-size="22" font-weight="700">MEMO definition</text>`];
rows.forEach(([question, names], i) => {
  const y = 75 + i * 94;
  svg.push(`<rect x="20" y="${y}" width="1100" height="82" rx="6" fill="${i % 2 ? '#f2f5f8' : '#ffffff'}" stroke="#c8d4df"/><text x="35" y="${y + 35}" font-size="17">${esc(question)}</text>`);
  names.forEach((name, n) => svg.push(`<text x="590" y="${y + 23 + n * 23}" font-size="18" font-weight="700">${name}</text>`));
});
svg.push('</g></svg>');
writeFileSync(join(root, 'docs/assets/element-selection-guide.svg'), svg.join('\n') + '\n');
console.log('Element selector: all type names checked against source.');
