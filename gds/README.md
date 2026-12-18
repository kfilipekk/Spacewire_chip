# Submitted layout

The layout Tiny Tapeout gets, hardened locally and sent through its custom
GDS action (`.github/workflows/gds.yaml`), because the stock GitHub harden
runs past the 6 hour job limit.

| File | What |
| --- | --- |
| `tt_um_kfilipekk_pemu.gds.gz` | the GDS, md5 `7d5956b74aa36b96c26e6379c792d307` unpacked |
| `tt_um_kfilipekk_pemu.lef` | its abstract |
| `tt_um_kfilipekk_pemu.v.gz` | the routed gate level netlist, md5 `576fd373e38de2dfe981583c7cd200d4` unpacked |

Built as `eng23c` from commit `1c9d3ff`; `src/` and `info.yaml` have not
changed since. LibreLane 3.1.0.dev4 with `src/config.json` and
`librelane_plugin_pemu`, then one round of `Pemu.PostRouteSizeup`
(`PEMU_SIZEUP_ROUNDS` 1, margin 0.5 ns). The same flow is
`./scripts/harden.sh <tag>` with `PEMU_SIZEUP_ROUNDS` set to 1 (about 8.5
hours on 16 cores). Signoff, PEX, power and the fault campaign on this
layout are in `docs/verification.md`.
