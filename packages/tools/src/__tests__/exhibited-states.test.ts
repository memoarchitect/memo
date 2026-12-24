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

    it('keep a transition that has no name, one for each time it is written, under an id that does not depend on the others', async () => {
        const machine = (transitions: string) => `package P { state def Machine; state m : Machine { state a; state b; ${transitions} } }`;
        const unnamed = async (transitions: string) => {
            const { model } = await compileSources([{ source: machine(transitions), filePath: 'p.sysml' }]);
            return [...model.elements.values()].filter(el => el.construct === 'transition' && !el.shortName);
        };
        const both = await unnamed('transition first a then b; transition first a then b; transition first b then a;');
        expect(both.map(el => [el.attributes.sourceState, el.attributes.targetState])).toEqual([['a', 'b'], ['a', 'b'], ['b', 'a']]);
        expect(new Set(both.map(el => el.id)).size).toBe(3);
        expect((await unnamed('transition first b then a;'))[0].id).toBe(both[2].id);
    });

    it('are not declared again by a part that only names one', async () => {
        const { model } = await compileSources([{ source: SOURCE, filePath: 'p.sysml' }]);
        expect([...model.elements.keys()].filter(id => id.startsWith('P::other::'))).toEqual([]);
        expect(model.relationships.some(r => r.type === 'exhibitsMode' && r.sourceId === 'P::other' && r.targetId === 'P::shared')).toBe(true);
    });
});
