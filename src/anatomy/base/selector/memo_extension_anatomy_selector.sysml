// What part of human anatomy a project generated for itself with MEMO 1.1. The package now
// ships every class (`memo_extension_anatomy_fma`), so a selector selects nothing any more. It
// stays declared for the projects that still hold one: they keep resolving.
package memo_extension_anatomy_selector {
    private import ScalarValues::*;
    private import memo_core_elements::*;

    // Seed classes by FMA id (`fma7148` is the stomach), and how many levels of
    // their parts to include. Every class a selected class names, and every
    // ancestor of one, is included as well, so nothing FMA states about a
    // selected class is lost.
    part def AnatomySelector specializes MemoPart {
        @MemoIdentity { :>> label = "Anatomy selector"; }
        attribute fmaSeeds : String[1..*];
        attribute partDepth : Integer default 2;
    }
}
