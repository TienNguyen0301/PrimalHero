#!/bin/bash
# dungweb.sh <cây>: tắt 8785 (của mình), dựng gói ban_thu3, bật lại
cd ~/lam_viec/ph_b4x; bash lead/tools/ban_alpha.sh dung ban_thu3; bash xep.sh bash lead/tools/ban_alpha.sh --dien-tap ~/lam_viec/ph_b4x/$1 ~/lam_viec/ph_b4x/ban_thu3 primal-hero-alpha-ngay23 > log/dung.txt 2>&1 || { tail -5 log/dung.txt; exit 1; }
setsid nohup bash lead/tools/ban_alpha.sh chay ban_thu3 8785 > log/chay.txt 2>&1 < /dev/null; tail -2 log/chay.txt; head -1 log/dung.txt
