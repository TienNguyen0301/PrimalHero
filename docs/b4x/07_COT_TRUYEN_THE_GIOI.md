# 07 — Cốt truyện và thế giới (Agent 7, 31/12/2026)

Chỉ là thiết kế. FACT lấy từ `goi_sach/game` (`data/turtle.json` mục `talk` từ dòng 1313; `data/beasts.json`; `scripts/turtle/turtle_main.gd`, `turtle_world.gd`, `tribe.gd`, `nest_screen.gd`, `chapter_screen.gd`, `turtle_talk.gd`; `scripts/ui/journey_screen.gd`) và `w/docs/KICH_BAN_LANG_TREN_LUNG_RUA.md` (dưới gọi là KB). [SLICE] = cần cho Vertical Slice.

## 0. Năm kết luận
1. Truyện hiện có đủ xương (núi lửa, di cư, Đá Tim, quái cũng chạy nạn, hai ngã rẽ) nhưng **kể bằng lời, rơi vào hộp thoại lúc sáng**, gần như không nằm trên bản đồ. Ngoài thoại chỉ có lồng, ổ quái, rương.
2. Có **một lỗi logic lớn**: Cụ Rùa ăn Đá Tim, rồi cự thú mới lại đòi "viên đá ấm ấy" (mục 1.3, số 1). Sửa trước mọi thứ.
3. Câu hỏi lớn đề xuất: **"Viên đá trong tay mình là của ai?"** Mỗi vùng trả lời một lớp, lớp sau làm lớp trước đổi nghĩa. Các trùm đang hét sẵn "Trả đá đây!", "của ta" nên gần như không phải viết lại mạch.
4. Quái không chết: **đòn đánh đập vỡ lớp tro bám**, chúng tỉnh rồi chạy đi. Giữ nguyên mục tiêu "Hạ N quái", gỡ được mâu thuẫn đạo lý.
5. Slice: Hang Pha Lê **7 ngày**, có bích hoạ, Mèo, ổ trứng, và một khoảnh khắc "mình vừa lấy mất hơi ấm của chúng".

## 1. Truyện đang có

### 1.1 Toàn mạch (FACT)
| Vùng · ngày | Chuyện kể trong game | Cuối vùng |
|---|---|---|
| 1 Rừng Sỏi 1–5 | Cụ Rùa đói, cần Đá Tim; cứu Bụp khỏi lồng tê giác (`m1`–`m5`, `rescue`) | Vua Sừng Đá đòi đá; Cụ Rùa mỏi, có con thú lớn chờ (`win`) |
| 2 Hang Pha Lê 6–13 | Ma Mút chở; cứu Mèo; thấy quái mẹ cõng con (`c4`); ổ quái con (`c8`) | "Ngày xưa quái và người sống chung" (`win2`) |
| 3 Đồng Tro 14–25 | Tê Tê chở; cứu Vèo | "Gùm chỉ sợ núi lửa" (`win3`); ngã rẽ Gùm |
| 4 Tim Núi Lửa 26–40 | Ba Sừng chở; cứu Gầm; Hoả Gầm "làm núi thức giấc" (`e15_4`) | "Lửa của ta tắt rồi"; có ai bay tới (Rồng) |
| 5 Đất Xanh 41–45 | Dựng làng, giữ 3 đêm, Hoả Gầm Tàn Lửa | Hai câu kết `end_all` / `end_ours`; Hươu Thần |

- Ngã rẽ 1 (`NestScreen`): nhận quái con → mỗi sáng +10 gỗ +10 đá, đêm thêm 15% quái, từ vùng 4 biết canh đêm; đuổi → quái đêm bớt 15%.
- Ngã rẽ 2 (Gùm): giữ → canh đêm, quái +12%; đuổi → quái −10%, dân tị nạn tới canh.
- Kết thật khi nhận cả hai (`tribe.gd:243`).
- 5 hero: mỗi người một câu chào khi được cứu; `heroes` chỉ ghi vũ khí hợp và chỉ số. Róc không tự giới thiệu, không có mong muốn.
- Trưởng làng (`chief`): vừa là người kể, vừa là người dạy chơi. Cự thú: `hello` + 3 `traits`, toàn về chỉ số.
- Tổng 80 câu trong 61 khoá thoại; một phần đáng kể là hướng dẫn chơi (`m2`, `c3`, `c6`, `loi_*`, `tip_*`, `goi_*`).
- Ngày không có câu chuyện nào: vùng 3 chỉ có `d1,d2,d4,d6,d9,d12` (6/12 ngày, một số là hướng dẫn); vùng 4 chỉ `e1,e2,e8,e15` (4/15). **11 ngày vùng 4 trống truyện.**

