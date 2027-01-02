# E — UI/UX mở khoá, chuyến phụ, biến thể, bản đồ (02/01/2027)

Đề xuất, chưa sửa mã. Theo `0_CHOT_CUA_LEAD.md`. Số dòng đọc ở `~/lam_viec/ph_b4x/bay/game` (đang có người sửa, có thể lệch).
Khung vẽ dưới đây là 540x960; trong mã toạ độ gấp đôi (rộng 1080).

## 1. Khuôn chung "mở một thứ"

| Bước | Làm gì |
|---|---|
| 1. Vật thật | Mọc ra ngay chỗ của nó: cổng trên lưng, ô đất trên lưng, món rơi từ bục. Nảy một cái + tiếng `jingle_mo_khoa` (như `turtle_hud.gd` `_appear`). Không popup. |
| 2. Nhãn | 1 hình + tối đa 3 từ, **gắn trên đầu vật** (theo vật, không nằm giữa màn). |
| 3. Mũi tên | Dùng đúng mũi tên vàng của `turtle_guide.gd`, chỉ một. Vật ở trong màn menu thì: mũi tên vào tab, rồi vào ô. |
| 4. Thử ngay | Đứng vào / chạm vào là dùng được trong cùng buổi, không tốn đồ. |
| 5. Tắt | Nhãn và mũi tên tắt khi đã thử. Bỏ lơ: tắt khi xuống đất, sáng sau hiện lại **một** lần, rồi thôi (vật vẫn còn). |

**Hàng đợi** (file mới `scripts/b4x/reveal.gd`):
- Mỗi sáng nhiều nhất **một** thứ. Thứ khác chờ sáng sau, trong lúc chờ **chưa mọc** và chưa có dấu đỏ.
- Thứ tự: vũ khí mới > cổng/chuyến mới > biến thể > ô đất > thú cưỡi đầu tiên > đồ cự thú > skin.
- Chỉ chạy khi: đang ở trên lưng, ban ngày, hết thoại sáng, băng tên nơi đã tắt (`_naming()`), không đánh. Ngày trùm và 43–45 không mở gì.
- Cờ `mo:<khoá>` trong `rua.flags`, xuống đĩa cùng mốc sáng. Không thêm điểm ghi.
- **Không đè ô việc/tên nơi:** nhãn gắn trên vật. Thông báo còn lại: `Notice.View.top` phải ≥ `goal.offset_bottom + 16` khi ô việc đang hiện (đặt ở chỗ `goal.offset_top` trong `turtle_hud.gd`). Ảnh `log/ngay/9.jpg` đang đè đúng chỗ này, 4/7 khung.

### Thông báo `loot.emit` hiện có
"Hình" = `Notice.say("pic", "icon số|icon số")`, không chữ. Sửa gốc ở `turtle_hud.gd:_on_loot`: mặc định mọi tin nhận đồ thành "pic", chỉ ngoại lệ mới có nhãn. Lưu ý `HudGate.young()` đã làm vậy cho chương 1; ngày 9 trở đi vẫn ra bảng chữ.

| file:dòng | Tin | Xử |
|---|---|---|
| `progress.gd:208` | Vũ khí mới + mô tả | Qua khuôn mở: món + tên (vd "Boomerang"). Bỏ mô tả. |
| `progress.gd:298` | Mở đồ bậc N + câu Lõi | Rút: hình "evolve", "core +N". Mũi tên tới tab Nhân vật chỉ khi có món đủ cấp 10. |
| `progress.gd:300` | +N Lõi Thú + câu | Hình "core +N". |
| `progress.gd:328` | Trang bị lên cấp / bậc | Hình: món + "up". |
| `progress.gd:373` | Skin mới | Bỏ bảng; chỉ dấu ở tab Skin. |
| `progress.gd:597` | Thuần được X, chở về... | Hình: thú, "wood +N", "stone +N", "core +N". |
| `progress.gd:671–672` | "Thú cưỡi mới" / "3 thú cưỡi mới, ... đang chờ trong màn Nhân vật" | **Bỏ cả hai.** Con đầu tiên đời: qua khuôn mở (thú đứng ở chuồng, nhãn "Cưỡi"). Sau đó chỉ dấu "!" trên ô thú (đã có `new:`). |
| `progress.gd:690` | Đồ cho cự thú | Bỏ bảng; dấu ở tab Cự thú (đã có `tg_ready`). |
| `progress.gd:789` | Đồ mua trong gói | Hình: món + "up" (người chơi đang ở cửa hàng). |
| `turtle_world.gd:585` | Tới vùng mới, dân góp... | Băng tên nơi đã có. Rút: "wood +N", "stone +N" bay về ví. |
| `turtle_world.gd:586` | X đã về làng | Bỏ. Người đó đứng giữa làng, bong bóng tim. |
| `turtle_world.gd:596` | "Mở thêm 2 ô đất / Dựng được Lều dân và Chuồng thú" | Bỏ bảng. Qua khuôn mở: 2 ô đất sáng lên, nhãn hình búa + "Đất mới". Nếu sáng đó đã có thứ khác thì dời sáng sau. |
| `turtle_world.gd:600` | Quái con tha đồ về | Hình: "paw", "wood +N", "stone +N". |
| `turtle_world.gd:1462` | Chiến lợi phẩm: ... | Hình: "trophy", món. |

