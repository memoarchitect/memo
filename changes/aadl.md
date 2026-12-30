---
ontology: minor
logical: minor
implementation: minor
realization: minor
lower: memo upgrade changes the logical ports that set an AADL attribute, and no published example has one
---
The AADL library is in the implementation package, unmodified. AADL describes software at run time, and the logical layer is independent of technology. `LogicalPort` no longer specializes `AADL::Feature`, so it no longer has the attributes `Actual_Latency`, `Data_Rate`, `Device_Register_Address`, `Latency`, `Source_Name`, `Source_Text` and `Transmission_Type`. Software ports and physical ports have them as before.
