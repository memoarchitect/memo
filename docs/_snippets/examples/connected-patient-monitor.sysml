part lcMonitor : LogicalComponent {
    @MemoIdentity { :>> providedId = "CPM-LC-001"; :>> label = "Bedside monitor"; }
    attribute :>> responsibility = "Acquire and display vitals; publish measurements.";
    out port pSpo2Out : LogicalPort { out item spo2 :> spo2Item; }
}

part lcGateway : LogicalComponent {
    @MemoIdentity { :>> providedId = "CPM-LC-002"; :>> label = "Ward gateway"; }
    attribute :>> responsibility = "Aggregate device data; bridge device LAN to hospital network.";
    in port pSpo2In : LogicalPort { in item spo2 :> spo2Item; }
    out port pHl7Out : LogicalPort;
}

item spo2Item : LogicalExchangeItem {
    @MemoIdentity { :>> providedId = "CPM-IT-001"; :>> label = "SpO2 measurement"; }
    attribute :>> contentKind = FlowContentKind::measurement;
    attribute :>> unit = "%";
    attribute :>> timestampRequired = true;
    attribute :>> codes = mdcSpo2;
}

interface ifHl7Feed : SoftwareInterface connect lcGateway.pHl7Out to lcCdrService.pHl7In {
    @MemoIdentity { :>> providedId = "CPM-IF-001"; :>> label = "Gateway to cdr feed"; }
    attribute :>> protocol = "HL7 FHIR REST over TLS 1.3";
    attribute :>> securityCriticality = CriticalityKind::high;
    attribute :>> direction = DirectionKind::output;
    attribute :>> patientContactInterface = false;
}

part tbHospitalEdge : TrustBoundary {
    @MemoIdentity { :>> providedId = "CPM-TB-001"; :>> label = "Device lan to hospital network"; }
}


