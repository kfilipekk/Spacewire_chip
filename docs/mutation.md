# Mutation Testing

`tools/mutate.py` measures how well the cocotb RTL test suite detects single-point
faults injected into the VHDL RTL. Every mutant is synthesized through GHDL
(`./scripts/vhdl.sh`) into `src/generated/pemu.v` and simulated against the
chosen cocotb modules, which check the RTL against the cycle-exact reference
model `tools/iss.py` (`test/lockstep.py`).

## Method

### Target files and operators

`python3 tools/mutate.py list` deterministically scans four core RTL files on
`v3.4` and assigns each candidate site a stable id (`m0001` through `m1121`):

| file | sites |
| --- | ---: |
| `src/vhdl/engine.vhdl` | 371 |
| `src/vhdl/host_spi.vhdl` | 56 |
| `src/vhdl/pemu_core.vhdl` | 529 |
| `src/vhdl/tdc.vhdl` | 165 |
| **total** | **1121** |

Only executable VHDL code outside string literals is scanned. Comments and
`--psl` formal lines are never mutated. Six textual operators are applied:

| op | transformation |
| --- | --- |
| `and_or` | `and` <-> `or` (whole words, excluding `xor`/`xnor`/`nand`/`nor`) |
| `eq_neq` | `=` <-> `/=` (excluding `<=`, `>=`, `:=`, `=>`) |
| `add_sub` | `+` <-> `-` in binary arithmetic (excluding `downto`/`to` range bounds and unary signs) |
| `bit_flip` | `'0'` <-> `'1'` character literals |
| `lt_le` | `<` <-> `<=` in relational expressions (excluding signal assignment `<=` and `<>`) |
| `drop_not` | remove a `not` operator |

### Evaluation and scoring

`tools/mutate.py run` samples `N` sites with `--seed S` (or evaluates an
explicit `--sites` list, or all 1,121 sites with `--n 0`). `--tests` accepts
semicolon-separated fail-fast stages (and `--tests2` appends a final stage) so
fast tests run first and slow suites (`test_lockstep`) run only on survivors,
reusing the compiled `sim_build` from stage 0. For each mutant, a worker:

1. Copies the repository directories needed for synthesis and simulation into an
   isolated scratch directory under `test/sim_build/mutate_work` (inside the
   worktree, not `/tmp`, and sets `TMPDIR` inside the scratch copy).
2. Applies the single mutation to the scratch copy.
3. Runs `./scripts/vhdl.sh` wrapped in `~/Code/tt/ihp/bin/capped` (memory cap,
   no swap). If GHDL rejects the mutated VHDL (for example, mixing `and` and
   `or` without parentheses in VHDL), the mutant is recorded as `not_compiled`
   and excluded from the score denominator.
4. Runs each stage's `make -C test COCOTB_TEST_MODULES=<modules> WAVES=0` under
   `capped` with a per-stage timeout. A timeout is recorded separately as
   `timeout` (never inflated into `killed`). If a stage exits non-zero or
   `test/results.xml` has any `<failure>`/`<error>` (or zero test cases), the
   mutant is `killed` and remaining stages are skipped; if every stage passes,
   the mutant is `survived`.
5. Removes the scratch directory and appends a row to the CSV
   (`site,file,line,op,result,seconds`).

`tools/mutate.py report` computes `score = killed / compiled` with a 95% Wilson
score interval, prints tables by file and operator, and lists every surviving
mutant with its original and mutated lines so a reviewer can separate
equivalent mutants from genuine test gaps.

## v3.4 100-mutant campaign

A 100-mutant random sample (`--n 100 --seed 1`) was evaluated against the full
main cocotb regression in fail-fast stages:

```bash
. scripts/env.sh
python3 tools/mutate.py run --n 100 --seed 1 --jobs 6 --mem 2 --timeout 2400 \
    --tests "test_bus,test_v33;test_random;test_v32,test_v34;test_v31,test_fault;test,test_i2cdoc,test_spwtime;test_lockstep" \
    --csv test/sim_build/mutate_100.csv
python3 tools/mutate.py report --csv test/sim_build/mutate_100.csv
```

