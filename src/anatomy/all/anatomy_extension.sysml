// The anatomy extension's public facade: the vocabulary every FMA class is written with.
// The classes themselves, more than 100,000, are in `memo_extension_anatomy_fma`, which a
// model that names a structure imports beside this one. The facade leaves it out, so that a
// model that needs the vocabulary only does not take in all of anatomy.
package memo_extension_anatomy {
    // The name the extension is shown by, in the sidebar and wherever Architect lists extensions.
    @memo_core_elements::MemoIdentity { :>> label = "Anatomy"; }

    public import memo_extension_anatomy_vocabulary::*;
    public import memo_extension_anatomy_selector::*;
    public import memo_extension_anatomy_presets::*;
}
