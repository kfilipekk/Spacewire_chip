#!/usr/bin/env bash
#scripts/sta_tdc_audit.sh <build dir>: sta_tdc_audit.tcl at all three
#corners in the librelane image, csvs and a summary in <build>/tdc_audit
set -e
here=$(cd "$(dirname "$0")" && pwd)
. "$here/env.sh"
B=$(cd "$1" && pwd)
R=$B/runs/wokwi/final
O=$B/tdc_audit
mkdir -p "$O"
L=$(ls -d $PDK_ROOT/ciel/ihp-sg13/versions/*/$PDK/libs.ref/sg13cmos5l_stdcell/lib | head -1)
for c in fast_1p32V_m40C typ_1p20V_25C slow_1p08V_125C; do
    lib=$L/sg13cmos5l_stdcell_$c.lib
    echo "== nom_$c"
    docker run --rm -v "$HOME:$HOME" -v "$here:$here" \
        -e NL="$R/nl/tt_um_kfilipekk_pemu.nl.v" -e SPEF="$R/spef/nom/tt_um_kfilipekk_pemu.nom.spef" \
        -e LIB="$lib" -e OUT="$O/$c" \
        ghcr.io/librelane/librelane:3.1.0.dev4 sta -no_splash -exit "$here/sta_tdc_audit.tcl" 2>&1 \
        | grep -E "^(line|dtc|htap|vtrim)" | tee "$O/$c.txt"
done
