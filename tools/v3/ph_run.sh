#!/usr/bin/env bash
# Dung model Primal Hero, toi da 4 Blender cung luc. tools/v3/ph_run.sh <set> <none|glb> <id...>   (POSES="idle:0.5,run:0.25" cho con vat)
cd "$(dirname "$0")/../.." || exit 1
SET=$1; OUT=$2; shift 2
T="${PHTMP:-/tmp/ph}"; export T SET OUT POSES; mkdir -p "$T/$SET"
one() {
  a=(--set="$SET" --only="$1" --shots="$T/$SET"); [ "$OUT" = none ] && a+=(--out=none); [ -n "$POSES" ] && a+=(--poses="$POSES")
  nice -n 5 timeout 400 blender -b -t 1 -P tools/v3/prop_build.py -- "${a[@]}" > "$T/$SET/$1.log" 2>&1
  grep -E '^PROP|^GLB|Error|error:|line [0-9]+|CHAN VOI|^XONG' "$T/$SET/$1.log" || echo "LOI $1: $T/$SET/$1.log"
}
export -f one
printf '%s\n' "$@" | xargs -P4 -I{} bash -c 'one {}'