Note on execution: the first pass ran Stages 0-3 cleanly (killing 67/90 compiled
mutants in `< 520 s` each), while the 23 mutants reaching `test_lockstep` hit
the initial 900 s stage timeout (because clean `test_lockstep` takes ~15 min).
After updating `tools/mutate.py` to separate `timeout` from `killed`, all 23
Stage-4 mutants were re-evaluated explicitly with `--sites` and `--timeout 2400`
(`0` timeouts; 9 killed, 14 survived) and merged into the final CSV archived at
`archive/eng25b/mutate_100_final.csv`.

- Sample: 100 sites (`--seed 1`), **90 compiled**, 10 `not_compiled`, **0 `timeout`**.
- Raw cocotb mutation score: **76/90 (84.4%, 95% CI 75.6-90.5%)**.
- Excluding the 6 provably equivalent survivors: **76/84 (90.5%, 95% CI
  82.3-95.1%)** killed by cocotb alone, and **78/84 (92.9%, 95% CI
  85.3-96.7%)** killed by cocotb + `formal/top.sby`.

### By file

| file | compiled | killed | survived | not_compiled | raw score (95% CI) |
| --- | ---: | ---: | ---: | ---: | --- |
| `src/vhdl/engine.vhdl` | 27 | 25 | 2 | 1 | 25/27 (92.6%, 95% CI 76.6-97.9%) |
| `src/vhdl/host_spi.vhdl` | 5 | 5 | 0 | 0 | 5/5 (100.0%, 95% CI 56.6-100.0%) |
| `src/vhdl/pemu_core.vhdl` | 40 | 32 | 8 | 6 | 32/40 (80.0%, 95% CI 65.2-89.5%) |
| `src/vhdl/tdc.vhdl` | 18 | 14 | 4 | 3 | 14/18 (77.8%, 95% CI 54.8-91.0%) |
| **total** | **90** | **76** | **14** | **10** | **76/90 (84.4%, 95% CI 75.6-90.5%)** |

### By operator

| op | compiled | killed | survived | not_compiled | raw score (95% CI) |
| --- | ---: | ---: | ---: | ---: | --- |
| `and_or` | 10 | 9 | 1 | 8 | 9/10 (90.0%, 95% CI 59.6-98.2%) |
| `eq_neq` | 27 | 22 | 5 | 0 | 22/27 (81.5%, 95% CI 63.3-91.8%) |
| `add_sub` | 5 | 5 | 0 | 2 | 5/5 (100.0%, 95% CI 56.6-100.0%) |
| `bit_flip` | 48 | 40 | 8 | 0 | 40/48 (83.3%, 95% CI 70.4-91.3%) |

### Triage of all 14 surviving mutants

Manual inspection of every surviving mutant separates equivalent mutants (6),
mutants already killed by SymbiYosys formal proofs (2), and genuine cocotb test
gaps (6):

#### Equivalent mutants (6)

1. `m0059` `src/vhdl/engine.vhdl:247` (`bit_flip`): `val := (0 => ln, 1 => not ln, others => '0')` -> `'1'`.
   `val` is passed immediately to `write_pins(..., 1 or 2, val)`, masking bits
   2..31; upper bits are never observable.
2. `m0336` `src/vhdl/engine.vhdl:667` (`and_or`): `if popped and join_tx` -> `if popped or join_tx` inside `if popped or (rx_pop_go and join_rx)`.
   Because `join_tx` and `join_rx` are mutually exclusive, `join_tx = '1'`
   implies `popped = '1'`; when `popped = '1'` and `join_tx = '0'`, writing
   `v.tx(FIFO_DEPTH - 1)` only touches the vacated top slot (tx level <= 1),
   which is never read before being overwritten.
3. `m0752` `src/vhdl/pemu_core.vhdl:633` (`bit_flip`): `dac_out <= '0'` -> `'1'` on reset.
   Gated off by `dac_en <= '0'` on reset and overwritten on the first rising
   clock edge.
4. `m0759` `src/vhdl/pemu_core.vhdl:641` (`bit_flip`): `ew <= (others => (others => '0'))` -> `'1'` on reset.
   Gated off by `ew_on <= (others => '0')` on reset; never read until `ew_on`
   is written.
5. `m0968` `src/vhdl/tdc.vhdl:49` (`bit_flip`): `code3 <= (others => '0')` -> `'1'` on reset.
   Gated off by `e3 <= '0'` on reset and overwritten on the first clock.
