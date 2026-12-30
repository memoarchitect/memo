package memo_core_enumerations_diagrams {
    private import ScalarValues::*;

    // Where a legend gets the value it colours by, when that value is not
    // stored on the element at all but derived from the model.
    enum def LegendSourceKind {
        // Depth in the view's own composition hierarchy: the root is 0, its
        // parts 1, theirs 2. This is what "L0 / L1 / L2" actually means, and
        // the tree already computes it — reading it back out of an id string
        // would make a naming convention load-bearing and break the moment
        // something is renamed or re-parented.
        enum hierarchyDepth;
        // The element's ontology kind, which is a field rather than an
        // attribute — and on a block definition diagram it is usually the only
        // thing worth colouring by, since definitions carry few attributes.
        enum elementKind;
    }

    // What a legend colours. The values are SysML's own usage keywords, so a
    // renderer matches an element's construct directly rather than translating
    // a private vocabulary into one.
    enum def LegendScopeKind {
        // Plural, because `part`, `item`, `port`, `action` and `connection` are
        // SysML keywords and cannot name an enum literal. The renderer maps
        // each to the construct it scopes.
        enum parts;
        enum items;
        enum ports;
        enum actions;
        enum connections;
    }
    // The eight standard SysML v2 view kinds (spec taxonomy). Every
    // diagram view resolves to exactly one of these (Epic KK).
    // How much of an interconnection drawing's port and connector detail is
    // shown. Declared on the view, because how much detail a drawing carries
    // is part of what the drawing IS — a summary IBD and a fully expanded one
    // answer different questions about the same elements.
    // `everything` and `hidden`, not `all` and `none`: both of those are SysML
    // keywords and a literal cannot be named one — the same reason
    // LegendScopeKind is plural. The renderer maps each to the display mode it
    // names.
    enum def PortDisplayKind {
        enum everything;
        enum ports;
        enum hidden;
    }

    enum def ConnectionDisplayKind {
        enum summary;
        enum everything;
        enum hidden;
    }
    enum def DocumentViewKind {
        enum DHF;
        enum SDD;
        enum RMF;
        enum VV;
        enum architectureDescription;
        enum cybersecurityAssessment;
        enum threatModel;
        enum clinical;
        enum usability;
    }

    // The drawing family is independent of the standard SysML view kind.
    enum def MemoDiagramKind {
        enum 'context';
        enum 'activity';
        enum 'tree';
        enum internalBlock;
        enum 'sequence';
        enum stateMachine;
        enum 'general';
    }
}
