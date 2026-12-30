// Consistency rule base types per Epic N.
// Bare imports are required by the current compatibility surface.
package memo_core_consistency_rules {
    private import ScalarValues::*;

    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;

    // Common supertype of every executable MEMO rule. It carries no members of
    // its own: a rule's metadata is declared on the rule, and a shared member
    // here would be shadowed by every rule that sets it. Its job is to give
    // RulePolicy a type to reference, so a policy names a rule the way SysML
    // names anything else rather than through a parallel string-ID namespace.
    abstract constraint def MemoConsistencyRule :> MemoConstraint;
}
