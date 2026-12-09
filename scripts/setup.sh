#!/usr/bin/env bash
#one time setup of the local flow, the same versions tt-gds-action@ttihp27a
#uses for cmos5l. everything lands in $TT_HOME, outside the repo
set -e
H=${TT_HOME:-$HOME/.cache/tt-ihp}
LIBRELANE=3.1.0.dev4
mkdir -p "$H"
[ -d "$H/tt-support-tools" ] || git clone -q https://github.com/TinyTapeout/tt-support-tools "$H/tt-support-tools"
[ -d "$H/venv" ] || uv venv -q -p 3.11 "$H/venv"
. "$H/venv/bin/activate"
uv pip install -q -r "$H/tt-support-tools/requirements.txt" "librelane==$LIBRELANE"
echo "flow ready in $H"
