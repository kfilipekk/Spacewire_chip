#!/usr/bin/env bash
#quick area estimate with yosys and the cmos5l typical library, seconds
#instead of a full harden. scripts/area.sh [top]
set -e
here=$(cd "$(dirname "$0")/.." && pwd)
. "$here/scripts/env.sh" >/dev/null
LIB=$(ls "$PDK_ROOT"/ciel/ihp-sg13/versions/*/ihp-sg13cmos5l/libs.ref/sg13cmos5l_stdcell/lib/sg13cmos5l_stdcell_typ_1p20V_25C.lib | head -1)
TOP=${1:-$(grep -oP 'top_module:\s*"\K[^"]+' "$here/info.yaml")}
SRC=$(grep -oP '^\s*- "\K[^"]+(?=")' "$here/info.yaml" | sed "s#^#$here/src/#" | tr '\n' ' ')
yosys -q -p "read_liberty -lib $LIB; read_verilog -sv $SRC; synth -top $TOP -flatten; dfflibmap -liberty $LIB; abc -liberty $LIB; opt_clean; tee -o /dev/stdout stat -liberty $LIB" \
    | grep -E "Chip area|cells$|Number of cells"
#an 8x4 tile is 1724 x 711 um, about 1.2 mm2, of which roughly 75% is usable