### 1.2 Hay, giữ
- `c4`: "quái mẹ cõng con nhỏ mà chạy". Câu hay nhất game; cần cho người chơi **thấy** thay vì nghe.
- `win2` "Ta nhớ ra rồi": cự thú hồi ký ức theo Đá Tim. Đây là máy phát bí mật có sẵn.
- Giọng Gùm cụt lủn ("Gùm không xấu"). Mẫu cho việc mỗi người một giọng.
- `end_ours` không phạt người chơi, chỉ để lại nỗi nhớ.
- Hai ngã rẽ có giá thật; trùm đòi lại đá, đòi lại nhà; bản đồ 45 ngày.

### 1.3 Mâu thuẫn, bỏ lửng (nói thẳng)
| # | Vấn đề | Bằng chứng | Cách xử lý rẻ nhất |
|---|---|---|---|
| 1 | Cụ Rùa **ăn** Đá Tim, ngay sau đó cự thú mới đòi đá và có nút "Đưa Đá Tim, dọn làng sang" | `turtle_main.gd:53` `act("eat")`; `beasts.json` mammoth.hello; `chapter_screen.gd:15`; KB §5 | Cụ Rùa **ủ** đá một đêm rồi trao sang. Đổi hoạt ảnh/câu, không đổi luật (S) |
| 2 | Quái chạy trốn tro nhưng vẫn bị giết hàng trăm con; biết sự thật rồi mục tiêu vẫn "Hạ 20 quái" | `c4`, `win3`, mục tiêu ngày | Gỡ tro, mục 2.3 |
| 3 | "Con thú cuối cùng nhớ đường" và bộ lạc hết chỗ, nhưng còn 5 cự thú khổng lồ | KB §2; `beasts.json` | Cụ Rùa là con cuối **còn nhớ**; các con kia còn thức nhưng quên |
| 4 | Rời rùa từ ngày 6 nhưng Cụ Rùa vẫn nói "Ta vẫn đi theo sau"; grep không thấy cảnh rùa đi theo | `c1`, `turtle_world.gd` | Đặt bóng Cụ Rùa ở đường chân trời sau lưng (GIẢ THUYẾT: M, phải đo node) hoặc bỏ câu |
| 5 | Lồng gỗ do ai đóng? Tê giác, bọ chúa đóng lồng nhốt người | `want_rescue` | Lồng là **chuồng của người xưa**, từng nhốt quái; giờ quái nhốt lại người (lớp bí mật) |
| 6 | Hoả Gầm "làm núi thức giấc" không động cơ | `e15_4`, `boss4` | Ông là kẻ giữ núi đi đòi mảnh tim |
| 7 | Kết 1 trong KB: "ngoài kia vẫn cháy", nhưng ngày 45 nào cũng "tàn lửa tắt hẳn" | KB §2A; `win5` | Kết khác nhau ở **đất có mọc lại không** |
| 8 | Nói "dập lửa" là đích, lửa tắt ở ngày 40, còn 5 ngày không câu hỏi | `win4` | Vùng 5 là lúc trả lời câu hỏi lớn |
| 9 | `rescue_*` gọi nhau "cậu", trưởng làng gọi "cháu"; Gầm không có nét gì ngoài khoẻ | `talk` | Bảng giọng, mục 3.1 |
| 10 | `m2` nói "lao lửa", KB nói bom lửa | `m2` | Kiểm lại theo vũ khí thật |

Nhạt: trùm nào cũng một khuôn "X là của ta, cút đi"; `win` chỉ báo có thú đang chờ; câu "Tham thêm chút nữa, hay về?" lặp ở đa số ngày (chuyển thành hình trên HUD, việc của Agent UI).

## 2. Bản sắc thế giới

### 2.1 Một câu
**Đất này biết đi: cự thú thức nhờ hơi ấm của núi, và người đã từng lấy quá tay.**

