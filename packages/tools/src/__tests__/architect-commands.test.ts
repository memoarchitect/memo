import { spawnSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { afterEach, describe, expect, it } from 'vitest';
import { architectCli, needsArchitect } from '../commands/architect-commands.js';

const folders: string[] = [];
afterEach(() => { for (const folder of folders.splice(0)) rmSync(folder, { recursive: true, force: true }); });

/** A folder of installed packages, and the path `memo` is started by in it. */
function installed(architect?: object): string {
    const root = mkdtempSync(join(tmpdir(), 'memo-installed-'));
    folders.push(root);
    const scope = join(root, 'node_modules/@memoarchitect');
    mkdirSync(join(scope, 'tools/lib/bin'), { recursive: true });
    if (architect) {
        mkdirSync(join(scope, 'architect'));
        writeFileSync(join(scope, 'architect/package.json'), JSON.stringify({ name: '@memoarchitect/architect', ...architect }));
    }
    return join(scope, 'tools/lib/bin/memo.js');
}

describe('the Architect that `memo` hands its commands to', () => {
    it('is the one installed beside it, at the file its package names', () => {
        const memo = installed({ version: '1.1.0', memo: { commandLine: 'lib/bin/a.js' } });
        const found = architectCli([memo])!;
        expect(found.version).toBe('1.1.0');
        expect(found.entry!.startsWith(pathToFileURL('/').href)).toBe(true);
        expect(found.entry!.endsWith('/node_modules/@memoarchitect/architect/lib/bin/a.js')).toBe(true);
    });

    it('is none where none is installed, and one that is too old is named', () => {
        expect(architectCli([installed()])).toBeUndefined();
        expect(architectCli([installed({ version: '1.0.0' })])).toEqual({ version: '1.0.0', entry: undefined });
        expect(needsArchitect('dev', undefined)).toMatch(/`memo dev` cannot run.*\n.*npm install -g/);
        expect(needsArchitect('dev', '1.0.0')).toContain('MEMO Architect 1.0.0 is installed, but it is too old');
    });

    it('is not needed for a command of MEMO Tools, also by its short name', () => {
        const memo = fileURLToPath(new URL('../../lib/bin/memo.js', import.meta.url));
        for (const command of ['migrate-packages', 'migrate']) {
            const result = spawnSync('node', [memo, command, '--help'], { encoding: 'utf8' });
            expect(result.stderr).not.toContain('cannot run');
            expect(result.stdout).toContain('--dry-run');
        }
    });
});
