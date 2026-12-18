import { describe, expect, it } from 'vitest';
import { warningsFail } from '../commands/toolchain';

describe('which validators fail `memo toolchain check` on a warning', () => {
    it('fails on SysIDE warnings, which run as errors', () => {
        expect(warningsFail('syside')).toBe(true);
    });

    it('reports SysML Toolkit warnings without failing on them', () => {
        expect(warningsFail('sysml-toolkit')).toBe(false);
    });
});
