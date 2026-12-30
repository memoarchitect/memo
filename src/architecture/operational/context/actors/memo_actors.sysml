// Operational participants interact with the system. A stakeholder — someone
// with a concern about the system who need not interact with it — is a native
// SysML notion (a Part in a stakeholder membership on a concern or viewpoint),
// not a separate MEMO type; the same Part may fill both roles. "User" is
// reserved for a human who interacts with the medical device. A User is also a
// `MemoResource`: staff are a resource with a capacity cost rate, and are
// already the performers, so there is no "personnel" resource kind, which would
// be a second spelling of User.
package memo_architecture_operational_context_actors {
    private import ScalarValues::*;

    private import memo_core_elements::*;
    private import memo_core_enumerations_operational::*;

    abstract part def OperationalParticipant specializes MemoPart {
        @MemoIdentity { :>> label = "Operational participant"; }
        attribute actorKind : ActorKind;
        attribute trainingLevel : String;
        attribute responsibility : String;
    }

    // A human who interacts with the medical device (IEC 62366-1 intended user).
    // User is the only human actor type: do not add an alternative type name.
    // The human actor. The specific role is given by actorKind
    // (patient / clinician / caregiver / technician / administrator); the
    // role-specific fields below are set only for the relevant actorKind.
    part def User specializes OperationalParticipant, MemoResource {
        @MemoIdentity { :>> label = "User"; }
        attribute userPopulation : String;
        attribute impairmentConsiderations : String;
        attribute intendedTraining : String;
        attribute intendedQualification : String;
        attribute clinicalRole : String[0..1];
        attribute patientPopulation : String[0..1];
        attribute layCaregiver : Boolean[0..1];
        attribute serviceScope : String[0..1];
    }

    // An actor that is not the device's user, such as a threat or a person present
    // who does not use the device. An organization, an external system or a device is
    // an OperationalEntity. `actor` is a SysML keyword, hence the prefix.
    part def MemoActor specializes OperationalParticipant {
        @MemoIdentity { :>> label = "Actor"; }
    }
}
