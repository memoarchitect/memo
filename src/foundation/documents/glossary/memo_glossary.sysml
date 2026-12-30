// Glossary and abbreviations database.
//
// Projects define reusable `GlossaryTerm` and `Abbreviation` entries in their
// model and reference them in documents (`{{term:...}}`, `{{abbr:...}}`, or
// plain mentions). The document compiler builds per-document Glossary and
// Abbreviations tables containing only the entries used in each document.
package memo_artifacts_glossary {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_artifacts_core::*;

    part def GlossaryTerm :> MemoArtifact {
        @MemoIdentity { :>> label = "Glossary term"; }
        attribute term : String;
        attribute definition : String[0..1];
        attribute category : String[0..1];
        attribute sourceReference : String[0..1];
        attribute aliases : String[0..*];
    }

    part def Abbreviation :> MemoArtifact {
        @MemoIdentity { :>> label = "Abbreviation"; }
        attribute shortForm : String;
        attribute expansion : String;
        attribute category : String[0..1];
        attribute sourceReference : String[0..1];
    }
}
