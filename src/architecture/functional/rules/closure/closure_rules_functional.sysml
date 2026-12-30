// Closure consistency rules. Portable SysML bodies remain literal `true` where
// cross-model navigation is not resolvable by a general SysML compiler; MEMO
// compiles the ontology-owned `predicateExpression` against the semantic model.
package memo_rules_closure_functional {
    private import ScalarValues::*;

    private import memo_core_consistency_rules::*;
    private import memo_core_enumerations_core::*;

    private import memo_core_elements::*;
    private import memo_artifacts_standards_traceability::EnforcesClause;
    private import memo_artifacts_standards_fda_cybersecurity::*;
    private import memo_artifacts_standards_iec_62304::*;
    private import memo_artifacts_standards_iec_62366_1::*;
    private import memo_artifacts_standards_iso_13485::*;
    private import memo_artifacts_standards_iso_14971::*;

    constraint def LogicalFunctionAllocationRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-022"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "SystemFunction";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Functions should be allocated to implementation elements. A function definition is a type and is not allocated; its usages are.";
        // A flow's step (`perform action stepN :> fn`) is the function it
        // subsets, placed in a flow: it is allocated where its function is.
        attribute subjectCondition = "not(downstream(subsets)->exists(conformsTo(MemoFunction)))";
        // A system takes its function tree through a FunctionalRoot: that is the
        // root function's allocation.
        attribute predicateExpression = "isDefinition == 'true' or allocatedTo->size() >= 1 or upstream(functionalRoot)->notEmpty()";
        attribute fix = RuleFixKind::allocateTo;
        constraint { true }
    }

    // A function that no edge reaches is not in the chain. It is declared here:
    // scoped by the ontology to the family it is about, tailorable by a
    // methodology, and readable next to the rule that requires the allocation.
    constraint def FunctionInChainRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-023"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoFunction";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A function participates in the functional chain through a flow or a succession, through the functions it decomposes into, or by being performed — by a functional chain, or by the action that triggers it. One that participates in none of them is unreachable behaviour: nothing triggers it and nothing consumes what it produces.";
        // `downstream` and not a bare `composes`: the relation navigates both
        // ways, so a bare name would exempt every child on the strength of
        // having a parent. A decomposed function participates through its
        // parts; a leaf has to be reached by an edge of its own.
        //
        // `upstream(performs)`: a `perform` IS participation. A functional
        // chain names its steps that way, and a UI action performing a
        // function is what triggers it. Without it the rule reported gpca-pump's
        // startup chain's own two steps, and ui-screen-regions' two functions
        // that a control invokes, as reached by nothing.
        //
        // A step is not a function of its own, and the successions and flows
        // between steps are the chain of the functions they subset.
        attribute subjectCondition = "not(downstream(subsets)->exists(conformsTo(MemoFunction)))";
        attribute predicateExpression = "isDefinition == 'true' or flow->size() >= 1 or succession->size() >= 1 or downstream(composes)->size() >= 1 or upstream(performs)->size() >= 1 or upstream(subsets)->exists(succession->size() >= 1 or flow->size() >= 1)";
        constraint { true }
    }
}
