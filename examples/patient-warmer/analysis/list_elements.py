"""List the elements of one kind, with their labels and where they are declared.

    python3 list_elements.py [kind]        (default: Requirement)
"""
import sys

import memo_model

kind = sys.argv[1] if len(sys.argv) > 1 else "Requirement"
model = memo_model.load()

for element in model.of_kind(kind):
    print(f"{element.name}: {element.label} ({element.file}:{element.line})")
