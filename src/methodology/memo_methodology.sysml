// The default methodology's public package. The ontology's `memo` package holds the vocabulary alone, so a
// project that plans its work by this methodology imports this package beside it:
//
//     private import memo::*;
//     private import memo_methodology::*;
//
// Each part is also reached by path: `memo_methodology::core`, `memo_methodology::gates`.
package memo_methodology {
    public import memo_methodology_core::*;
    public import memo_methodology_rules::*;
    public import memo_methodology_patterns::*;
    public import memo_methodology_workflow::*;
    public import memo_methodology_gates::*;
    public import memo_methodology_profiles::*;

    alias archetypes for memo_namespace_methodology_archetypes;
    alias core for memo_namespace_methodology_core;
    alias gates for memo_namespace_methodology_gates;
    alias patterns for memo_namespace_methodology_patterns;
    alias profiles for memo_namespace_methodology_profiles;
    alias rules for memo_namespace_methodology_rules;
    alias viewpoints for memo_namespace_methodology_viewpoints;
    alias workflow for memo_namespace_methodology_workflow;
}

package memo_namespace_methodology_archetypes {
    public import memo_methodology_archetypes::*;
}

package memo_namespace_methodology_core {
    public import memo_methodology_core::*;
}

package memo_namespace_methodology_gates {
    public import memo_methodology_gates::*;
}

package memo_namespace_methodology_patterns {
    public import memo_methodology_patterns::*;
}

package memo_namespace_methodology_profiles {
    public import memo_methodology_profiles::*;
}

package memo_namespace_methodology_rules {
    public import memo_methodology_rules::*;
}

package memo_namespace_methodology_viewpoints {
    public import memo_methodology_viewpoints::*;
}

package memo_namespace_methodology_workflow {
    public import memo_methodology_workflow::*;
}
