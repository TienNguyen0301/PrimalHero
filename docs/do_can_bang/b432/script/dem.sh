R=$W; G=~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64
one(){ read -r d c s <<< "$1"; case $c in rao) h=fence:5,tower:4,spire:2;; choi) h=fence:3,tower:5,spire:2;; esac; n=${d}_${c}_$s; export XDG_DATA_HOME=$R/xdg/dem_$n; mkdir -p $XDG_DATA_HOME; cd $R/wb
timeout 150 $G --headless --fixed-fps 60 --path game res://tests/do_dem.tscn -- ngay=$d do=file file=$(ls $R/bot7/primal-hero/sang_$d.json $R/bot7/*/*/sang_$d.json 2>/dev/null | head -1) cach=choi seed=$s nha=$h > $R/dem/$n.log 2>&1; echo "$n rc=$? $(grep '^DEM' $R/dem/$n.log | cut -c1-420)"; }
export -f one; export R G
for s in 7 11 23; do for d in 21 23; do for c in rao choi; do echo "$d $c $s"; done; done; done | xargs -P 2 -I{} bash -c 'one "{}"'
