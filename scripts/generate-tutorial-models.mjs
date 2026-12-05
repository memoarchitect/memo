import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { root } from './lib/sysml-source.mjs';

const blocks = (file) => [...readFileSync(join(root, 'docs', file), 'utf8').matchAll(/```sysml\n([\s\S]*?)```/g)].map((match) => match[1].trim());
const complete = (file) => blocks(file).findLast((source) => source.startsWith('package '));
const parameters = blocks('tutorials/functional-flow/02-parameters.md');
let hardware = complete('tutorials/hardware/13-recap.md');
const insert = (marker, addition) => {
  if (!hardware.includes(marker)) throw new Error(`Missing tutorial insertion point: ${marker}`);
  hardware = hardware.replace(marker, marker + '\n' + addition);
};
insert('action fnSenseLight : ComponentFunction {', parameters[0]);
insert('action fnCheckSignalQuality : ComponentFunction {', parameters[1]);
insert('action fnMeasureSpO2 : SystemFunction {', parameters[2]);
hardware = hardware.trimEnd().replace(/}\s*$/, parameters[3] + '\n}\n');
insert('action fnComputeSpO2 : ComponentFunction {', blocks('tutorials/functional-flow/05-safety.md')[0]);
const directory = join(root, 'docs/assets/tutorials/functional-flow');
mkdirSync(directory, { recursive: true });
writeFileSync(join(directory, 'pulse_oximeter.sysml'), hardware);
writeFileSync(join(directory, 'pulse_oximeter_flow.sysml'), complete('tutorials/functional-flow/06-recap.md') + '\n');
console.log('Generated the two finished functional-flow tutorial files.');