Sự thật đầy đủ (người viết biết, người chơi ghép dần):
- Đá Tim là mảnh của Tim Núi. Cự thú ủ một mảnh thì thức và đi được. Hết ấm thì nằm ngủ, ngủ lâu **hoá thành đồi**. "Sáu con" là sáu con còn thức; nhiều ngọn đồi ngoài kia là những con đã ngủ.
- **Bộ Lạc Lớn** (tên đã có trong `lo_trinh`) sống trên lưng rất nhiều cự thú. Muốn đi nhanh, chở nhiều, họ đục thêm đá. Núi mất tim thì bốc cháy. Tro phủ lên muông thú làm chúng hoá dữ.
- Hoả Gầm được núi sinh ra để đòi lại các mảnh.
- **Cụ Rùa đã chở người đục viên đầu tiên.** Cụ nhớ đường tới Đất Xanh vì đó là nơi cự thú sinh ra, và cụ từng bỏ một ngôi làng ở lại trên đường rời đi.

Vì sao di cư: núi cháy là hậu quả đời trước; bộ lạc nay đang lặp lại đúng việc cũ (đào đá để đi). Người chơi không bị mắng: họ làm đúng để cứu làng, rồi mới biết cái giá.

### 2.2 Năm lớp
| Vùng | Người chơi tin trước đó | Lộ ra | Nhìn lại chuyện cũ | Thấy bằng gì |
|---|---|---|---|---|
| 1 | — | Đá Tim làm cự thú đi. Trên bia đá có hình thú ôm một viên sáng | — | 1 bia; lời Vua Sừng Đá "Trả!" |
| 2 | Vua Sừng Đá tham | Bọ ấp trứng bằng Đá Tim. Người và thú từng chung lưng | "Trả" là trả cho ổ của nó | Trứng tối đi khi lấy đá; bích hoạ |
| 3 | Núi tự cháy | Sau mỗi viên đá lấy đi, trời đỏ thêm. Gùm mất nhà vì tro | Hai lần thắng trước làm Đồng Tro cháy | Trời, tro dày hơn sau mỗi trùm (chỉ đổi màu) |
| 4 | Hoả Gầm đốt núi | Hắn đang **vá núi**, gom đá trả lại | Mọi đêm trùm là người ta đi đòi đồ | Hốc đá trên miệng núi, đúng 4 lỗ |
| 5 | Đất Xanh là nơi trốn | Đất Xanh là nơi cự thú sinh ra; Cụ Rùa kể mình là con đầu tiên | Cả hành trình là cụ đưa người về chuộc lỗi | Đàn đồi hình thú quanh Đất Xanh |

### 2.3 Đạo lý của việc đánh quái [SLICE]
- Quái hoang bị **tro bám làm cuồng**. Máu là "lớp tro". Hết máu: tro vỡ tung, con vật lắc đầu, chạy khỏi màn hình rồi biến mất; đồ rơi là thứ dính trong tro.
- Trẻ em không phải giết; người lớn thấy lý do. Thằn lằn tro, bọ than vẫn đúng.
- Không đổi số liệu, XP, mục tiêu. Chữ "Hạ" giữ được.
- Chi phí M: một kiểu chết chung (bụi xám + chạy 0,6 giây, không va chạm, có trần số con đang chạy). Rủi ro: đòn kém "đã tay" nếu con quái không văng; phải giữ cú giật/văng rồi mới chạy. Cần thử trên slice, nếu yếu đòn thì chỉ dùng cho quái ban ngày.
- Vì sao chơi vui hơn: chiến đấu có ý nghĩa "cứu", và `c4`, `win3` không còn chửi lại những gì tay đang làm.

### 2.4 Dấu tích và sinh vật mỗi vùng
| Vùng | Biến cố | Sinh vật đáng nhớ (model có sẵn) | Dấu tích |
|---|---|---|---|
| 1 | Đá lở lộ bia cổ | Tê giác giữ lồng | `env_monolith`, `env_gate_keystone` đổ |
| 2 | Pha lê tắt dần | Bọ chúa canh trứng; khỉ đá `pet_stone_monkey` dẫn đường | Bích hoạ trên `env_monolith`, `env_ley_pillar` gãy |
| 3 | Mưa tro, làng cháy | Đầu đàn thằn lằn than giữ tổ | `env_burnt_trunk`, `env_welcome_sign` cháy, `env_bell` không ai kéo |
| 4 | Đất nứt | Bọ bazan khổng lồ, `mount_phoenix` bay ngang xa | Bệ đá rỗng 4 lỗ (`env_brazier`, `env_heart_stone`) |
| 5 | Đồi mở mắt | Một "ngọn đồi" là cự thú ngủ (model `beast_*` phủ màu rêu) | `env_chief_tent` cũ hơn lều mình, cùng kiểu |

