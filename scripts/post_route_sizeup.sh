#!/usr/bin/env bash
#scripts/post_route_sizeup.sh <base build> <new tag> [in odb] [spef] [margin]
#one round of post_route_sizeup.tcl on a routed harden: the base build's
#routed odb (the plugin's last sizeup round if it ran, else detailed
#routing's, or in odb, a previous round's) is upsized and
#rerouted, put in a copy of the base build as build-<new tag>, and that
#runs librelane from there to sta. pass the new build's odb and spef back
#in for another round. SIGNOFF=1 runs on to the end of the flow instead
set -e
here=$(cd "$(dirname "$0")" && pwd)
. "$here/env.sh"
A=$(cd "$1" && pwd)
T=$2
B="$H/build-$T"
R="$A/runs/wokwi"
drt=$(ls -d "$R"/*-openroad-detailedrouting | head -1)
last=$(ls "$R"/*-pemu-postroutesizeup/*-sizeup/*.odb 2>/dev/null | sort -V | tail -1)
in=${3:-${last:-$(ls "$drt"/*.odb | head -1)}}
spef=${4:-$(ls "$R"/*-openroad-rcx/nom/*.spef | head -1)}
margin=${5:-1.0}
env_tcl=$(ls "$R"/*-openroad-stapostpnr/nom_slow_1p08V_125C/_env*.tcl | head -1)
guide=$(ls "$R"/*-openroad-resizertimingpostgrt/after_grt.guide | tail -1)
lib=$(ls -d $PDK_ROOT/ciel/ihp-sg13/versions/*/$PDK/libs.ref/sg13cmos5l_stdcell/lib | head -1)/sg13cmos5l_stdcell_slow_1p08V_125C.lib
mkdir -p "$H/eco"
out="$H/eco/$T"
docker run --rm -v "$HOME:$HOME" -v "$here:$here" \
    -e ENV_TCL="$env_tcl" -e IN_ODB="$in" -e GUIDE="$guide" -e SPEF="$spef" -e LIB="$lib" \
    -e OUT="$out" -e MARGIN="$margin" \
    ghcr.io/librelane/librelane:3.1.0.dev4 openroad -exit -no_splash -threads 16 \
    "$here/post_route_sizeup.tcl" > "$out.log" 2>&1
grep -A1 "^sizeup:" "$out.log"
#the copy keeps everything up to detailed routing, with this odb in it
rm -rf "$B" && cp -a "$A" "$B"
cd "$B/runs/wokwi"
step=$(basename "$drt")
for d in $(ls -d [0-9]*); do
    [ "${d%%-*}" -gt "${step%%-*}" ] && rm -rf "$d"
done
rm -rf final
cp "$out.odb" "$step/tt_um_kfilipekk_pemu.odb"
#librelane's state holds absolute paths into the base build
a=$(basename "$A")
grep -rl "$a" . --include=*.json | xargs -r sed -i "s|$a|build-$T|g"
sed -i "s|$a|build-$T|g" "$B/src/config_merged.json"
cd "$B"
. "$H/venv/bin/activate"
to="--to OpenROAD.STAPostPNR"
[ -n "$SIGNOFF" ] && to=""
python -m librelane --docker-no-tty --dockerized --pdk-root "$PDK_ROOT" --pdk $PDK \
    --run-tag wokwi --force-run-dir runs/wokwi --from Odb.RemoveRoutingObstructions $to \
    -e odb="$B/runs/wokwi/$step/tt_um_kfilipekk_pemu.odb" src/config_merged.json > "$H/build-$T.log" 2>&1 || true
sta=$(ls -d runs/wokwi/*-openroad-stapostpnr | tail -1)
for c in nom_fast_1p32V_m40C nom_typ_1p20V_25C nom_slow_1p08V_125C; do
    echo "$c setup $(tail -1 $sta/$c/ws.max.rpt | awk '{print $NF}') hold $(tail -1 $sta/$c/ws.min.rpt | awk '{print $NF}')"
done
echo "next round: $0 $A <tag> $B/runs/wokwi/$step/tt_um_kfilipekk_pemu.odb $(ls $B/runs/wokwi/*-openroad-rcx/nom/*.spef | head -1)"