`turtle_world.gd:595` gọi dồn skin + thú + đồ cự thú cùng sáng: sau bảng trên chỉ còn dấu đỏ, không còn chồng bảng. Giữ tổng nơi có dấu đỏ ≤3 (F §5.3); cổng không dùng dấu đỏ.

## 2. Chuyến phụ

**Cổng trên lưng:** `env_gate_keystone`, cạnh chỗ xuống đất nhưng lệch đủ để không bước nhầm; cao khoảng 2 lần hero (phải thử tỉ lệ). Chỉ có từ ngày 9, sau `Tribe.beaten(1)`.

| Trạng thái | Nhìn thấy |
|---|---|
| Có nơi chưa qua | Lòng cổng phát sáng ấm (texture glow sẵn), hạt nhỏ bay lên |
| Đã qua hết, còn sao | Sáng dịu, 1 sao nhỏ trên đỉnh |
| Đã xuống đất / ngày trùm / 43–45 | Cổng tắt sáng; đứng vào hiện hình ổ khoá + hình "trùm" hoặc "go_village" |

Đứng cạnh (2,5 m): trên đỉnh cổng hiện hình nơi + 3 sao. Đứng vào 0,8 s: mở thẻ. Không có nút mới trên HUD.

```
 540x960  — thẻ chọn chuyến
┌──────────────────────────────┐
│ [hình cổng]             [X]  │  80
│ ┌──────────────────────────┐ │
│ │  ảnh bìa nơi (480x220)   │ │
│ │  Giếng Đá        ★ ☆ ☆   │ │  tên ≤3 từ
│ ├──────────────────────────┤ │
│ │ [▲bẫy⃠] [đá→☠] [⌛1:30]    │ │  3 điều kiện sao, sáng cái đã đạt
│ │ Thưởng: (●Sỏi đôi) ✓     │ │  hình biến thể; đã lấy thì có ✓
│ │        [   ▶ Đi   ]      │ │  nút 480x90
│ └──────────────────────────┘ │
│ ┌────────┐ ┌────────┐        │  nơi đã biết khác: ảnh nhỏ + sao
│ │ ảnh ★☆☆│ │ ảnh 🔒 │        │  khoá: chỉ hình + ổ khoá, không tên
│ └────────┘ └────────┘        │
│           ‹ vuốt ›           │
└──────────────────────────────┘
```
Chỉ hiện nơi đã mở và **tối đa một** nơi khoá kế tiếp.

- **Vào:** "Đi" → tối dần 0,4 s → hiện ở cổng đầu vào của nơi đó; tên nơi 1,2 s. HUD bỏ: ví, đồng hồ, ba lô, thanh tab, nút cột. Thêm: 3 sao nhỏ chỗ đồng hồ, tắt dần khi mất điều kiện. Vẫn một mũi tên.
- **Thắng:** bục đá ở phòng cuối nâng lên, **vật thưởng nổi trên bục** (biến thể = vũ khí phát sáng). Bước tới là cầm và mặc luôn; 3 quái yếu mọc ra, đánh bằng kiểu mới ngay tại đó (không rơi đồ). Xong, cổng ra sáng.
- Về lưng: sao bay vào cổng. Lần đầu nhận biến thể: nhãn "Sỏi đôi" trên đầu hero, không mở menu ép.
- **Thua:** gục → tối dần → đứng dậy trước cổng trên lưng, máu đầy, cổng vẫn sáng. Không bảng "Thất bại", không chữ.
- **Thoát giữa chừng:** cổng đầu vào vẫn ở sau lưng, đứng vào 1,5 s (thanh mảnh đầy dần dưới chân cổng) là về. Không thêm nút. Chưa có nút tạm dừng nào hiện từ ngày 4 (`turtle_hud.gd:27`), nên không dựa vào menu như C §1 ghi.
- **Tắt app:** mở lại đúng sáng đó, trên lưng; chỉ ghi khi thắng.

## 3. Biến thể vũ khí trong thẻ vũ khí

