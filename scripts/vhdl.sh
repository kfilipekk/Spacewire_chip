#!/usr/bin/env bash
#all the vhdl through one ghdl run into src/generated/pemu.v. tt_tool would
#convert each file on its own, which breaks entities across files, so the
#flow and the tests use this file instead. --check diffs without writing
set -e
here=$(cd "$(dirname "$0")/.." && pwd)
. "$here/scripts/env.sh" >/dev/null
cd "$here/src/vhdl"
FILES="pemu_pkg.vhdl prog_mem.vhdl host_spi.vhdl engine.vhdl tdc.vhdl pemu_core.vhdl pemu_top.vhdl"
out=$(mktemp)
ghdl synth --std=08 -Wno-binding --out=verilog $FILES -e tt_um_kfilipekk_pemu > "$out"
if [ "$1" = "--check" ]; then
    diff -q "$out" "$here/src/generated/pemu.v" >/dev/null || { echo "src/generated/pemu.v is stale, run scripts/vhdl.sh"; rm "$out"; exit 1; }
    rm "$out"; echo "generated verilog up to date"
else
    mv "$out" "$here/src/generated/pemu.v"; echo "wrote src/generated/pemu.v"
fi
