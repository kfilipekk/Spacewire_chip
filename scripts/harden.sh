#!/usr/bin/env bash
#harden the working tree with the same steps as the gds action
#scripts/harden.sh [tag]  -> $TT_HOME/build-<tag>, log next to it
#tt_tool wants a git head, so it runs on a scratch copy with one commit
set -e
here=$(cd "$(dirname "$0")/.." && pwd)
. "$here/scripts/env.sh"
T=${1:-x}
B="$H/build-$T"
rm -rf "$B" && mkdir -p "$B"
(cd "$here" && tar --exclude=.git --exclude=runs --exclude=test/sim_build -cf - .) | tar -xf - -C "$B"
ln -s "$H/tt-support-tools" "$B/tt"
cd "$B"
git init -q && git add -A && git -c user.name=b -c user.email=b@b commit -qm b
. "$H/venv/bin/activate"
./tt/tt_tool.py --create-user-config --pdk $PDK
./tt/tt_tool.py --harden --pdk $PDK
./tt/tt_tool.py --print-stats --pdk $PDK || true
echo "gds: $B/runs/wokwi/final/gds"
