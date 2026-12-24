"""Find what is missing: hazards with no risk control, and requirements nothing satisfies."""
import memo_model

model = memo_model.load()

for hazard in model.of_kind("Hazard"):
    if not hazard.linked("Mitigates"):
        print(f"No risk control: {hazard.label} ({hazard.file}:{hazard.line})")

for requirement in model.of_kind("Requirement"):
    if not requirement.linked("SatisfyRequirementUsage"):
        print(f"Not satisfied: {requirement.label} ({requirement.file}:{requirement.line})")