Hình ảnh đáng nhớ nhất, rẻ nhất: **ngọn đồi có đầu**. Gieo từ vùng 2 (đi ngang, không ai nói), trả ở vùng 5.

## 3. Nhân vật

### 3.1 Muốn, đau, đổi
| Ai | Muốn | Vết thương | Đổi thành | Giọng |
|---|---|---|---|---|
| Róc | Được coi là người làm được việc lớn | Hôm núi nổ mải nhặt đá đẹp, về trễ, mất nhà | Học đặt một viên đá xuống | Hỏi nhiều, "Sao lại…?" |
| Bụp | Không bao giờ bị nhốt nữa | Sợ lồng, ghét quái | Người đút ăn cho quái con | To tiếng, "Ném cái là xong!" |
| Mèo | Được tin khi nói thú đang nói gì | Bị cười là "đứa nói chuyện với bọ" | Dám cãi trưởng làng | Nhỏ nhẹ, "Nó bảo…" |
| Vèo | Luôn có đủ cho ngày mai | Kho làng cũ cháy, lén giấu đồ | Mở kho giấu ra lúc làng cần | Đếm mọi thứ |
| Gầm | Dựng được cái rào không ai phá | Rào đêm đó của cậu đổ | Tự mở một cánh cổng cho Gùm hoặc quái | Ít chữ, câu 3–4 tiếng |
| Gùm | No, ấm | Mất nhà | Canh cổng hoặc đi xa | Xưng tên |
| Trưởng làng | Làng sống bằng mọi giá | Biết bài hát cũ về đá, giấu | Hát hết bài ở vùng 5 | "Cháu…", hay né |
| Cụ Rùa | Đưa người về tới nơi | Đã chở người đục đá, đã bỏ một làng | Xin lỗi | Chậm, "Ta…" |

Vì hero đi săn đổi được từ `c6`, **câu trên đường săn phải nói được với bất kỳ ai cầm vai**; câu của Róc chỉ phát ở làng.

Mâu thuẫn nhỏ trong làng (thấy bằng chỗ đứng): Bụp và Mèo về quái con (Bụp đứng quay lưng ở chòi); Trưởng làng và Róc về việc kể hay giấu bích hoạ; Vèo và Gầm về việc đốt gỗ dự trữ sưởi Gùm.

### 3.2 Quyết định của người chơi
| # | Lúc | Chọn | Thấy được gì sau đó | Trạng thái |
|---|---|---|---|---|
| Q1 [SLICE] | Vùng 2, ngày 6/7 của slice | Ổ quái con: cho lên lưng / để lại và **che ổ bằng đá** (thay "đuổi đi") | Nhận: con trên lưng, Mèo ngồi cạnh, đêm trùm một con kêu làm mẹ nó đứng chắn một cổng. Để lại: trên đường sau có ổ sáng pha lê, là chỗ hái đồ mới | Sửa từ cái có (M) |
| Q2 [SLICE] | Vùng 2, sau bích hoạ | Róc kể cả làng / Trưởng làng xin giữ kín | Kể: tối đó dân tụ quanh bích hoạ dựng trên lưng, Bụp đổi ý sớm. Giữ: làng ngủ yên, chỉ Mèo đứng một mình ở mép lưng; bích hoạ hiện ở vùng 4 do người khác tìm | Mới (M). Không đổi chỉ số |
| Q3 | Vùng 3 | Gùm ở / đi | Giữ: Gùm ở cổng, có lều rách cạnh bếp. Đi: về sau gặp lại ngoài vùng 4, đang dẫn đàn nhỏ, chỉ cho lối tắt | Có; thêm cảnh gặp lại (M) |
| Q4 | Vùng 4, sau Hoả Gầm | Lòng núi còn một mạch: dẫn sang đá hoang / dẫn qua rừng cũ | Đường đi vùng 5: rừng còn hay đất đen, mỏ đá lộ hay không | Mới (L). Hoãn |
| Q5 | Ngày 45 | **Trả đá về núi** (cự thú nằm xuống nghỉ, thỉnh thoảng thức) / **Giữ một viên cho Cụ Rùa đi tiếp** | Trả: trời trong, Đồng Tro mọc cỏ trong chế độ tự do, đồi quanh làng là cự thú ngủ. Giữ: cụ còn đi, đất xám còn lại, đêm có tàn quân | Mới (L). Không được khoá đổi cự thú |

