# Submitted layout

The layout Tiny Tapeout gets, hardened locally and sent through its custom
GDS action (`.github/workflows/gds.yaml`), because the stock GitHub harden
runs past the 6 hour job limit.

| File | What |
| --- | --- |
| `tt_um_kfilipekk_pemu.gds.gz` | the GDS, md5 `4ceb45daaf438c46637b5341ea24d2ff` unpacked |
| `tt_um_kfilipekk_pemu.lef` | its abstract |
| `tt_um_kfilipekk_pemu.v.gz` | the routed gate level netlist, md5 `b9d4650a67964b11c33d424ccdc25670` unpacked |

Built as `eng25b` (v3.4: voted host SPI frame state and address, voted control
flops, `uo[6]` fault pin, 0-flop live TMR voter BIST injector at `0x8018[13:12]`,
and ring counter at `0x8008`) from the tree at commit `49aa5cd`; `src/` and
`info.yaml` have not changed since. v3.3's layout was `eng24` (from `e5fb6af`)
and v3.2's was `eng23c` (from `1c9d3ff`). LibreLane 3.1.0.dev4 with
`src/config.json` and `librelane_plugin_pemu`, then one round of
`Pemu.PostRouteSizeup` (`PEMU_SIZEUP_ROUNDS` 1, margin 0.5 ns,
`DRT_ANTENNA_REPAIR_ITERS` 6), all inside one harden. Signoff, the Tiny Tapeout
precheck, gate level and SDF runs, STA TDC/DTC and power audits, and the fault
campaign on this layout are in `docs/verification.md`; RC PEX was measured on
v3.2's `eng23c`.
