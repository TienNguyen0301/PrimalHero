#!/usr/bin/env bash
# vẽ nốt nổ (bổ sung khung thiếu) rồi bụi, một tiến trình mỗi loại chạy song song
cd ~/lam_viec/ph_b4x/vfx/tools/vfx; B=/home/tiennh/lam_viec/ph_b4x/tam/bk2
nice -n 8 blender -b $B/no_a/scene.blend -P ve_khung.py -- no_a dam $B/f_no_a 256 8 2-38:32 > $B/vf_no_a.log 2>&1 &
nice -n 8 blender -b $B/bui_a_2/scene.blend -P ve_khung.py -- bui_a dam $B/f_bui_a 256 8 2-32:32 > $B/vf_bui_a.log 2>&1 & wait
ls $B/f_no_a | wc -l; ls $B/f_bui_a | wc -l; grep -h Error $B/vf_*.log | head
