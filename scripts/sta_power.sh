#!/usr/bin/env bash
#scripts/sta_power.sh <build dir> [corner ...]: vectorless opensta power across
#4 switching-activity scenarios (default, idle, active-1eng, active-tmr).
#default corners: typ_1p20V_25C fast_1p32V_m40C slow_1p08V_125C. read-only on build dir.
set -e
if [ $# -lt 1 ]; then
    echo "usage: $0 <build dir> [corner ...]" >&2
    exit 1
fi
here=$(cd "$(dirname "$0")" && pwd)
. "$here/env.sh"
B=$(cd "$1" && pwd)
shift
R=$B/runs/wokwi/final
NL=$R/nl/tt_um_kfilipekk_pemu.nl.v
SPEF=$R/spef/nom/tt_um_kfilipekk_pemu.nom.spef
SDC=$R/sdc/tt_um_kfilipekk_pemu.sdc
L=$(ls -d "$PDK_ROOT"/ciel/ihp-sg13/versions/*/"$PDK"/libs.ref/sg13cmos5l_stdcell/lib | head -1)
if [ $# -gt 0 ]; then
    corners=("$@")
else
    corners=(typ_1p20V_25C fast_1p32V_m40C slow_1p08V_125C)
fi
for c in "${corners[@]}"; do
    lib=$L/sg13cmos5l_stdcell_$c.lib
    nice -n 10 docker run --rm --cpus=1 -v "$HOME:$HOME" -v "$here:$here" \
        -e NL="$NL" -e SPEF="$SPEF" -e SDC="$SDC" -e LIB="$lib" -e CORNER="nom_$c" \
        ghcr.io/librelane/librelane:3.1.0.dev4 sta -no_splash -exit "$here/sta_power.tcl"
done
