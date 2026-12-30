import { readFileSync, writeFileSync } from 'node:fs';
import { join, relative } from 'node:path';
import { root, walk } from './sysml-source.mjs';

// The documentation as one text, to see which pictures its pages show.
const pages = ['docs', 'overrides'].flatMap((folder) => walk(join(root, folder)))
  .filter((file) => /\.(md|css|js|html)$/.test(file))
  .map((file) => readFileSync(file, 'utf8')).join('\n');

/** Write a generated picture, if a page of the documentation shows it. */
export function writePicture(file, svg) {
  const name = relative(join(root, 'docs', 'assets'), file).split('\\').join('/');
  if (pages.includes(`assets/${name}`)) writeFileSync(file, svg);
}
