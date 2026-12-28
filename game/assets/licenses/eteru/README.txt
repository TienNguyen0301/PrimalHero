Eteru-ThreeJS-VFX (SunneV) - https://github.com/sunnev/Eteru-ThreeJS-VFX - Apache License 2.0 (LICENSE va NOTICE cung thu muc)

Anh chuoi trong assets/vfx/eteru/*.webp duoc ket xuat tu cac hieu ung co san cua du an tren, kieu "toon".
DA SUA DOI: doi mau, cat doan, doi toc do, goc may cui 50 do, dong thanh luoi khung hinh.

  slam     4918 Ochre Tremor        Dam dat
  meteor   4911 Slagfall            Mua da
  spikes    552 Rock Spikes         Gai da
  boulder    28 Heavy Landing       Da tang, Da lan
  rune      579 Floating Slabs      Khien da
  bomb      381 Powder Bomb Blast   Bom
  react    4895 Cinder Bell         Dau ben lua
  ice      4896 Glass Orchard       Bom bang
  toxic    4891 Chalk Bloom         Bom doc
  dust     4891 Chalk Bloom         Bui
  hit       306 Golem Chips         Da trung
  lava      430 Lava Bubbles        Da nham thach
  icehit    328 Ice Impact          Da bang
  thunder   506 Lightning Blast     Da set

Trinh phat scripts/world/flip.gd dua theo cach xuat Godot cua du an do. Cach dung lai: tools/vfx/.

scripts/world/vfx.gd (da vang, vong sang, vet nut) con chuyen the lai mot phan tu src/packs/atlas/impactsKit.js, src/core/glsl/noise.js, src/core/glsl/hash.js,
viet lai bang GDScript va Godot Shading Language, don gian hoa cho dien thoai. Khong dung am thanh hay font nao cua du an do.
