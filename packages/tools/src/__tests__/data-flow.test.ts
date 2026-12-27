import { describe, expect, it } from 'vitest';
import { compilerConfigured, examplesPresent, withExample } from '../testing/compile-source.js';
import { dataFlow } from '../model/data-flow.js';
import { validateDataFlow } from '../validator/data-flow-validator.js';
import { validateModelConstraints } from '../validator/model-constraints.js';
import type { MemoModel } from '../model/semantic.js';

// Information with parts at two levels and a form; a message and its mapping; functions that each take what they
// use; a written flow into a part; two routes, one ordered against its data and one with hop budgets over its
// end-to-end budget.
const SOURCE = `package seeded_flow {
    private import memo::*;
    private import ScalarValues::*;
    private import memo_middleware_messaging::*;

    item def Pose { attribute x : Real; attribute y : Real; }
    item def TrackingData {
        item tipPose : Pose;
        attribute measuredNs : Integer;
        attribute ageMs : Real;
        attribute maxAgeMs : Real;
        assert constraint fresh { ageMs <= maxAgeMs }
    }
    item def SignalData { attribute channelCount : Integer; }
    item def SensorSample specializes DataItem {
        item trackingData : TrackingData;
        item signalData : SignalData;
    }
    item def CompensatedTracking specializes TrackingData {
        attribute :>> ageMs = 90.0;
        attribute :>> maxAgeMs = 50.0;
    }
    item def Threshold specializes DataItem;
    item def Annotation specializes DataItem;

    item def PoseStampedMsg specializes MessagingMessage {
        attribute stampNs : Integer;
        attribute px : Real;
        attribute py : Real;
        attribute frameId : String;
    }
    // An unrelated port named like the mapping's own feature: the mapping's binds must not reach it.
    port def UnrelatedPort { port data; }
    // A bind between a definition's own ports still names those ports, which are elements.
    part def Board { port outer; part chip { port inner; } bind outer = chip.inner; }
    occurrence def TrackingInPoseStamped :> DataMapping {
        item :>> data : TrackingData;
        item :>> wire : PoseStampedMsg;
        bind data.tipPose.x = wire.px;
        bind data.tipPose.y = wire.py;
        bind data.measuredNs = wire.stampNs;
    }

    action def Acquire :> ComponentFunction { out item sample : SensorSample; }
    action def Replay :> ComponentFunction { out item sample : SensorSample; }
    action def Compensate :> ComponentFunction { in item trackingData : TrackingData; out item compensated : CompensatedTracking; }
    action def Draw :> ComponentFunction { in item tracking : CompensatedTracking; }
    action def Record :> ComponentFunction { in item sample : SensorSample; }
    action def Alarm :> ComponentFunction { in item limit : Threshold; }

    action acquire : Acquire;
    action replay : Replay;
    action compensate : Compensate;
    action draw : Draw;
    action record : Record;
    action alarm : Alarm;
    flow sampleTracking : FunctionalTransfer from acquire.sample.trackingData to compensate.trackingData;

    // A decomposition tree: where a function sits in it has no bearing on the data flow.
    action device : SystemFunction {
        action sense : SystemFunction {
            action annotate : SystemFunction { out item note : Annotation; }
        }
        action present : SystemFunction {
            action show : SystemFunction { in item note : Annotation; }
        }
    }

    part host : LogicalComponent;
    part display : LogicalComponent;
    allocate acquire to host;
    allocate compensate to host;
    allocate draw to display;
    // One box holds both ends, in another layer: it does not carry the hop between host and display.
    part box : PhysicalComponent;
    allocate compensate to box;
    allocate draw to box;

    action backwards : FunctionalFlow {
        action measure : Acquire;
        action correct : Compensate;
        first correct then measure;
    }

    action budgeted : FunctionalFlow {
        action measureOnce : Acquire;
        action correctOnce : Compensate;
        flow hop : FunctionalTransfer from measureOnce.sample.trackingData to correctOnce.trackingData {
            attribute :>> latencyBudgetMs = 80 [milli*s];
        }
    }

    part trackingToCorrection : EndToEndFlow {
        attribute :>> latencyBudgetMs = 50 [milli*s];
        ref item :>> data : TrackingData;
        ref :>> sourceFunction = budgeted.measureOnce;
        ref :>> sinkFunction = budgeted.correctOnce;
    }
}
`;

const P = 'seeded_flow::';
const compiled = <T>(use: (model: MemoModel) => T) => withExample({ 'model/catalog/seeded_flow.sysml': SOURCE }, project => use(project.model));