Chỗ đặt: `kit_screen.gd:_info` nhánh vũ khí (dòng ~232), qua `_sheet(..., more)`: thêm `_variant_box(id)` **trên** khối kỹ năng. Thẻ đã dày: khi loại đó có biến thể thì thu thang 8 bậc (`KitParts.Ladder`) còn một hàng nhỏ, và phải qua test tràn chữ.

```
 540x960 — trong thẻ Ná
┌──────────────────────────────┐
│ [Ná] Bậc 2 · Cấp 4/10   [X]  │
│ [⚔ 24]        [⏱ 1,1]        │
│ ┌──────────────────────────┐ │
│ │ khung diễn 480x170       │ │  vòng lặp 2 s: hero chấm, 3 quái chấm,
│ │  ●→ · · ◦ ◦              │ │  đạn bay đúng kiểu đang chọn
│ └──────────────────────────┘ │
│   (●)      (●●)      (🔒)    │  Gốc · A · B, ô tròn 100
│   Gốc     Sỏi đôi   Sỏi nạp  │
│  [👟▲]  [●●▲]   [⚔▼]         │  được (xanh, ▲) | mất (đỏ, ▼)
│ [ khối kỹ năng như cũ ]      │
│ [ Mang ]      [ Nâng cấp ]   │
└──────────────────────────────┘
```

Hiểu bằng hình:
- Khung diễn vẽ 2D bằng `_draw` (không SubViewport): chạm ô nào diễn ô đó, kể cả ô khoá.
- Dưới khung diễn có bàn tay trên cần (hình sẵn trong hướng dẫn): đang kéo = chạy, nhả = đứng. Đây là thứ cho biết "đổi cách chạy".

| Biến thể | Được ▲ | Mất ▼ |
|---|---|---|
| Sỏi đôi | giày + 2 viên | 1 viên nhỏ |
| Sỏi nạp | 4 viên dồn | giày (chạy không bắn) |
| Lao chông | lao cắm + quái chậm | lao nhỏ |
| Lao phanh | tay dừng + tia chớp | lao nặng nhỏ hơn |

- **Đổi:** chạm ô tròn là mặc luôn, có tiếng `len_do`; miễn phí. Chỉ đổi trên lưng ban ngày (cùng điều kiện `can_trait`); lúc khác chạm thì hiện ổ khoá + hình "go_village".
- **Ô khoá:** hiện hình cổng. Chạm: "Di tích: Giếng Đá" (≤4 từ thì cắt còn "Giếng Đá") và mũi tên tới cổng khi đóng thẻ. Không bộ đếm (theo lead).
- Vũ khí không ở ô chính: hàng ô mờ, có hình "Cầm chính".
- Ngoài thẻ: ô vũ khí lúc đánh thêm một chấm hình biến thể ở góc, không thêm nút.

## 4. Bản đồ hành trình

Từ ngày 9 tab Bản đồ là `turtle/journey_screen.gd` (`turtle_main.gd:200–202`); `journey_map_screen.gd` chỉ cho chương 1, **không đổi**.

- Đường 45 ngày vẫn là nét to duy nhất.
- **Đang lộ ngày sau** và cần sửa: thẻ "Cứu X", "Trùm ngày N", ảnh mặt `FACE` của ngày chưa tới (`_node`); tên vùng, tên trùm, bóng cự thú của chặng khoá (`_lock`).
  - Ngày sau: chỉ chấm nhỏ, không số, không mặt, không thẻ. Trùm của chặng đang đi giữ 1 hình "boss" làm đích, không ngày, không tên.
  - Chặng khoá: nền tối + ổ khoá. Hết.
- **Nhánh phụ:** nét đứt ngắn rẽ ra từ nút của ngày mở nơi đó, đầu nhánh là hình tròn 1 icon (di tích = "gate", thú huyền thoại = đầu thú) + 3 sao nhỏ. **Chỉ vẽ nơi đã vào ít nhất một lần.** Thú chưa hạ: dấu "paw".
- Chạm nhánh: hiện thẻ như mục 2 nhưng không có nút "Đi" (lối vào duy nhất là cổng).
- Góc trên: ★ đã lấy / ★ của những nơi đã biết (không đếm nơi chưa biết).

## 5. Kệ trưng bày trên lưng

Cần, nhưng SHOULD, làm sau cùng. Bản rẻ nhất:
- 3 bệ đá thấp (`env_stepping_stone` phóng cao) cạnh cổng, không chiếm ô đất, không va chạm.
- Qua một nơi: vật của nơi đó đặt lên bệ (`env_quartz`, `env_heart_stone`, `env_bell`), trên vật là 3 sao Sprite3D.
- Bệ trống chỉ có cho nơi **đã thấy trên thẻ cổng** mà chưa qua: đó là "còn thiếu gì".
- Đứng cạnh: không thêm chữ, không màn riêng.

