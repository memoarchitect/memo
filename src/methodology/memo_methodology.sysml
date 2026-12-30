// The default methodology's public package. The ontology's `memo` package holds the vocabulary alone, so a
// project that plans its work by this methodology imports this package beside it:
//
//     private import memo::*;
//     private import memo_methodology::*;
package memo_methodology {
    public import memo_methodology_definitions::*;
    public import memo_modeling_steps::*;
    public import memo_methodology_profiles::*;

    alias definitions for memo_methodology_definitions;
    alias modeling_steps for memo_modeling_steps;
    alias profiles for memo_methodology_profiles;
}
