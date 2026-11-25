# Formal

`make formal` from the top runs every `.sby` in here with the oss-cad-suite
tools, and fails any task that ends up with no assertions.

Checkers go inside the module they check, under `ifdef FORMAL`, not in a
`bind`: yosys ignores `bind` without a warning and the proof then passes
with nothing in it. A proof is only worth something once it fails on a
deliberate bug, so break the design on purpose before trusting a pass.
