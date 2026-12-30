// The scripts of every MEMO version that needs a change in a project, oldest first.

import type { Migration } from './migration.js';
import { separatePackages } from './1.2.0.js';
import { packageFolders } from './1.3.0.js';

export const MIGRATIONS: readonly Migration[] = [separatePackages, packageFolders];
