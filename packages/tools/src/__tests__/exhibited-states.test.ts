// ─── The states a part exhibits ──────────────────────────────────────────────
//
// `exhibit state modes : Machine {…}` declares the state it exhibits (ExhibitStateUsage, SysML-textual-bnf.kebnf), so
// the state is an element of the part, with its own states and transitions. `exhibit modes;` only names one.
// ─────────────────────────────────────────────────────────────────────────────

import { describe, expect, it } from 'vitest';
import { compileSources, compilerConfigured } from '../testing/compile-source.js';

const SOURCE = `package P {
    state def Machine;
    part controller {
        exhibit state modes : Machine {
            state idle;
            state running {
                state warm;
            }
            transition starts first idle then running;
            transition cools first running.warm then idle;
        }
    }
    state shared : Machine;
    part other {
        exhibit shared;
    }
}`;

describe.runIf(compilerConfigured)('the states a part exhibits', () => {
    it('are elements when declared there, with the states and transitions inside them', async () => {
        const { model } = await compileSources([{ source: SOURCE, filePath: 'p.sysml' }]);
        expect(model.elements.get('P::controller::modes')).toMatchObject({ construct: 'state', owner: 'P::controller' });
        expect(model.elements.get('P::controller::modes::running::warm')).toMatchObject({ construct: 'state' });
        const ends = (id: string) => {
            const { sourceState, targetState } = model.elements.get(`P::controller::modes::${id}`)?.attributes ?? {};
            return [sourceState, targetState];
        };
        expect(ends('starts')).toEqual(['idle', 'running']);
        expect(ends('cools')).toEqual(['running.warm', 'idle']);
    });

    it('are not declared again by a part that only names one', async () => {
        const { model } = await compileSources([{ source: SOURCE, filePath: 'p.sysml' }]);
        expect([...model.elements.keys()].filter(id => id.startsWith('P::other::'))).toEqual([]);
        expect(model.relationships.some(r => r.type === 'exhibitsMode' && r.sourceId === 'P::other' && r.targetId === 'P::shared')).toBe(true);
    });
});
