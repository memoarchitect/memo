"""Follow each requirement to what satisfies it, and on to the hazards that software controls."""
import memo_model

model = memo_model.load()

for requirement in model.of_kind("Requirement"):
    print(requirement.label)
    for part in requirement.linked("SatisfyRequirementUsage"):
        print(f"  satisfied by {part.label}")
        for control in part.linked("ControlImplementedBy"):
            print(f"    which implements {control.label}")
            for hazard in control.linked("Mitigates"):
                print(f"      which mitigates {hazard.label}")
