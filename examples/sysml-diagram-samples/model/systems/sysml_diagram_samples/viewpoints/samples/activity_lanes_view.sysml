package memo_examples_sysml_diagram_samples_samples_activity_lanes_view {
    private import memo::*;
    // Activity lane sample. One flow whose steps carry a stage, a step two
    // people do together, a step nobody is given, a check that sends the work
    // back, and items named on the lines.
    private import ScalarValues::*;


    item def ParcelLabel specializes InterfaceItem { attribute :>> itemKind = InterfaceItemKind::data; }
    item def PackedParcel specializes InterfaceItem { attribute :>> itemKind = InterfaceItemKind::material; }

    part packer : User { @MemoIdentity { :>> label = "Packer"; } }
    part checker : User { @MemoIdentity { :>> label = "Checker"; } }
    part labelPrinter : LogicalComponent { @MemoIdentity { :>> label = "Label printer"; } }

    action packParcel : SystemFunction {
        @MemoIdentity { :>> label = "Pack a parcel"; }
        attribute sealIntact : Boolean;

        action pickGoods : SystemFunction { @MemoIdentity { :>> label = "Pick the goods"; } attribute stage = "Prepare"; }
        action printLabel : SystemFunction { @MemoIdentity { :>> label = "Print the label"; } attribute stage = "Prepare"; out item parcelLabel : ParcelLabel; }
        merge packAgain;
        action wrapGoods : SystemFunction { @MemoIdentity { :>> label = "Wrap the goods"; } attribute stage = "Pack"; in item parcelLabel : ParcelLabel; out item parcel : PackedParcel; }
        action sealBox : SystemFunction { @MemoIdentity { :>> label = "Seal the box"; } attribute stage = "Pack"; in item parcel : PackedParcel; }
        action checkSeal : SystemFunction { @MemoIdentity { :>> label = "Check the seal"; } attribute stage = "Release"; }
        decide sealDecision;
        // Allocated to nobody, and in no stage.
        action moveToDock : SystemFunction { @MemoIdentity { :>> label = "Move to the dock"; } }

        flow labelToWrap of ParcelLabel from printLabel.parcelLabel to wrapGoods.parcelLabel;
        flow parcelToSeal of PackedParcel from wrapGoods.parcel to sealBox.parcel;

        succession first start then pickGoods;
        succession first pickGoods then printLabel;
        succession first printLabel then packAgain;
        succession first packAgain then wrapGoods;
        succession first wrapGoods then sealBox;
        succession first sealBox then checkSeal;
        succession first checkSeal then sealDecision;
        succession first sealDecision if sealIntact == false then packAgain;
        succession first sealDecision if sealIntact == true then moveToDock;
        succession first moveToDock then done;
    }

    allocate packParcel.pickGoods to packer;
    allocate packParcel.printLabel to labelPrinter;
    allocate packParcel.wrapGoods to packer;
    // Two performers share this step.
    allocate packParcel.sealBox to packer;
    allocate packParcel.sealBox to checker;
    allocate packParcel.checkSeal to checker;
}
