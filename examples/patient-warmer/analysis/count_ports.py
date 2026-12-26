"""Count each hardware system's ports by technology, and list what is linked to what."""
from collections import Counter

import memo_model

model = memo_model.load()

for system in model.of_kind("HardwareSystem"):
    ports = system.contents("PhysicalPort")
    print(f"{system.label}: {len(ports)} ports")
    for technology in ("AnalogPort", "DigitalPort", "DiscretePort", "PulsePort", "PowerPort"):
        matching = [port for port in ports if port.is_kind(technology)]
        by_type = Counter(port.types[0].name for port in matching)
        print(f"  {technology}: {len(matching)} {dict(by_type)}")

print("Links")
for link in model.of_kind("PhysicalInterface"):
    source, target = link.ends
    print(f"  {link.name}: {source.name} to {target.name}, {link.value('signalingKind')}")