Không đáp án đúng: mỗi bên mất một thứ nhìn thấy được. Kết "muôn loài" = Q1 và Q3 nhận (giữ luật cũ), Q5 độc lập.

## 4. Cách kể [SLICE]

### 4.1 Ngữ pháp
| Mẫu | Là gì | Dựng bằng | Phí |
|---|---|---|---|
| A. Vật lạ | Một vật đặt trên bản đồ săn, tới gần thì sáng, không mở hộp thoại | `_special` như `nest`, `ruin` | S mỗi cảnh sau khi có dữ liệu hoá (M) |
| B. Bích hoạ | Bia đá, tranh hiện 2 giây khi đứng cạnh, chạm là tắt | `env_monolith` + tranh ChatGPT | M |
| C. Người đổi chỗ | Sáng ra NPC đứng cạnh một thứ (trứng, mép lưng, bếp) | `_place_bup`, `folk` | S |
| D. Đêm khác | Cùng bảng đêm, đổi một điều: một cổng có mẹ quái đứng canh, trứng phát sáng | `nights.json` + 1 cờ | M |
| E. Đất và trời đổi | Pha lê tắt, trời đỏ thêm | `mood`, `theme` cave → cave_deep | S |
| F. Thoại chân dung | Chỉ buổi sáng và trước/sau trùm | `TurtleTalk` sẵn | S |

Luật: (1) thấy trước, nói sau; (2) một ngày tối đa **một** hộp thoại chuyện, 2 câu; hướng dẫn chơi chuyển sang bàn tay và mũi tên như đã chốt; (3) đang đánh không mở hộp thoại (`TurtleTalk` phủ tối màn hình); (4) bí mật bỏ qua vẫn hiểu truyện chính; (5) mỗi vùng tối đa 2 bích hoạ.

Ví dụ: người chơi thấy quả trứng sáng, nhặt Đá Tim cạnh nó, quả trứng tắt. Không câu nào. Sáng hôm sau Mèo đang đắp lá lên trứng.

## 5. Slice: Hang Pha Lê, 7 ngày [SLICE]
Dùng bản đồ `cave.days`: bỏ "Rừng tinh thể" (chỉ số 5), trùm ở ngày 7. **Lưu ý cho Lead:** bản thật vùng 2 dài 8 ngày; rút còn 7 làm xê dịch mọi vùng sau. Nên rút chỉ trong bản slice, hoặc giữ 8 và để ngày đó là ngày tự do. Chiều dài chương do Agent 2 quyết.

**Vì sao vùng 2, không vùng 1:** có sẵn Mèo, ổ quái, `c4`, đêm, hang tối đổi màu được; và đây là lúc câu hỏi lớn bật ra. Điểm yếu: người chơi thử mới cần 2–3 câu tóm vùng 1, và khâu 60 giây đầu (nơi dễ bỏ nhất) không được slice này chứng minh.