## 6. Việc UI cho prototype (theo thứ tự)

| # | Việc | File | Ghi chú |
|---|---|---|---|
| 1 | Dẹp bảng chồng: bảng mục 1, đẩy `Notice.top` dưới ô việc | `turtle_hud.gd`, `progress.gd`, `turtle_world.gd` | Làm được ngay, không đợi chuyến phụ. Chỉ đổi hành vi từ ngày 8; không đụng 1–7 |
| 2 | Hàng đợi mở khoá | mới `b4x/reveal.gd`, `turtle_guide.gd` | Mỗi sáng một thứ |
| 3 | Cổng + 3 trạng thái | `turtle_world.gd` (`_make_back`, `home_goal`) | Cờ `b4x.on.side` |
| 4 | Thẻ chọn chuyến | mới `side/side_screen.gd`, thêm vào `services/late.gd` | Dùng `Board`, `KitParts` |
| 5 | HUD trong chuyến, thắng/thua/ra | mới `side/side_run.gd`, `turtle_hud.gd` | Đi cùng khung của C |
| 6 | Hàng biến thể + khung diễn | `ui/kit_screen.gd`, mới `ui/variant_demo.gd` | Sau khi D có dữ liệu `variants` |
| 7 | Sửa lộ ngày sau + nhánh phụ | `turtle/journey_screen.gd` | Phần sửa lộ làm riêng được |
| 8 | Kệ trưng bày | `turtle_world.gd` | SHOULD |
| 9 | Chụp kiểm | `tests/chup_ngay.gd` thêm `phu=<nơi>`; test tràn chữ cho 2 màn mới | |

Hình cần ChatGPT vẽ (cùng nét bộ `assets/ui/icons`, không chữ trong ảnh):

| Hình | Mô tả | Tạm dùng |
|---|---|---|
| Biến thể N1 | hai viên sỏi bay tách hai hướng | 2 lần `w_pebble` |
| N2 | bốn viên sỏi xếp vòng quanh ná | `sk_boulder` |
| L1 | cây lao cắm nghiêng xuống đất, đá toé | `wp_spear_1` |
| L2 | cây lao và vệt phanh bụi | `sk_javelins` |
| Sao: tránh bẫy | đá rơi gạch chéo | `shield` |
| Sao: địa hình hạ quái | tảng đá đè dấu đầu lâu | `stone` |
| Sao: giờ | đồng hồ cát | `cooldown` |
| Bìa Giếng Đá (960x440) | giếng đá cổ trong mỏ đá, tảng đá nứt, ánh ấm | ảnh chụp trong game |
| Bàn tay kéo/nhả cần | hai hình | hình tay hướng dẫn sẵn có |

Sẵn dùng: `env_gate_keystone`, `gate` (icons2), `star`, `star_off`, `lock`, `paw`, `boss`, `check`, `go_village`, `hammer`, `trophy`. Không cần vẽ cho thú huyền thoại (icon `mt_*`).

## 7. Che hết chữ thì hiểu nhờ đâu

| Thứ mở | Hiểu nhờ |
|---|---|
| Cổng | Vật mới, đang sáng, mũi tên chỉ vào, đứng vào là có thẻ |
| Thẻ chuyến | Ảnh nơi, 3 sao trống, hình thưởng, một nút ▶ |
| Điều kiện sao | 3 icon; sao tắt ngay lúc phạm, nên thấy nhân quả |
| Thắng | Vật nổi trên bục, cầm lên, đạn bay khác ngay, có quái để thử |
| Thua | Đứng dậy trước cổng còn sáng, ví và máu y nguyên |
| Thoát | Cổng vào còn đó, thanh đầy dần |
| Biến thể | Khung diễn lặp, tay kéo/nhả, ▲ xanh ▼ đỏ |
| Ô biến thể khoá | Hình cổng, mũi tên về cổng |
| Đất mới | Ô đất sáng, hình búa |
| Thú cưỡi đầu | Con thú đứng ở chuồng, bước tới là cưỡi |
| Nhánh trên bản đồ | Đường rẽ, hình cổng/đầu thú, sao |
| Kệ | Bệ có vật và bệ trống |

Chỗ yếu nhất, phải cho người thử thật: (1) điều kiện sao bằng icon; (2) cái "mất" của biến thể; (3) đứng ở cổng để thoát, dễ không ai nghĩ ra, nên mũi tên xanh "về" trỏ vào cổng đó như đang trỏ về đuôi rùa.

## Cần chủ dự án duyệt thêm
- Sửa việc lộ ngày sau ở bản đồ 45 ngày (chặng khoá hiện mất tên và bóng cự thú).
- Bỏ bảng "thú cưỡi mới", "đồ cho cự thú", "skin mới", chỉ còn dấu trên tab.
