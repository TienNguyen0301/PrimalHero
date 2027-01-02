#!/bin/bash
# soatca.sh <cây> <file...>: soát cú pháp nhiều file cùng lúc
O=$(mktemp -d /home/tiennh/lam_viec/ph_b4x/tam/o.XXXX); trap 'rm -rf "$O"' EXIT
for f in "${@:2}"; do bash ~/lam_viec/ph_b4x/xep.sh bash ~/lam_viec/ph_b4x/soat.sh $1 res://$f > $O/$(basename $f) & done; wait; cat $O/* | sort -u
