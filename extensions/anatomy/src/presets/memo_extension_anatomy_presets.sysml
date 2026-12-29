// The selectors shipped for MEMO 1.1 (see memo_extension_anatomy_selector). Nothing needs one now.
package memo_extension_anatomy_presets {
    private import memo_extension_anatomy_selector::*;

    // Esophagus, stomach, duodenum and jejunum: the organs of bariatric and
    // upper gastrointestinal surgery.
    part upperGastrointestinal : AnatomySelector {
        attribute :>> fmaSeeds = ("fma7131", "fma7148", "fma7206", "fma7207");
        attribute :>> partDepth = 3;
    }
}
