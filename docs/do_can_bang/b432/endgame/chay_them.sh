#!/usr/bin/env bash
# thêm seed cho P0 và phương án tốt nhất; kèm bot GỐC (G0, rng 1 2) để đối chiếu P0 không đổi hành vi
E=~/lam_viec/ph_b432/plan5/endgame
$E/chay_ma_tran.sh "P0 P2nua" 3 4
for r in 1 2; do for b in A_23 B_7 C_23 D_7; do echo "G0-$b-r$r $b $r"; done; done | CANH=bot_b4_goc xargs -P 2 -I{} bash -c 'bash ~/lam_viec/ph_b432/xep.sh bash '$E'/mot.sh $1' _ {}
