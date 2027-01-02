#!/usr/bin/env bash
# hoiquy.sh <cây trong ph_b4x> <tên> [phần...]: hồi quy đầy đủ, 2 Godot
sed 's#export D=$W/$1#export D=$HOME/lam_viec/ph_b4x/$1#; s#O=$W/log/reg_$2#O=$HOME/lam_viec/ph_b4x/log/reg_$2#; s#b43_\*|b44_\*|b45_\*|rules#b43_*|b44_*|b45_*|b4x_*|rules#; s#ph_b432/xep.sh#ph_b4x/xep.sh#' ~/lam_viec/ph_b432/regq.sh > ~/lam_viec/ph_b4x/_regq.sh
PP=${PP:-2} bash ~/lam_viec/ph_b4x/_regq.sh "$@"
