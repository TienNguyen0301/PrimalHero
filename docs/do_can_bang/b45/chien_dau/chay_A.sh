#!/usr/bin/env bash
# Một chỗ đo duy nhất (bash xepdo.sh chay_het.sh), một Godot mỗi lúc; gọi lại là chạy tiếp.
cd ~/lam_viec/ph_b432/plan6/chien_dau; export TRONG_CHO=1
for p in "viec1a viec1" "viec1b viec1" "viec5 viec5"; do set -- $p; python3 chay.py $1.json $2.jsonl 1; done
echo HET