describe.runIf(compilerConfigured && examplesPresent)('the data flow of a compiled model', () => {
    it('keeps an item definition\'s parts, a form\'s supertype and a usage\'s type', async () => {
        await compiled(model => {
            expect(model.elements.get(`${P}TrackingData::tipPose`)).toMatchObject({ construct: 'item', owner: `${P}TrackingData`, typedBy: `${P}Pose` });
            expect(model.elements.get(`${P}SensorSample::trackingData`)?.typedBy).toBe(`${P}TrackingData`);
            expect(model.elements.get(`${P}CompensatedTracking`)?.specializes).toEqual([`${P}TrackingData`]);
            expect(model.elements.get(`${P}acquire`)?.typedBy).toBe(`${P}Acquire`);
        });
    });

    it('links items that state no type by a written flow only', async () => {
        const source = `package untyped_flow { private import memo::*;
            action make : SystemFunction { out item note; } action other : SystemFunction { out item note; }
            action take : SystemFunction { in item note; } action read : SystemFunction { in item note; }
            flow makeToTake from make.note to take.note; }`;
        await withExample({ 'model/catalog/untyped_flow.sysml': source }, ({ model }) => {
            const flow = dataFlow(model);
            expect(flow.links.map(link => [link.source.function, link.target.function])).toEqual([['untyped_flow::make', 'untyped_flow::take']]);
            expect([flow.unfed, flow.ambiguous]).toEqual([[], []]);
        });
    });

    it('keeps a bind between a definition\'s own ports on the ports', async () => {
        await compiled(model => {
            const bind = model.relationships.find(r => r.type === 'bind' && r.sourceId === `${P}Board::outer`);
            expect(bind?.targetId).toBe(`${P}Board::chip::inner`);
        });
    });

    it('keeps a message mapping, the pair it maps and each field it binds', async () => {
        await compiled(model => {
            expect(model.elements.get(`${P}TrackingInPoseStamped`)).toMatchObject({
                construct: 'occurrence', kind: 'DataMapping', attributes: { data: 'TrackingData', wire: 'PoseStampedMsg' },
            });
            const binds = model.relationships.filter(r => r.type === 'bind' && r.sourceId === `${P}TrackingInPoseStamped`);
            expect(binds.map(b => `${b.sourceEnd}=${b.targetEnd}`).sort()).toEqual([
                'data.measuredNs=wire.stampNs', 'data.tipPose.x=wire.px', 'data.tipPose.y=wire.py',
            ]);
        });
    });

    it('names the data whose path an end-to-end flow bounds', async () => {
        await compiled(model => {
            expect(model.elements.get(`${P}trackingToCorrection`)?.attributes.data).toBe('TrackingData');
        });
    });

    it('judges a form against the constraint its item asserts, through the project supertype', async () => {
        await compiled(model => {
            const found = validateModelConstraints(model).filter(v => v.elementId.startsWith(P));
            expect(found.find(v => v.elementId === `${P}CompensatedTracking`)).toMatchObject({ severity: 'error' });
            expect(found.find(v => v.elementId === `${P}CompensatedTracking`)?.description).toContain('inherited from TrackingData');
            expect(found.find(v => v.elementId === `${P}TrackingData`)?.severity).toBe('info');
        });
    });

    it('works links out from types, through parts and forms, and keeps a written flow into a part', async () => {
        await compiled(model => {
            const flow = dataFlow(model);
            const link = (target: string) => flow.links.filter(l => l.target.function === `${P}${target}`)
                .map(l => `${l.source.function.split('::').pop()}.${[l.source.parameter, ...l.source.path].join('.')}${l.relationship ? ' (written)' : ''}`);
            expect(link('compensate')).toEqual(['acquire.sample.trackingData (written)']);
            // A written flow out of a part still names the whole parameter it comes from.
            const written = flow.links.find(l => l.target.function === `${P}compensate`)!;
            expect(written.source).toMatchObject({ path: ['trackingData'], parameterType: `${P}SensorSample` });
            expect(link('draw')).toEqual(['compensate.compensated']);
            // A route's steps are their own context: the step that compensates is fed by the route's own step.
            expect(link('backwards::correct')).toEqual(['measure.sample.trackingData']);
            // Functions in different branches of a decomposition tree link like any others.
            expect(link('device::present::show')).toEqual(['annotate.note']);
            expect(flow.pathsTo(`${P}SensorSample`, `${P}Pose`)).toEqual([['trackingData', 'tipPose']]);
            expect(flow.conforms(`${P}CompensatedTracking`, `${P}TrackingData`)).toBe(true);
            expect(flow.conforms(`${P}TrackingData`, `${P}CompensatedTracking`)).toBe(false);
        });
    });

    it('reports each data-flow rule where the seeded model breaks it, and nowhere else', async () => {
        await compiled(model => {
            const found = validateDataFlow(model).map(v => `${v.ruleId} ${v.elementId.replace(P, '')}`).sort();
            expect(found).toEqual([
                'CR-ONT-132 alarm',                 // nothing gives a threshold
                'CR-ONT-133 record',                // acquire and replay both give a sample
                'CR-ONT-134 draw',                  // host to display, nothing between them
                'CR-ONT-135 backwards::correct',    // ordered before the step that gives it its data
                'CR-ONT-136 TrackingInPoseStamped', // frameId mapped to nothing
                'CR-ONT-137 trackingToCorrection',  // 80 ms of hops inside a 50 ms budget
            ]);
        });
    });
});