| Ngày · nơi | Thấy, làm | Bí mật | Thoại (≤2 câu) | Đêm |
|---|---|---|---|---|
| 1 · Cửa hang | Lên Ma Mút. Hang sáng xanh. Bọ tha mảnh sáng chạy vào sâu | Bọ gom thứ gì đó | Ma Mút: "Trong này ấm. Ta ngủ quên mất." · Róc: "Ông từng tới đây rồi ạ?" | Đêm thường |
| 2 · Hang dơi | Đi ngang một ngọn đồi có hai lỗ như mắt (đá pha lê đặt đối xứng) | Cự thú ngủ, không ai nhắc | Ma Mút dừng chân khi đi ngang: "…Chào ông bạn." | Dơi bay qua rào |
| 3 · Đường hầm | Cưỡi lợn húc. Cuối hầm có hàng lồng gỗ mục, cổ hơn làng mình. Bích hoạ 1: người đứng trên lưng thú, **bọ cũng đứng cùng** | Lồng do người làm | Trưởng làng: "Đá vẽ chơi thôi cháu." (ông nhìn quá lâu) | Đêm thường |
| 4 · Tổ bọ chúa | Phá lồng cứu Mèo. Quanh lồng là trứng, sát một mảnh sáng | Trứng cần hơi ấm | Mèo: "Nó nhốt tớ vì tớ sờ vào trứng. Nó sợ, không phải dữ đâu." · Bụp: "Nó nhốt cậu mà cậu còn bênh!" | Thấy rõ quái mẹ cõng con **chạy qua** làng, không đánh |
| 5 · Hồ pha lê | Bích hoạ 2: người cầm đục, núi có lỗ, lửa trào. Sau đó Q2: kể hay giữ | Người lấy đá làm núi cháy | Róc: "Người trong tranh đeo vòng giống ông." · Trưởng làng: "Ông biết. Đừng kể vội, làng đang sợ." | Theo Q2: dân tụ quanh bia, hoặc Mèo đứng một mình |
| 6 · Khe tối | Pha lê đã tối một nửa. Ổ ba con run vì lạnh. Q1 | Mẹ chúng đang giữ đá cho ổ lớn | Mèo: "Nó bảo mẹ đi giữ lửa cho cả tổ." · Bụp: "Cho lên là chúng nó kéo tới đấy!" | Nhận: ba con trên lưng kêu, đêm đông hơn. Để lại: đêm vắng, xa xa có ánh ổ |
| 7 · Ngai Thạch Vương | Đá Tim nằm giữa ổ trứng lớn. Nhặt lên: **ánh trứng tắt từng hàng**, hang chuyển tối | Mình là kẻ lấy | Mèo: "Trứng lạnh rồi." · Trưởng làng: "Cầm lấy. Làng mình phải đi." | Cao trào |

**Cao trào:** đêm ngày 7, Thạch Vương leo lên, đi thẳng tới viên đá chứ không phải lều. Thoại đầu trận: "Con ta đang lạnh. TRẢ ĐÂY!" Quay chậm lúc hạ (đã chốt). Hết máu: lớp tro và pha lê vỡ, nó nhỏ lại một nấc, ngồi nhìn viên đá rồi bò về hang. (GIẢ THUYẾT: thu nhỏ + hoạt ảnh idle, không cần model mới.)

**Sáng sau:** Ma Mút ủ đá. "Ta nhớ rồi… Lưng ta từng chở cả chúng nó." Nếu Q1 nhận: một con dụi vào viên đá. Trời phía trước đỏ hơn hẳn. Róc: "Sao lấy được đá rồi mà núi lại đỏ thêm?" Hết chương, màn gặp Tê Tê (đúng thứ tự cũ).

**Vì sao giữ chân:** mỗi ngày một vật mới để nhìn; ngày 6 có quyết định; ngày 7 thắng mà thấy day dứt; câu hỏi cuối chỉ vùng 3 trả lời.

### 5.1 Câu thay cho vùng 1 (nếu làm, chỉ sửa `talk`, S)
- `boss`: "Trả đá đây! Bầy ta lạnh!" thay "Cả bầy thú này là của ta!"
- `win`: "Ta mỏi rồi. Ta ủ viên đá đêm nay, mai cháu đưa cho kẻ đang đợi."

## 6. Một dòng mỗi chương còn lại
| Vùng | Một dòng |
|---|---|
| 1 Rừng Sỏi | Cụ Rùa đói; làng học giữ nhà; viên đá đầu tiên và tiếng "Trả!" nghe như lời tham |
| 3 Đồng Tro | Vèo đếm từng khúc gỗ giữa làng cháy; Gùm mất nhà đúng từ khi mình lấy đá, có cho ông ta một chỗ không |
| 4 Tim Núi Lửa | Gầm dựng rào, Hoả Gầm không đốt núi mà đang vá; thắng hắn thì viên cuối cũng vào tay mình |
| 5 Đất Xanh | Những ngọn đồi mở mắt, Cụ Rùa xin lỗi, người chơi quyết định viên đá thuộc về ai |

