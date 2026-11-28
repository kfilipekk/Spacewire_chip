#source me. oss-cad-suite for sim and formal, the venv and pdk for hardening
H=${TT_HOME:-$HOME/Code/tt/ihp}
OSS_CAD=${OSS_CAD:-$HOME/Code/fpga_space/tools/oss-cad-suite}
export PDK_ROOT=${PDK_ROOT:-$H/pdk}
export PDK=ihp-sg13cmos5l
#ci puts oss-cad-suite on the path itself
if [ -f "$OSS_CAD/environment" ]; then
    . "$OSS_CAD/environment"
fi
