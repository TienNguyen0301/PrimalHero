# qlui5.sh: quay lui thật .1 và .3 trên source cuối: bản lưu mẫu, bản chơi thật (ca 6), thưởng của QA, thưởng của B (công tắc code cũ tắt/bật)
cd ~/lam_viec/ph_b432; S=${1:-s5}
mot(){ o=$1; T=20 bash lui.sh ${S}_$o $o
  d=$PWD/ql_${S}gb_$o; mkdir -p $d; cp w/game/tests/test_b43_gateb_lui.{gd,tscn} w/game/tests/test_b43_qa5_cu.{gd,tscn} w/game/tests/b43_lui_thuong.{gd,tscn} $o/game/tests/
  bash chayg.sh w test_b43_gateb ${S}_gb_${o}_1 600 ca6 $d; bash chayg.sh $o test_b43_gateb_lui ${S}_gb_${o}_2 300 doc $d; bash chayg.sh w test_b43_gateb_lui ${S}_gb_${o}_3 300 lai $d
  d=$PWD/ql_${S}qa_$o; mkdir -p $d
  bash chayg.sh w test_b43_qa5 ${S}_qa_${o}_1 400 lui_ghi $d; bash chayg.sh $o test_b43_qa5_cu ${S}_qa_${o}_2 200 $d; bash chayg.sh w test_b43_qa5 ${S}_qa_${o}_3 400 lui_lai $d
  g=$PWD/ql_${S}th_$o/goc; mkdir -p $g; bash chayg.sh w test_b43_thuong ${S}_th_${o}_1 600 lui_ghi $g
  for c in tat bat; do e=$PWD/ql_${S}th_$o/$c; mkdir -p $e; cp $g/*.json $e/; bash chayg.sh $o b43_lui_thuong ${S}_th_${o}_2$c 300 $e $c; bash chayg.sh w test_b43_thuong ${S}_th_${o}_3$c 600 lui_lai $e; done; }
export -f mot; export S; printf 'a1\na3\n' | xargs -P 2 -I{} bash -c 'mot {}' > log/${S}_qlui.rc 2>&1
grep -v 'rc=0/0' log/${S}_qlui.rc; for f in log/${S}_*_[123]*.log log/${S}_a?_ql?.log; do echo "$(basename $f .log): $(grep -E '[0-9]+ test, [0-9]+ hỏng|HONG' $f | tail -2 | cut -c1-160 | tr '\n' '|')"; done