## 7. Asset, chi phí, thứ nên bỏ

### 7.1 Cần thêm (ƯỚC TÍNH giờ agent)
| Việc | Asset mới | Phí | Slice |
|---|---|---|---|
| Sửa logic đá: ủ/trao, câu `win*` | Không | S | Có |
| Viết lại thoại, bảng giọng, bỏ câu hướng dẫn | Không | M | Có |
| "Vật kể chuyện" khai trong dữ liệu (mẫu A, C, E) | Không | L | Có |
| 2 bích hoạ | **2 tranh ChatGPT** | M | Có |
| Trứng phát sáng, tắt | Dùng `env_quartz` thu nhỏ; nếu trông giống đá thì xin 1 model trứng | S | Có |
| Đồi ngủ (đá pha lê làm mắt) | Không | S | Có |
| Quái gỡ tro rồi chạy | Không (vật liệu mới vào `warm.gd`) | M | Có |
| Q1 sửa, Q2 mới, cờ lưu | Không | M | Có |
| Tranh `meet_*` mới | Không | — | — |
| Q4, Q5, gặp lại Gùm, đồi cự thú thật bằng model `beast_*` | Đo node, hiệu năng trước | L–XL | Không |

Tổng slice: khoảng 12–24 giờ. Chỉ **2 tranh** là art bắt buộc; không model, không âm thanh mới.

Bản lưu: chỉ thêm cờ trong `Tribe.d().flags`, người đã qua vùng 2 không phát lại (GIẢ THUYẾT: không cần tăng `schema_version`; cần test migration). Q1 đổi chữ "Đuổi đi" nhưng giữ giá trị `keep`/`chase`.

### 7.2 Bỏ hoặc hoãn
- **Bỏ:** thoại hướng dẫn chơi trong mạch truyện; trùm doạ chung chung; "Tham thêm chút nữa, hay về?" dạng chữ lặp mỗi ngày.
- **Hoãn:** Q4, Q5; bích hoạ vùng 3–5; cảnh Cụ Rùa đi theo sau.
- **Đừng làm:** đoạn phim, nhật ký/sổ lore nhiều chữ, lồng tiếng, NPC mới có model riêng.

## 8. Xin đổi quyết định
| Cái cũ | Đổi | Lý do |
|---|---|---|
| KB: Hoả Gầm là kẻ đốt núi | Kẻ vá núi, đòi đá | Cho câu hỏi lớn một cú lật; trận đấu giữ nguyên |
| KB ngã rẽ 1 ngày 13, "đuổi đi" | Sớm hơn trùm một ngày; "để lại, che ổ" | Thấy hậu quả trước cao trào; hai lựa chọn đều tử tế |
| KB kết 1/2 khác ở ai dập lửa | Thêm Q5 trả hay giữ đá | Đích "tới Đất Xanh" giữ nguyên, thêm câu trả lời |
| Quái chết | Gỡ tro, chạy đi | Đạo lý; cần thử cảm giác đòn |

## 9. Nguồn
- NGUỒN (chỉ thấy đoạn trích và tóm tắt tìm kiếm): Smith và Worch, GDC 2010 "What Happened Here? Environmental Storytelling", https://www.gdcvault.com/play/1012647 . Ý dùng: người chơi tự suy ra chuyện từ cảnh dàn sẵn thì gắn bó hơn → mục 4 "thấy trước, nói sau".
- NGUỒN (chỉ thấy đoạn trích): H. Jenkins, "Game Design as Narrative Architecture", https://web.mit.edu/~21fms/People/henry3/games&narrative.html . Ý dùng: chuyện nhúng trong không gian và chuyện tự nảy từ lựa chọn → mẫu A–E.

## 10. Chưa chắc
- Trẻ em có hiểu "trứng lạnh" từ hình không, cần thử với người thật.
- Quái chạy đi có làm đòn bớt đã tay, có tốn node khi đông.
- Người chơi bấm bỏ qua thoại nhiều đến mức nào: chưa có số liệu.
- Chưa chạy game, chưa xem ảnh vùng 2 (thư mục ảnh `vung` lúc đọc còn trống); độ rõ của vật kể chuyện ở góc nhìn 59° trong hang tối phải chụp kiểm.
