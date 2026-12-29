# MD-21: hai cây chép hẳn asset, import song song; asset gốc và hai cây không được đổi, kết quả test phải giống lúc chạy một mình
W=~/lam_viec/ph_b432; G=~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64; cd $W
man(){ (cd $1/game && find . -path ./.godot -prune -o -type f -print0 | sort -z | xargs -0 sha256sum); }
for a in a1 a2; do mkdir -p $a && tar c -C w --exclude=./game/.godot --exclude=./.git --exclude=./docs . | tar x -C $a; done
man w > log/man_w0; man a1 > log/man_a1; man a2 > log/man_a2; cmp log/man_w0 log/man_a1 && echo "chép đủ $(wc -l < log/man_w0) file, link: $(find a1 a2 -type l | wc -l)"
im(){ mkdir -p xdg/$1; XDG_DATA_HOME=$W/xdg/$1 $G --headless --path $1/game --import > log/imp_$1.log 2>&1; echo "$1 import rc=$? lỗi=$(grep -cE 'SCRIPT|Parse Error|^ERROR' log/imp_$1.log)"; }
im a1 & im a2 & wait
for a in w a1 a2; do man $a | cmp - log/man_w0 && echo "$a: asset không đổi sau hai lượt import"; done
rm -rf xdg/a1 xdg/a2
(cd a1; env -u XDG_DATA_HOME bash tools/ph_test.sh b43_save > ../log/cl_a1.log 2>&1) & (cd a2; env -u XDG_DATA_HOME bash tools/ph_test.sh b43_save > ../log/cl_a2.log 2>&1) & wait
(cd w; env -u XDG_DATA_HOME bash tools/ph_test.sh b43_save > ../log/cl_w.log 2>&1)
for a in a1 a2 w; do echo "$a $(grep ^B43_SAVE log/cl_$a.log) bản lưu riêng: $(ls -d $a/game/.godot/test_data/* | tr '\n' ' ')"; done
diff <(grep -E 'DAT|HONG' log/cl_a1.log) <(grep -E 'DAT|HONG' log/cl_w.log) && diff <(grep -E 'DAT|HONG' log/cl_a2.log) <(grep -E 'DAT|HONG' log/cl_w.log) && echo "ba kết quả giống nhau"; echo XONG
