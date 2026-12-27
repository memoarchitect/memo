// ─── The values and bindings of an action's parameters ───────────────────────
//
// A parameter is a feature: it takes a value where it is declared (FeatureValue), and a `bind` in the body of the
// enclosing action joins it to another feature (BindingConnectorAsUsage). Neither is a link between elements.
// ─────────────────────────────────────────────────────────────────────────────

import { describe, expect, it } from 'vitest';
import { compileSources, compilerConfigured } from '../testing/compile-source.js';
import { computeModelDiff, diffInputOf } from '../model/model-diff.js';

const source = (goal: string) => `package P {
    private import ScalarValues::*;
    enum def Speed { enum slow; enum fast; }
    action def Drive { in route : String; attribute tries : Integer; }
    action trip {
        attribute route : String;
        attribute 'last goal' : String;
        action plan {
            in goal : String = ${goal};
            in limit : Integer = -1;
            in speed : Speed = Speed::fast;
            in note : String = "";
            out found : String;
            out 'in' : String;
        }
        action leg {
            action drive : Drive { attribute :>> tries = -3; }
            action back { in way : String = route; }
        }
        bind plan.found = route;
        bind route = leg.drive.route;
        bind plan.'in' = 'last goal';
    }
}`;
const read = async (goal = '"dock"') => (await compileSources([{ source: source(goal), filePath: 'p.sysml' }])).model;

describe.runIf(compilerConfigured)('the parameters of an action', () => {
    it('keep the value they are given', async () => {
        const plan = (await read()).elements.get('P::trip::plan')!;
        expect(Object.fromEntries(plan.parameters!.map(p => [p.name, p.value]))).toEqual({
            goal: 'dock', limit: '-1', speed: 'Speed::fast', note: '', found: undefined, in: undefined,
        });
    });

    it('keep what they are bound to, on the step whose parameter it is', async () => {
        const model = await read();
        expect(model.elements.get('P::trip::plan')!.parameterBindings).toEqual({ found: 'P::trip::route', in: "P::trip::'last goal'" });
        // The parameter is declared by the step's definition; the binding is the step's.
        expect(model.elements.get('P::trip::leg::drive')!.parameterBindings).toEqual({ route: 'P::trip::route' });
        expect(model.elements.get('P::Drive')!.parameterBindings).toBeUndefined();
        const back = model.elements.get('P::trip::leg::back')!;
        expect(back.parameterBindings).toEqual({ way: 'P::trip::route' });
        expect(back.parameters![0].value).toBeUndefined();
        expect(model.relationships.filter(r => r.type === 'bind')).toEqual([]);
    });

    it('read a negative number', async () => {
        expect((await read()).elements.get('P::trip::leg::drive')!.attributes.tries).toBe('-3');
    });

    it('show a changed value as a change', async () => {
        const { changed } = computeModelDiff(diffInputOf(await read()), diffInputOf(await read('"door"')));
        expect(changed.map(c => c.element.id)).toEqual(['P::trip::plan']);
    });
});
