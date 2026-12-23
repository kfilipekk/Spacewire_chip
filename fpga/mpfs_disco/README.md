# PolarFire SoC Discovery Kit Port (`MPFS-DISCO-KIT`, `MPFS095T`)

Hardware target for running `pemu` (all 3 engines + TMR + 3x 192-tap carry-chain
TDCs) on the **Microchip PolarFire SoC Discovery Kit** (`MPFS095T-1FCSG325E`,
95k LEs, ~2.8x headroom over `pemu`'s ~34k LUT4 footprint) using **Libero SoC +
Synplify Pro**.

Every package pin, bank voltage, and LED/button polarity in this directory is
verified against Microchip's Rev 2.0 schematic
(`PolarFire_SoC_Discovery_Kit_Rev2_SCH_090423_01.pdf`) and
`polarfire-soc/polarfire-soc-discovery-kit-reference-design`.

## Two Top-Level Modes

1. **Mode A (`mpfs_disco_top.v` - Exact ASIC Twin, Day-1 Bench Target):**
   - Instantiates the unmodified `src/generated/pemu.v` (`tt_um_kfilipekk_pemu`)
     at 50 MHz from onboard oscillator `X3` (`R18`, 10 ppm).
   - Host SPI comes over the onboard USB-C `FT4232H` Channel D UART bridge
     (`W21`/`Y21`, 115200 8N1) when `DIP1` (`U17`) is OFF, or from an external
     SPI host on mikroBUS `J5` (`SCK=E17`, `MOSI=E11`, `MISO=A18`, `CS=C16`)
     when `DIP1` is ON.
   - Pressing physical pushbutton **`SW1` (`T19`)** sends the exact v3.4 `[S0]`
     BIST SPI frame (`addr=0x8018`, `wdat=0x1003`/`0x2003`/`0x3003`, cycling
     copies 0/1/2) into the unmodified ASIC SPI port while the host bus is idle.
     Zero FPGA-only backdoor wires: the exact same SPI frame works on returned
     130 nm silicon.
2. **Mode B (`mpfs_disco_axil_wrapper.v` - Commercial SoC Linux Target):**
   - Wraps `ip/pemu_axil_top.vhdl` as a 32-bit AXI4-Lite slave on PolarFire SoC
     MSS `FIC_0` (`0x6002_0000`, 256 KB window, `MSS_INT_F2M[16]` = PLIC IRQ 134).
   - Driven directly from PolarFire SoC Linux via `linux/pemu_fic0.dtso`
     (ConfigFS `generic-uio`) and `linux/pemu_uio_demo.py` or `sdk/pemu_mmio.c`
     and `host/flight_recorder.py`, with zero external MCU.

## Pin Map Summary (`MPFS095T-1FCSG325E`)

Bank 0 is fixed `1.8 V` (`LVCMOS18`); Bank 1 is `3.3 V` (`LVCMOS33`, verify
jumpers `J45` 1-2 and `J46` 1-2). All LEDs are **active-high** (NPN-driven).

| Function | Board Header / Ref | Package Pin | Bank / Standard | Notes |
| --- | --- | --- | --- | --- |
| `clk_50m` | `X3` 50 MHz osc | `R18` | Bank 0 / `LVCMOS18` | 10 ppm clock |
| `sw2_rst_n` | `SW2` pushbutton | `U18` | Bank 0 / `LVCMOS18` | active-low reset |
| `sw1_fault_n` | `SW1` pushbutton | `T19` | Bank 0 / `LVCMOS18` | active-low `[S0]` TMR BIST button |
| `dip1_ext_spi` | `SW8` DIP1 | `U17` | Bank 0 / `LVCMOS18` | OFF=FTDI UART, ON=mikroBUS SPI |
| `uart_rx` / `uart_tx` | USB-C `J4` Ch D | `W21` / `Y21` | Bank 0 / `LVCMOS18` | 115200 8N1 UART-SPI bridge |
| `led[0..6]` | `LED1..LED7` | `T18,V17,U20,U21,AA18,V16,U15` | Bank 0 / `LVCMOS18` | `[0]` hb, `[1]` RED fault `uo[6]`, `[2]` irq, `[3]` cs, `[4]` `uo[2]`, `[5]` pps, `[6]` rst_n |
| `pps` (`ui[3]`, Ch0) | `J10-7` (`RPI_GPIO4`) | `E12` | Bank 1 / `LVCMOS33` | clock-capable |
| `pin_in[0..3]` (pins 0-3) | `J10-11,12,13,15` | `G18,E10,F21,F20` | Bank 1 / `LVCMOS33` | `pin_in[1]`/`[3]` clock-capable |
| `pin_out[0..5]` (`uo[2..7]`) | `J10-16,18,22,29,31,32` | `E21,F19,A19,D17,D18,B20` | Bank 1 / `LVCMOS33` | `[0]`=`uo[2]` DTC TX, `[4]`=`uo[6]` fault |
| `pin_io[0..1]` (I2C SDA/SCL) | `J10-3` / `J10-5` | `E18` / `F18` | Bank 1 / `LVCMOS33` | **onboard 10k pull-ups to 3.3 V already populated** |
| `pin_io[2..7]` (pins 12-17) | `J10-33,35,36,37,38,40` | `A15,B19,B15,B17,B14,E13` | Bank 1 / `LVCMOS33` | bidirectional 3.3 V |

## Build Commands (Libero SoC Silver, Free License)

### Mode A (Standalone Exact ASIC Twin)

```bash
libero SCRIPT:fpga/mpfs_disco/build_mode_a.tcl LOGFILE:fpga/mpfs_disco/build_mode_a.log
```

Program over USB-C `J4` Channel A (embedded FlashPro5) using FlashPro Express
with `fpga/mpfs_disco/build_mode_a/export/pemu_mpfs_disco_a.job` (or uncomment
`run_tool -name {PROGRAMDEVICE}` in `build_mode_a.tcl`).

### Mode B (Linux MSS `FIC_0` AXI4-Lite Integration)

1. Generate the base Discovery Kit reference project from Microchip's
   `polarfire-soc-discovery-kit-reference-design`.
2. Import `pemu` sources with `build_mode_b_mss.tcl`, connect
   `mpfs_disco_axil_wrapper_0` to a 32-bit AXI4-Lite slave port on
   `FIC0_INITIATOR` at `0x6002_0000..0x6005_FFFF`, and wire `irq_o` to
   `MSS_INT_F2M[16]`.
3. On the Discovery Kit Linux console (`MMUART4`, 115200 8N1):

```bash
dtc -@ -O dtb -o pemu_fic0.dtbo pemu_fic0.dtso
mkdir -p /sys/kernel/config/device-tree/overlays/pemu_fic0
cat pemu_fic0.dtbo > /sys/kernel/config/device-tree/overlays/pemu_fic0/dtbo
python3 pemu_uio_demo.py --bist 1
```

## PolarFire TDC & Output-Delay Bring-Up Notes

- **Day-1 sanity check:** If carry-chain placement causes initial calibration
  confusion, set `USE_ARI1 = 0` in `tdc_line.v` to verify the UART bridge,
  `id=0xc10c`, `rev=0x0340`, `cap2=0x001f`, and protocol engines first.
- **PolarFire `ARI1` monotonicity note:** Per `arXiv:2408.06463`, PolarFire
  `ARI1` carry chains can show tap-to-tap holes unless sampled every 3rd tap
  or locked to a single cluster column. Run code-density calibration with the
  ring oscillator (`0x802d = 31`); if DNL holes appear, set `STRIDE = 3` in
  `tdc_line.v` or lock the chain column in `constraints/tdc_floorplan.pdc`.
- **Dynamic sub-ns output delay (`uo[2]`):** `dtc.v` defaults to `USE_IOD = 0`
  (pass-through) for day-1 bring-up. For hardware margin sweeps ("Evil Bus"),
  wire `dtc_iod_pad` onto `pin_out[0]` (`E21`, 128 taps x ~25 ps = ~3.175 ns
  span) or drive `uo[2]` through a `PF_CCC` output using `PHASE_ROTATE`
  (`T_VCO / 2` per step).

## Day-1 Bring-Up & 4+1 Filmed Bench Checklist

Always caption FPGA bench footage clearly:
`RTL ON POLARFIRE SOC FPGA (MPFS095T ARI1 TDC) - 130 NM SILICON NOT BACK YET`.
Record bitstream SHA-256 and archive `.sr` captures, scope screenshots, and
TDC histograms in `bench/`.

### Step 0: Smoke Bring-Up
- [ ] Verify jumpers `J45` 1-2 and `J46` 1-2 (`Bank1 = 3.3 V`).
- [ ] Flash Mode A bitstream; confirm `LED1` (yellow) blinks at ~1.5 Hz and
      `LED7` (yellow, `rst_n`) is lit.
- [ ] Open USB-C FT4232H Channel D UART at 115200 8N1 (`DIP1` OFF) and read
      `0x8000 == 0xc10c`, `0x8002 == 0x0340`, `0x8009 == 0x001f`.
- [ ] Run ring calibration (`0x802d = 31`) and verify `cal` settles cleanly
      with `host/pemu.py(..., clock_hz=50_000_000)`.

### Shot 1: I2C Bus Doctor (Fingertip Capacitance + Stuck-Bus Clear)
- [ ] Plug a 3.3 V BME280 or SSD1306 onto `J10-1` (3.3 V), `J10-6` (GND),
      `J10-3` (`SDA`, `pin_io[0]`), `J10-5` (`SCL`, `pin_io[1]`). Onboard 10k
      pull-ups on `J10-3`/`J10-5` already provide the RC ramp (~2.2 * 10k * C).
- [ ] Probe `J10-3` (`SDA`) on Ch1 of the oscilloscope.
- [ ] Run `host/i2c_doctor.py` (`clock_hz=50_000_000`); touch `SDA` with a
      fingertip on camera and show both the scope rise time slowing and `pemu`'s
      live TDC capacitance readout jumping by ~5-15 pF.
- [ ] Momentarily short `SDA` to `GND` via a 100 ohm resistor to trigger the
      UM10204 9-clock bus clear and timestamped recovery event.

### Shot 2: Speed-of-Light Cable Step (1.00 m vs 2.00 m Coax)
- [ ] Loop `pin_out[0]` (`J10-16`, `uo[2]`) through a 50 ohm series resistor
      and SMA RG316 coax into `pin_in[1]` (`J10-12`, TDC Ch1) with 50 ohm load.
- [ ] Probe TX launch on Scope Ch1 (trigger) and RX arrival on Scope Ch2.
- [ ] Save the 1.00 m RG316 trace as a scope reference, swap to 2.00 m RG316 in
      one unbroken take: Ch2 shifts right by ~4.8 ns and `pemu`'s live TDC
      histogram jumps by the matching ~4.8 ns (single-board two-engine loopback,
      zero clock drift).

### Shot 3: Live Pushbutton `[S0]` TMR Fault Injection (Zero Output Glitch)
- [ ] Stream SpaceWire or UART/1553 frames out of `pin_out[0]` (`J10-16`) to
      both the oscilloscope and `fx2lafw` PulseView decoder.
- [ ] Enable TMR mode with `fault_pin` (`0x8018 = 0x0003`).
- [ ] Press physical pushbutton **`SW1` (`T19`)** on camera: `SW1` injects the
      exact v3.4 `[S0]` SPI frame (`0x8018[13:12]`). Show **`LED2` (RED)**
      lighting up from `uo[6]`, `seu_cnt` (`0x801a`) incrementing live, and
      the oscilloscope + decoder trace staying 100% glitch-free while the host
      resyncs (`0x8019`).

### Shot 4: Live `sigrok` / PulseView Protocol Decode (incl. Held-Out Protocol)
- [ ] Clip the `fx2lafw` 8-ch 24 MHz logic analyser onto `J10` (`pin_out` +
      `pin_io`) and `GND` (`J10-6`).
- [ ] Reprogram the frozen FPGA bitstream on the fly (no re-synthesis) across
      multiple protocols including at least one held-out drand protocol
      (`i2s_tx`, `ps2_device`, `cec`, `dcf77_tx`, `usb_ls_device`, `miller_tx`)
      and capture live decoded frames in PulseView (`.sr` saved to `bench/`).

### Optional Stretch Shot (`[Z1]`): Single-Ended Harness TDR ("Cut the Cable Live")
Only attempt AFTER Shots 1-4 are filmed and archived (strict 2-hour cap):
- [ ] Do NOT use a 50 ohm series resistor into 50 ohm coax (launch sits at
      `0.50 VDD` inside the CMOS threshold dead zone).
- [ ] Use dual-pin asymmetric drive (`120 ohm` series from `pin_out[0]` for
      Open: `0.294 -> 0.709 VDD`; `25 ohm` from `pin_out[1]` for Short:
      `0.667 -> 0.222 VDD`, cable >= 2 m) or matched `50 ohm` + `TLV3502` dual
      comparator (`0.75 / 0.25 VDD`) into TDC Ch1/Ch2.
- [ ] Snip a 3 m RG316 coax live on camera and verify live open-circuit
      distance readout (`v_p * dt / 2`).
