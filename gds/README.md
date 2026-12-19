# Submitted layout

The layout Tiny Tapeout gets, hardened locally and sent through its custom
GDS action (`.github/workflows/gds.yaml`), because the stock GitHub harden
runs past the 6 hour job limit.

| File | What |
| --- | --- |
| `tt_um_kfilipekk_pemu.gds.gz` | the GDS, md5 `9d87b493e72b5593e2e69c9869c8e03c` unpacked |
| `tt_um_kfilipekk_pemu.lef` | its abstract |
| `tt_um_kfilipekk_pemu.v.gz` | the routed gate level netlist, md5 `e8076b2bd94a31fb0f832f4ee0f6cf1f` unpacked |

Built as `eng24` (v3.3, the host write count at 0x8007) from the tree at
commit `e5fb6af`; `src/` and `info.yaml` have not changed since. v3.2's
layout was `eng23c`, from `1c9d3ff`. LibreLane 3.1.0.dev4 with `src/config.json` and
`librelane_plugin_pemu`, then one round of `Pemu.PostRouteSizeup`
(`PEMU_SIZEUP_ROUNDS` 1, margin 0.5 ns), all inside one harden. The same flow is
`./scripts/harden.sh <tag>` with `PEMU_SIZEUP_ROUNDS` set to 1 (`eng24` took
10 h 45 min on 16 cores shared with other jobs). Signoff, the Tiny Tapeout
precheck, gate level and SDF runs and the fault campaign on this layout are
in `docs/verification.md`; PEX and power were measured on v3.2's `eng23c`.
