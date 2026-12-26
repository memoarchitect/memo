// ─── A state or a tree leaf invokes a function, and performs none ────────────
//
// `entry`, `do` and `exit` in a state (SysML-textual-bnf.kebnf:1215-1225) become
// `invokesFunction`, whether or not the component around it performs the same
// function. CR-ONT-068, 142 and 143 judge what the native form cannot.
// ─────────────────────────────────────────────────────────────────────────────

import { describe, expect, it } from 'vitest';
import { compileSources, compilerConfigured } from '../testing/compile-source.js';
import { flaggedBy, rulesCompilers, validateWithFixture } from './helpers/rule-fixture.js';

const STATES = `package P {
    action def Function;
    action prime : Function;
    action deliver : Function;
    action alarm : Function;
    part def Controller {
        perform deliver;
        state modes {
            state delivering { entry prime; do deliver; exit P::alarm; }
            state alarming { do action sound :> alarm; }
            state typed { do action beep : Function; }
            state waiting { do action count { } }
        }
        part inner { perform prime; state own { do prime; } }
    }
}`;

describe.runIf(compilerConfigured)("a state's own actions", () => {
    it('invoke the functions they name, also when the component performs them', async () => {
        const { model } = await compileSources([{ source: STATES, filePath: 'p.sysml' }]);
        const links = (type: string) => model.relationships.filter(r => r.type === type)
            .map(r => `${r.sourceId.replace('P::Controller', 'C')} -> ${r.targetId.replace('P::Controller', 'C')}`).sort();
        expect(links('invokesFunction')).toEqual([
            'C::inner::own -> P::prime',
            'C::modes::alarming -> P::alarm',
            'C::modes::delivering -> P::alarm',
            'C::modes::delivering -> P::deliver',
            'C::modes::delivering -> P::prime',
            'C::modes::typed -> C::modes::typed::beep',
        ]);
        expect(links('performs')).toEqual(['C -> P::deliver', 'C::inner -> P::prime']);
    });
});

const component = (name: string, body: string) => `    part ${name} : LogicalComponent {\n${body}\n    }\n`;
const tree = (name: string, body: string) => `        action ${name} : BehaviorTree { ${body} }`;
const fixture = (name: string, body: string) => `package ${name} {
    private import memo::*;
    action fnPrime : SystemFunction;
    action fnCheck : SystemFunction;
${body}}
`;

const SOUND = fixture('fixture_tree_sound', component('controller', `
        perform fnPrime; perform fnCheck;
        state modes : StateMachine {
            state priming : MemoState { do fnPrime; }
        }
${tree('goodTree', `
            attribute volume : ScalarValues::Real;
            action root : BehaviorTreeControlNode {
                attribute :>> controlKind = BehaviorTreeControlKind::sequence;
                action again : BehaviorTreeDecoratorNode {
                    attribute :>> decoratorKind = BehaviorTreeDecoratorKind::retryUntilSuccessful;
                    action both : BehaviorTreeControlNode {
                        action prime : BehaviorTreeActionNode { in amount : ScalarValues::Real; }
                        action settle : BehaviorTreeActionNode;
                    }
                }
                action clear : BehaviorTreeConditionNode;
                action other : BehaviorTreeSubTree;
            }
            bind volume = root.again.both.prime.amount;`)}`)
    + `    connection : InvokesFunction connect controller.goodTree.root.again.both.prime to fnPrime;
    connection : InvokesFunction connect controller.goodTree.root.clear to fnCheck;
`);

// A tree and a decorator from the project's own definitions, inherited children, and a subtree that names a tree.
const DEFINED = fixture('fixture_tree_defined', `    action def DockTree :> BehaviorTree {
        action root : BehaviorTreeControlNode { action a : BehaviorTreeActionNode; }
    }
    action def DockAgain :> DockTree;
    action def Retry :> BehaviorTreeDecoratorNode;
    action def TwoRoots :> BehaviorTree { action a : BehaviorTreeActionNode; action b : BehaviorTreeActionNode; }
` + component('controller', `
        action dock : DockTree;
        action again : DockAgain;
        action main : BehaviorTree {
            action top : BehaviorTreeControlNode {
                action retry : Retry { action b : BehaviorTreeActionNode; }
                action crowded : Retry { action c : BehaviorTreeActionNode; action d : BehaviorTreeActionNode; }
                action help : BehaviorTreeSubTree { ref :>> targetTree = dock; }
            }
        }`));

const BROKEN = fixture('fixture_tree_broken', component('controller', [
    tree('noRoot', ''),
    tree('emptyControl', 'action lone : BehaviorTreeControlNode;'),
    tree('twoUnderDecorator', 'action twice : BehaviorTreeDecoratorNode { action a : BehaviorTreeActionNode; action b : BehaviorTreeActionNode; }'),
    tree('leafWithChild', 'action parentLeaf : BehaviorTreeActionNode { action c : BehaviorTreeConditionNode; }'),
].join('\n')));

const PERFORMING_LEAF = fixture('fixture_leaf_performs', component('controller',
    tree('t', 'action leaf : BehaviorTreeActionNode { perform fnPrime; }')));

const COMPONENT_INVOKES = fixture('fixture_component_invokes', component('controller', '')
    + '    connection : InvokesFunction connect controller to fnPrime;\n');

for (const { name, flags } of rulesCompilers) {
    describe(`Behavior tree and invocation rules, through ${name}`, () => {
        it('accept a tree whose ports read the blackboard, beside a state that runs a performed function', () => {
            const report = validateWithFixture('fixture_tree_sound', SOUND, flags);
            for (const rule of ['CR-ONT-068', 'CR-ONT-078', 'CR-ONT-142', 'CR-ONT-143']) expect(flaggedBy(report, rule), rule).toEqual([]);
            expect(flaggedBy(report, 'CR-ONT-132', 'fixture_tree_sound')).toEqual([]);
            expect(report.ruleResults?.['CR-ONT-143']?.subjects).toBe(8);
        }, 240_000);
        it('count the children of each node', () => {
            const report = validateWithFixture('fixture_tree_broken', BROKEN, flags);
            expect(flaggedBy(report, 'CR-ONT-143')).toEqual(['lone', 'noRoot', 'parentLeaf', 'twice']);
        }, 240_000);
        it('know a tree and a node from the definition of the project that types them', () => {
            const report = validateWithFixture('fixture_tree_defined', DEFINED, flags);
            expect(flaggedBy(report, 'CR-ONT-078')).toEqual([]);
            expect(flaggedBy(report, 'CR-ONT-143')).toEqual(['TwoRoots', 'crowded']);
        }, 240_000);
        it('refuse a leaf that performs', () => {
            expect(flaggedBy(validateWithFixture('fixture_leaf_performs', PERFORMING_LEAF, flags), 'CR-ONT-068')).toHaveLength(1);
        }, 240_000);
        it('refuse a component that invokes', () => {
            expect(flaggedBy(validateWithFixture('fixture_component_invokes', COMPONENT_INVOKES, flags), 'CR-ONT-142')).toHaveLength(1);
        }, 240_000);
    });
}
