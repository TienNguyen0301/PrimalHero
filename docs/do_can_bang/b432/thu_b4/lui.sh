# lui.sh <tên> [cây cũ=a1]: quay lui ba bước bằng b43_quay_lui (cây w ghi, cây cũ đọc rồi ghi lại, cây w mở lại)
R=~/lam_viec/ph_b432; o=${2:-a1}; d=$R/ql_$1; mkdir -p $d; cp $R/w/game/tests/b43_quay_lui.gd $R/$o/game/tests/ql_moi.gd; sed 's/b43_quay_lui.gd/ql_moi.gd/' $R/w/game/tests/b43_quay_lui.tscn > $R/$o/game/tests/ql_moi.tscn
bash $R/chayg.sh w b43_quay_lui $1_ql1 200 ghi $d; bash $R/chayg.sh $o ql_moi $1_ql2 200 doc $d; bash $R/chayg.sh w b43_quay_lui $1_ql3 200 lai $d
grep -h "HONG \|SCRIPT ERROR\|QUAY_LUI" $R/log/$1_ql?.log | cut -c1-200 | tail -${T:-8}
