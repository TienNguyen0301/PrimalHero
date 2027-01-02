#!/bin/bash
# asset.sh <phần> <thư mục ra> [loc=…]: render model bằng va_asset
A=~/lam_viec/ph_b4x/audit; P=$1; O=$2; shift 2; mkdir -p $O; T=$(mktemp -d ~/lam_viec/ph_b4x/tam/va.XXXX); trap 'rm -rf "$T"' EXIT
XDG_DATA_HOME=$T bash ~/lam_viec/ph_b4x/xep.sh timeout ${TO:-900} xvfb-run -a -s "-screen 0 800x800x24" ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path $A/game --resolution 64x64 --audio-driver Dummy res://tests/va_asset.tscn -- phan=$P out=$O "$@" > $T/log 2>&1
echo "== $P rc=$?"; grep -a "SCRIPT ERROR\|Parse Error\|XONG\|  at: .*gd" $T/log | sort | uniq -c | head -12
