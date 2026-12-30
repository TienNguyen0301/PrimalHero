#!/usr/bin/env bash
# chay_ma_tran.sh "<các phương án>" <các rng...>: 4 bản lưu x phương án x rng, tối đa 2 Godot cùng lúc; bỏ qua lượt đã xong
E=~/lam_viec/ph_b432/plan5/endgame; V=$1; shift
declare -A T=([P0]="pa=P0" [P1a]="pa=P1 rs=0.15" [P1b]="pa=P1 rs=0.10" [P2thu]="pa=P2thu" [P2vk]="pa=P2vk" [P2nua]="pa=P2nua" [P3]="pa=P3 cap_g=150 cap_d=110" [P4a]="pa=P4a" [P4b]="pa=P4b")
for r in "$@"; do for v in $V; do for b in A_23 B_7 C_23 D_7; do grep -qs '^TONG ' $E/log/$v-$b-r$r.log || echo "$v-$b-r$r $b $r ${T[$v]}"; done; done; done | xargs -P 2 -I{} bash -c 'bash ~/lam_viec/ph_b432/xep.sh bash '$E'/mot.sh $1' _ {}