6. `m1063` `src/vhdl/tdc.vhdl:294` (`bit_flip`): `rem_v <= (others => '0')` -> `'1'` on reset.
   `step` resets to `0`, so the first clock overwrites `rem_v <= (others => '0')`
   before `rem_v` is ever read.

#### Killed by formal proofs (2)

7. `m0778` `src/vhdl/pemu_core.vhdl:656` (`eq_neq`): `if we = '1' and tgt(k) = '1' and addr(4 downto 0) = 17` -> `tgt(k) /= '1'`.
   Pre-computation of early breakpoint match `bp_eq(k)` on register write;
   proved and caught by `bp_eq_tracks` in `formal/top.sby`.
8. `m0781` `src/vhdl/pemu_core.vhdl:656` (`eq_neq`): `addr(4 downto 0) = 17` -> `addr(4 downto 0) /= 17`.
   Same `bp_eq(k)` pre-computation; caught by `bp_eq_tracks` in `formal/top.sby`.

#### Genuine cocotb test gaps (6)

9. `m0582` `src/vhdl/pemu_core.vhdl:473` (`eq_neq`): `wdt_auto = '1' and (we = '1' or re = '1')` -> `we /= '1'`.
   `test_v32` exercises manual WDT kick and timeout, not `wdt_auto = '1'`
   expiring while idle.
10. `m0768` `src/vhdl/pemu_core.vhdl:646` (`bit_flip`): `hr_rd <= '0'` -> `'1'` on reset.
    Creates a 1-cycle spurious host-read pipeline valid bit on cycle 0 after
    reset release (cleared on cycle 1); no test issues an SPI read on cycle 0.
11. `m0807` `src/vhdl/pemu_core.vhdl:687` (`bit_flip`): `enable <= (others => '0')` -> `(others => '1')` on `wdt_mode = '0'` safe-state expiry.
    `test_v32` verifies `wdt_safe` forces pins Hi-Z/low and sets `wdt_fired`,
    without asserting `enable` stays `0` after `wdt_safe` is later cleared.
12. `m0873` `src/vhdl/pemu_core.vhdl:770` (`eq_neq`): `if wdat(8) = '1' then wdt_fired <= '0'` -> `wdat(8) /= '1'`.
    `test_v32` clears `wdt_fired` via kick (`wdat(15) = '1'`), not via bit 8
    write-1-to-clear alone.
13. `m1053` `src/vhdl/tdc.vhdl:254` (`eq_neq`): `cmask(1) <= (others => '1') when ring1 = '1' else mask` -> `ring1 /= '1'`.
    In RTL simulation (`cal = 92`), edges never reach taps beyond `cal`, so
    swapping the channel-1 tap mask between ring and normal modes did not fire
    a mismatch without perturbing `cal` low.
14. `m1067` `src/vhdl/tdc.vhdl:298` (`bit_flip`): `hold <= (others => '0')` -> `(others => '1')` on reset.
    Delays channel-1 ring calibration capture by 7 clocks immediately after
    reset release.

## Running a full campaign

Always source `scripts/env.sh` first so `ghdl`, `iverilog`, `vvp`, and `cocotb`
are on `PATH`. Each worker runs under `~/Code/tt/ihp/bin/capped` (no swap);
pick `--jobs` and `--mem` to stay well inside available RAM.

To include the six held-out protocol cocotb modules as well, append
`test_ho_usb_ls_device,test_ho_ps2_device,test_ho_i2s_tx,test_ho_miller_tx,test_ho_cec,test_ho_dcf77_tx`
as a final semicolon-separated stage in `--tests`. Pass `--n 0` to evaluate all
1,121 sites exhaustively.

### Harness unit tests

```bash
. scripts/env.sh
python3 -m pytest -q tools/test_mutate.py
```

## Limits

- **Textual operators only**: sites are found lexically per line/statement, not
  from a full VHDL AST. Some mutations produce invalid VHDL (such as mixing
  `and` and `or` at the same precedence level) and are filtered out as
  `not_compiled`.
- **Equivalent mutants are not removed automatically**: reset values overwritten
  before first read or dead bits masked downstream are counted as `survived`
  until triaged by hand.
- **No fail-fast inside a single cocotb module**: cocotb runs every
  `@cocotb.test()` inside a module even after an earlier test fails; splitting
  fast and slow modules with `;` in `--tests` minimizes wasted simulation time.
