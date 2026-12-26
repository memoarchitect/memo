package memo_examples_sysml_diagram_samples_samples_sequence_fragments_view {
    private import memo::*;
    // Sequence fragment sample. Two chains on one diagram, one above the other,
    // with the optional, break and parallel fragments, and messages that name
    // the item they carry.
    private import ScalarValues::*;
    private import ModelingMetadata::*;


    part visitor : User { @MemoIdentity { :>> label = "Visitor"; } }
    part kiosk : LogicalComponent { @MemoIdentity { :>> label = "Ticket kiosk"; } }
    part paymentService : LogicalComponent { @MemoIdentity { :>> label = "Payment service"; } }
    part gate : LogicalComponent { @MemoIdentity { :>> label = "Entrance gate"; } }

    item def Ticket specializes InterfaceItem { attribute :>> itemKind = InterfaceItemKind::data; }

    part discountOffered {
        attribute name = "Discount";
        attribute fragmentType = "opt";
        attribute guard = "visitor has a discount code";
    }
    part paymentRefused {
        attribute name = "Payment refused";
        attribute fragmentType = "break";
        attribute guard = "payment refused";
    }
    part issueTogether {
        attribute name = "Issue";
        attribute fragmentType = "par";
    }

    action buyTicketScenario : OperativeScenario {
        @MemoIdentity { :>> label = "Visitor buys a ticket"; }
        attribute :>> pathSummary = "Choose, pay, receive the ticket.";
    }

    action buyTicket : FunctionalFlow {
        @MemoIdentity { :>> label = "Buy a ticket"; }
        action chooseTicket { @MemoIdentity { :>> label = "Choose a ticket"; } attribute stepOrder = "1"; }
        action applyDiscount { @MemoIdentity { :>> label = "Apply the discount"; } attribute stepOrder = "2"; attribute fragment = "discountOffered"; }
        action requestPayment { @MemoIdentity { :>> label = "Request payment"; } attribute stepOrder = "3"; attribute exchangeItem = "PaymentRequest"; }
        action cancelSale { @MemoIdentity { :>> label = "Cancel the sale"; } attribute stepOrder = "4"; attribute fragment = "paymentRefused"; }
        action printTicket { @MemoIdentity { :>> label = "Print the ticket"; } attribute stepOrder = "5"; attribute fragment = "issueTogether"; out item ticket : Ticket; }
        action registerTicket { @MemoIdentity { :>> label = "Register the ticket"; } attribute stepOrder = "6"; attribute fragment = "issueTogether"; }
        first start then chooseTicket;
        first chooseTicket then applyDiscount;
        first applyDiscount then requestPayment;
        first requestPayment then cancelSale;
        first cancelSale then printTicket;
        first printTicket then registerTicket;
        first registerTicket then done;
    }
    #refinement dependency buyTicket to buyTicketScenario;

    action enterBuilding : FunctionalFlow {
        @MemoIdentity { :>> label = "Enter the building"; }
        action showTicket { @MemoIdentity { :>> label = "Show the ticket"; } attribute stepOrder = "1"; attribute exchangeItem = "Ticket"; }
        action checkTicket { @MemoIdentity { :>> label = "Check the ticket"; } attribute stepOrder = "2"; }
        action openGate { @MemoIdentity { :>> label = "Open the gate"; } attribute stepOrder = "3"; }
        first start then showTicket;
        first showTicket then checkTicket;
        first checkTicket then openGate;
        first openGate then done;
    }

    allocate buyTicket.chooseTicket to visitor;
    allocate buyTicket.applyDiscount to kiosk;
    allocate buyTicket.requestPayment to paymentService;
    allocate buyTicket.cancelSale to kiosk;
    allocate buyTicket.printTicket to kiosk;
    allocate buyTicket.registerTicket to gate;
    allocate enterBuilding.showTicket to visitor;
    allocate enterBuilding.checkTicket to gate;
    allocate enterBuilding.openGate to gate;
}
