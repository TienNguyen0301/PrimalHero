# B4X-02 — Chiến dịch 45 ngày (Agent 2, 31/12/2026)

Theo khung 00B: 7 / 8 / 12 / 13 / 5, trùm ngày 7, 15, 27, 40, 45. Mã tính từ `~/lam_viec/ph_b432/goi_sach/game/`. Đề xuất, chưa sửa gì. Nhãn FACT / ƯỚC TÍNH / GIẢ THUYẾT.

## 0. Kết luận
1. 45 ngày chia 13 kiểu việc, không kiểu nào quá 5 ngày, không hai ngày liền cùng kiểu hay cùng khuôn. Không ngày nào lấy "Hạ N / Gom N" làm việc chính.
2. Vùng 3, 4 được lấp bằng chuỗi nhiều ngày ghép từ lồng, dấu chân, ổ, dân đi theo, điểm cần giữ, hiểm hoạ đã có. Không hệ mới, không tiền mới.
3. Chương 1 quay quanh một câu: cái bóng sừng kia là ai, và vì sao nó giữ viên đá.
4. **Rủi ro lớn nhất là mã, không phải nội dung.** Quái đêm vùng 1–2 khoẻ theo `day()` (`tribe.gd` `foe_k`, `nights.json` `hard.from = 5`), và `turtle.days[1..4]` đang làm khuôn cho vùng 2–5 và ngày tự do (`tribe.gd` `_cave`, `_free`). Kéo vùng 1 lên 7 ngày mà không xử lý hai chỗ này là vỡ cân bằng.

## 1. Cách đọc bảng
**Kiểu việc** (một việc chính mỗi ngày): CT chạm trán · LD lần dấu · LT lùa/dụ thú · CL cứu khỏi lồng · TH thoát hiểm · TM thám hiểm không đồng hồ · ĐT lấy Đá Tim (cao trào) · TN tới nơi mới · HT hộ tống · LC lựa chọn · GL giữ lửa (giữ một điểm) · PT phá tổ · ĐS đi săn thường (thở).

**Khuôn** (03): M bãi mở, K vòng khoá, B bậc (tính chung với K), D đầm cầu, R hẻm rượt, T tổ, X xác cự thú, V đảo dung nham. V đang hoãn: chưa có thì dùng R lớp dung nham (đã kiểm: không tạo hai ngày R liền).

**Đêm:** giữ nguyên tổng quái của `nights.json`; ban ngày chỉ đổi **hướng, viện binh, vật trên lưng, một đợt**. Mở khoá tối đa 1 mỗi ngày; "–" là không.

## 2. Bảng 45 ngày

### Vùng 1 — Rừng Sỏi (ngày 1–7)
| # | Chuyện hôm nay (kiểu) | Khuôn | Nhận → trao | Đêm khác đi | Mở | Cảm xúc | Tối đó đang mong |
|---|---|---|---|---|---|---|---|
| 1 | Bụi cỏ rung (CT) | M | Cụ Rùa → Trưởng làng | quái lên từ phía bụi cỏ | thẻ nét | giật mình, hả hê | tiếng rung đất là gì |
| 2 | Vết móng ở mỏ đá (LD) | B | Trưởng làng → Róc | đá mang về thành đống ném cạnh cổng | Bàn + Lao | tò mò | con gì để lại móng to thế |
| 3 | Đàn lợn chắn suối (LT) | D | Róc → Cụ Rùa | lợn đi từ phía suối; cầu đã hạ thì bớt một hướng | Chọn đường | tinh nghịch | tiếng gọi bên kia suối |
| 4 | Cái lồng (CL) | M | Trưởng làng → Bụp | Bụp đứng chòi ném đá | Dân làng làm việc | ấm lòng | Bụp kể con sừng to |
| 5 | Đá lở sau lưng (TH) | R | Bụp → Róc | Máy bắn đá trên lưng rùa | Máy bắn đá | sợ, phấn khích | nó biết mình tới rồi |
| 6 | Đồi có đầu (TM + lựa chọn) | K | Cụ Rùa → Trưởng làng | chim đêm im; không trùm | – | tĩnh, lạ | mai gặp nó, mình đã đủ chưa |
| 7 | Ổ ấm (ĐT) | T | Cụ Rùa → Cụ Rùa | trùm; vật ngày 2, 4, 5, 6 đều vào trận | – | căng rồi day dứt | lũ nhỏ sẽ ra sao |

Mở khoá: Cung, Ống thổi, Nỏ hiện tự trao ngay theo cờ trùm (`weapons.json` `fam_rule.unlock`); giãn sang ngày sau cần trao bằng cảnh (S). Đồ cự thú mở theo cờ hoặc `c2` (mũ sừng, mai khiên) gộp vào tổng kết đêm, không tính là hệ mới.

### Vùng 2 — Hang Pha Lê (ngày 8–15; `cn` = ngày − 7)
| # | Chuyện hôm nay (kiểu) | Khuôn | Nhận → trao | Đêm khác đi | Mở | Cảm xúc | Tối đó đang mong |
|---|---|---|---|---|---|---|---|
| 8 | Lên lưng Ma Mút (TN) | K | Ma Mút → Trưởng làng | đêm thường; Ma Mút lắc một lần | Ma Mút | choáng ngợp | cửa pha lê chưa mở |
| 9 | Khe dơi (TH) | R | Trưởng làng → Róc | dơi vượt rào: cần chòi | Cung | gấp | vũ khí sẽ đổi thành gì |
| 10 | Bọ tha mảnh sáng (LD) | D | Róc → Ma Mút | đuổi kịp bọ thì đêm có đuốc sáng ở một cổng | Tiến hoá | ngờ vực | bọ tha về đâu |
| 11 | Người trong tổ (CL Mèo) | T | Róc → Mèo | Mèo ở làng, chỉ trước hướng quái | Boomerang | vui | Mèo "nghe" được gì |
| 12 | Đưa Mèo tới bích hoạ (HT) | X | Mèo → Trưởng làng | kể: dân tụ quanh bia; giữ kín: Mèo đứng một mình | Đổi người săn | bí mật | ông Trưởng làng giấu gì |
| 13 | Thợ mỏ hay mạch lớn (LC) | M | Trưởng làng → người chọn | cứu: thợ gác một cổng; mạch: rào dày | Lều dân | đắn đo | chỗ bỏ lại giờ ra sao |
| 14 | Đáy hang, ổ run lạnh (TM) | K | Mèo → Mèo | nhận con non: chúng kêu, quái đông hơn; che ổ: đêm vắng | Chuồng thú | thương | mẹ chúng đang ở đâu |
| 15 | Ngai Thạch Vương (ĐT) | M | Cụ Rùa → Cụ Rùa | trùm đi thẳng tới viên đá; con non gọi nó khựng một nhịp | – | căng | vì sao núi lại đỏ thêm |

### Vùng 3 — Đồng Tro (ngày 16–27; `cn` = ngày − 15)
| # | Chuyện hôm nay (kiểu) | Khuôn | Nhận → trao | Đêm khác đi | Mở | Cảm xúc | Tối đó đang mong |
|---|---|---|---|---|---|---|---|
| 16 | Làng cháy không ai (TN) | B | Cụ Rùa → Trưởng làng | tro rơi trên lưng | Tê Tê | buồn | ai đã sống ở đây |
| 17 | Chuông dưới tro (LD) | X | Trưởng làng → Róc | – (nhặt được dây chuông) | Ống thổi | rờn | chuông của ai |
| 18 | Mưa than (TH) | R | Róc → Cụ Rùa | đêm mưa than, đứng dưới mái mai | Bếp lửa | gấp | tiếng đếm trong khói |
| 19 | Đoàn người chạy nạn (HT) | D | Trưởng làng → dân lạ | 2 người cầm sào canh cùng | Đài pha lê | trách nhiệm | ai còn kẹt lại |
| 20 | Treo lại chuông (GL) | K | dân lạ → dân lạ | chuông reo trước mỗi đợt, báo hướng | – | kiên gan | chuông gọi được ai |
| 21 | Vèo đang đếm (CL) | T | chuông → Vèo | Vèo xếp kho, rào tự vá một lần | Vèo | vui, buồn cười | Vèo giấu gì |
| 22 | Đi săn cho bữa đêm (ĐS) | M | Vèo → Vèo | ăn no: hero đầy máu lâu hơn (hoạt cảnh quanh bếp) | Nỏ lưng (đồ cự thú) | yên | kho giấu ở đâu |
| 23 | Đàn thú chạy lửa (LT) | X | Mèo → Mèo | thú đã cứu chạy phụ một đợt | Vòng chân đá (đồ cự thú) | xót | cái gì đuổi chúng |
| 24 | Mở kho giấu hay để dành (LC) | D | Vèo → Vèo | mở: đống đá ném thêm; để: hôm sau có nhiều chỗ mang | – | nể | Vèo nhớ ai |
| 25 | Ổ than (PT) | R | Trưởng làng → Gùm (thoáng thấy) | phá đủ 3 ổ thì bớt một đợt | – | hả dạ, chợt ngờ | tiếng "Gùm đói" |
| 26 | Nhà của Gùm (TM) | B | Róc → Róc | – | Sự kiện (bão tro) | ngượng | hắn là kẻ cướp hay chủ nhà |
| 27 | Đá nóng (ĐT) | T | Cụ Rùa → Cụ Rùa | trùm Gùm; dụ qua đất than nứt giáp | – | dằng co | cho Gùm ở lại không |

### Vùng 4 — Tim Núi Lửa (ngày 28–40; `cn` = ngày − 27)
| # | Chuyện hôm nay (kiểu) | Khuôn | Nhận → trao | Đêm khác đi | Mở | Cảm xúc | Tối đó đang mong |
|---|---|---|---|---|---|---|---|
| 28 | Đất nứt (TN, sau chọn Gùm) | M | Cụ Rùa → Gầm (chỉ nghe) | Gùm hoặc dân tị nạn canh | Ba Sừng | dè chừng | bốn hốc đá trống |
| 29 | Sập đường sau lưng (TH) | V | Trưởng làng → Vèo | rào ngoài ăn lửa | Nỏ | gấp | đường về còn không |
| 30 | Phá tổ bọ lửa dưới cầu (PT) | D | Vèo → Róc | phá xong mở cổng phụ an toàn | Đồng minh canh đêm | chủ động | tiếng đập trên miệng núi |
| 31 | Dấu búa trên đá (LD) | K | Róc → Róc | – | Lò rèn | nghi hoặc | ai đang đập |
| 32 | Giữ lửa cho người kẹt thấy (GL) | R | Mèo → Gầm (đáp tiếng) | đống lửa trên mai: quái kéo về lửa | Lò gạch | chờ | người đó trả lời |
| 33 | Đưa đá ủ về hốc thứ nhất (HT) | T | Cụ Rùa → Cụ Rùa | đêm đó đất không nứt | Vương miện (đồ cự thú) | hy vọng | trả đá thì núi dịu? |
| 34 | Cứu rào hay cứu cầu (LC) | X | Trưởng làng → Trưởng làng | rào: 1 cổng kín; cầu: đường tắt ngày 35 | – | tiếc | bỏ phía kia mất gì |
| 35 | Lồng trên miệng núi (CL Gầm) | V | tiếng búa → Gầm | Gầm dựng rào đá | Tháp đồng | mừng | Gầm đã thấy gì dưới lòng núi |
| 36 | Ngày săn cùng Gầm (ĐS) | M | Gầm → Gầm | rào đá thử lửa | – | vững | đường xuống lòng núi |
| 37 | Dụ đàn trâu lửa lấp khe (LT) | D | Gầm → Gầm | khe lấp: mất một hướng quái bộ | – | khoái | khe dẫn đi đâu |
| 38 | Kẻ vá núi (TM) | K | Mèo → Róc | Hoả Gầm không đánh, chỉ có quái lẻ | – | đảo lộn | đánh hắn có đúng không |
| 39 | Chạy trước dòng lửa (TH) | R | Cụ Rùa → Trưởng làng | cự thú quỳ che một cổng | – | gấp gáp | mai là trận cuối? |
| 40 | Viên cuối (ĐT) | T | Cụ Rùa → Cụ Rùa | trùm Hoả Gầm; mọi người đã cứu đều có mặt | – | lớn lao | ai đang bay tới |

### Vùng 5 — Đất Xanh (ngày 41–45)
| # | Chuyện hôm nay (kiểu) | Khuôn | Nhận → trao | Đêm khác đi | Mở | Cảm xúc | Tối đó đang mong |
|---|---|---|---|---|---|---|---|
| 41 | Cỏ thật (TN) | M | Rồng → cả làng | đêm yên, dựng lều | Rồng | nhẹ nhõm | đồi quanh đây lạ |
| 42 | Dẫn đàn về suối (LT) | D | Mèo → Mèo | đàn về kịp thì có lớp canh ngoài | Tượng Tim | ấm | cái gì đang bám theo |
| 43 | Giữ bếp giữa rừng (GL) | B | Trưởng làng → Gầm | vây đêm 1 | – | quyết tâm | hai đêm nữa |
| 44 | Về bên ngọn đồi mở mắt (TM) | X | Cụ Rùa → Róc | vây đêm 2; đồi thở ra một lần đẩy quái | – | lặng, xúc động | Cụ Rùa sẽ nói gì |
| 45 | Tàn lửa (ĐT) | T | Cụ Rùa → người chơi | vây đêm 3, trùm | Hươu | trọn vẹn | đá trả hay giữ (Q5, hoãn) |

FACT giữ nguyên nhờ đếm theo vùng: Mèo `cn` 4 (ngày 11), Vèo `cn` 6 (ngày 21), Gầm `cn` 8 (ngày 35), vây 3 đêm cuối (`tribe.gd` `SAVED`, `NIGHTS3`).

## 3. Năm vùng
| | 1 Rừng Sỏi | 2 Hang Pha Lê | 3 Đồng Tro | 4 Tim Núi Lửa | 5 Đất Xanh |
|---|---|---|---|---|---|
| Chủ đề | học giữ nhà | chung sống hay sợ nhau | ai cũng chạy nạn | lấy thì phải trả | trả lại hay giữ |
| Mục tiêu phiêu lưu | tìm viên đá cho Cụ Rùa | theo mảnh sáng xuống đáy | theo tiếng chuông, tìm nhà Gùm | xuống lòng núi | đưa làng về tới nơi |
| Biến cố | đá lở | pha lê tối dần | mưa tro | đất nứt, đường sập | đồi mở mắt |
| Đáng nhớ | Vua Sừng Đá, con Tê Giác Con | Mèo, Bọ chúa, ổ con run | Vèo, chuông, Gùm | Gầm, Hoả Gầm vá núi | cự thú ngủ, Cụ Rùa xin lỗi |
| Bí mật | đồi có đầu, bia người ôm viên sáng | 2 bích hoạ, lồng do người làm | kho Vèo, lều Gùm | bốn hốc đá rỗng | làng cũ Cụ Rùa bỏ |
| Gameplay mới | dụ quái húc vào vật | cổng khoá, cầu, quái chắn trước | giữ điểm, hộ tống, phá ổ | đảo có giờ, chọn một mất một | giữ ngoài lưng thú |
| Cao trào trước trùm | đá lở (5), đồi (6) | ổ run (14) | ổ than, nhà Gùm (25–26) | kẻ vá núi (38), dòng lửa (39) | ngọn đồi (44) |
| Thưởng có nghĩa | Ma Mút, Cung, người đầu tiên | Tê Tê, Ống thổi, tiến hoá bậc 3 | Ba Sừng, Nỏ | Rồng, Tượng Tim | Hươu, kết |

Lấp ngày rỗng vùng 3, 4 (FACT 01: 28–32 và 34–39 cũ không có gì mới): mỗi ngày giờ có một việc trong chuỗi mục 4; phần "Mở" rải ra, không dồn ở ngày tới vùng. Hai ngày ĐS (22, 36) cố ý để thở.

## 4. Chuỗi nhiều ngày
| Chuỗi (ngày) | Các bước (một ngón: đi tới, đứng cạnh, hạ, dụ, dẫn) | Thấy trạng thái ở đâu | Khoá `rua.flags` | Trễ / thua / bỏ |
|---|---|---|---|---|
| 1A Cái bóng sừng (2–7) | đứng cạnh vết móng → lần bóng → né đá lở → xem ổ → đánh | mảnh sừng treo cạnh lều; bóng sừng trên dải chương | `q_sung` 0–4 | bước lỡ tự xong sáng sau, bớt một cảnh |
| 1B Tiếng trong lồng (3–4) và Bụp giữ chòi (4–7) | nghe → hạ canh, mở lồng → đặt Bụp → Bụp dựng cọc | lồng trên bản đồ; Bụp ở chòi | `bup` (có), `q_coc` | luật cũ: chưa cứu thì lồng còn đó |
| 2A Đứa nghe được bọ (10–14) | lần bọ → cứu Mèo → dẫn tới bia → ổ con | Mèo đổi chỗ đứng | `meo`, `q_bich` | hộ tống ngã: Mèo đứng dậy tại chỗ |
| 2B Người cầm đục (8–13) | thấy cửa khoá → đập cụm pha lê → bia 1, 2 | hai mảnh bia trên lưng | `q_bia` 0–2 | bia lỡ: lộ ở ngày 14 |
| 2C Hơi ấm trứng (11–15) | thấy trứng → che ổ / đón con → đêm trùm | con non trên lưng hoặc đuốc xa | `nest` (có) | không chọn thì mặc định để lại |
| 3A Tiếng chuông (17–21) | dây chuông → đưa dân → treo, giữ → gọi Vèo | chuông trên lưng thú | `q_chuong` 0–3, `veo` | đổ khi giữ: mai giữ tiếp, tiến độ cộng |
| 3B Gùm đói (22–27) | săn thấy dấu → ổ than → nhà Gùm → trùm | bát của Gùm cạnh bếp | `q_gum`, `gum` | bỏ qua vẫn đánh trùm như cũ |
| 3C Kho của Vèo (21–24) | hỏi → tìm kho → mở/để | thùng trên lưng | `q_kho` | mặc định để dành |
| 4A Tiếng búa (28–35) | nghe → dấu búa → đốt lửa hiệu → mở lồng | lửa hiệu trên mai | `q_bua` 0–3, `gam` | như lồng cũ |
| 4B Bốn hốc đá (31–40) | thấy hốc → đưa đá ủ → Gầm chỉ đường → kẻ vá núi | 4 hốc sáng dần trên bản đồ | `q_hoc` 0–4 | mỗi hốc lỡ thì sáng khi hạ trùm |
| 4C Con đường xuống (34–39) | chọn rào/cầu → lấp khe → chạy lửa | khe đá lấp thấy trên bản đồ | `q_cau` | mất đường tắt, không mất đường chính |
| 5A Dựng nhà (41–45) | dẫn đàn → giữ bếp → đồi → vây | lều, bếp, đàn trên đất xanh | `q_dat` 0–3 | sập lều: luật cũ, làng nguyên |

Chồng nhau: ngày nào cũng có một chuỗi sắp xong và một chuỗi vừa mở (ví dụ ngày 4: 1B xong, 1A mới bước 2; ngày 21: 3A xong, 3C mở; ngày 35: 4A xong, 4B giữa đường).

**Luật không kẹt** (một luật cho mọi chuỗi): khoá thiếu = bước 0; mỗi sáng nếu bước đang dở đã quá hạn ngày của nó thì đánh dấu xong và phát đúng một cảnh ngắn; không bước nào là điều kiện để tới trùm, qua vùng hay mở vũ khí. Chỉ thêm khoá trong `rua.flags`, giữ `schema_version` 3.

## 5. Ba tầng mục tiêu
| Tầng | Muốn gì | Thấy ở đâu | Trả bằng |
|---|---|---|---|
| Phiên (2 ngày, 5–10 phút, ƯỚC TÍNH) | xong chuyện hôm nay, xem nó đổi đêm | cột "Đêm khác đi" | vật mới trên lưng, một đòn mới |
| Chương | xong 2–3 chuỗi, hạ trùm, cứu người | dải chấm chương (06 §4.7), mặt trùm ở đầu | cự thú, vũ khí, người |
| Hành trình | biết viên đá là của ai, tới Đất Xanh | bản đồ 45 bước, 4 viên đá, trời đổi màu | kết |

Móc câu chương 1, hiện ở sáng hôm sau (chỗ đã lưu, nghỉ không mất gì):
| Sau đêm | Thấy | Kiểu |
|---|---|---|
| 1 | đất rung, đá lăn từ sườn đồi phía trước | hỏi |
| 2 | vết móng to bằng cái lều | thấy |
| 3 | bóng sừng đứng trên gờ đá; tiếng đập lồng | thấy + hỏi |
| 4 | Bụp: nó to lắm; khung Máy bắn đá chờ lắp | hứa |
| 5 | đồi phía xa hình như có mắt | hỏi |
| 6 | ánh đỏ ấm sau cửa đá, ba tiếng kêu nhỏ | gần xong |
| 7 | Cụ Rùa ủ đá; bóng Ma Mút bước tới | hứa |
| 8 | cửa pha lê đóng, bên trong có ánh | thấy (mở chương 2) |

## 6. Kiểm "farm trá hình"
| Kiểu | Số ngày | Vì sao không phải farm | Biến tấu |
|---|---|---|---|
| CT | 1 | là bài học | chỉ một lần |
| LD | 4 (2, 10, 17, 31) | đích là một phát hiện, không phải số | vết móng đứng yên; bọ chạy; chuông nghe tiếng; dấu búa |
| LT | 4 (3, 23, 37, 42) | thắng nhờ chỗ đứng | húc đổ gỗ; tránh đường cho đàn; lấp khe; dẫn về suối |
| CL | 4 (4, 11, 21, 35) | trả một người | canh to; tổ gọi con; tìm theo tiếng; lồng trên đảo |
| TH | 5 (5, 9, 18, 29, 39) | không đứng gom được | đá; dơi; than rơi; đường sập; dòng lửa |
| TM | 5 (6, 14, 26, 38, 44) | số mỏ, quái bằng ngày thường, không sinh tốp `_packs` | mỗi lần đổi nghĩa một nơi |
| ĐT | 5 | cao trào | mỗi trùm một cách lợi địa hình (04 §5) |
| TN | 4 | xem nơi mới | đỉnh thấp, ít quái |
| HT | 3 (12, 19, 33) | giữ người/vật | một người; đoàn người; viên đá (đặt xuống để đánh) |
| LC | 3 (13, 24, 34) | mất một thứ thấy được | người/mạch; mở/dành; rào/cầu |
| GL | 3 (20, 32, 43) | chọn chỗ đứng quanh điểm | chuông; lửa hiệu; bếp. Trần 60 giây |
| PT | 2 (25, 30) | tự chọn lúc đánh thức đợt | ổ than; ổ dưới cầu |
| ĐS | 2 (22, 36) | ngày thở có chủ đích | có người đi cùng nói một câu |

Luật: gỗ đá, XP là phụ phẩm trên đường làm việc; việc chính xong là đủ thưởng ngày; không ngày nào bắt ở lại gom đủ số mới sang ngày.

## 7. Chương 1 chi tiết (Vertical Slice)
Mỗi ngày: sáng trên lưng khoảng 30 giây, xuống đất 90–125 giây, hoàng hôn, đêm. Cả chương ƯỚC TÍNH 22–30 phút. Đang đánh không mở thoại. Không dòng chữ hướng dẫn. Chuông vẫn như cũ (trễ mất 30%, không kẹt).

### Ngày 1 — Bụi cỏ rung (CT, M, ~3 phút; đồng hồ 60 → 90 giây)
Mục tiêu trên HUD: icon con lợn đâm đá.

| Lúc | Diễn biến |
|---|---|
| 0:00 | Cụ Rùa: "Ta đói quá, Róc à. Đá Tim… ta còn ngửi thấy." Trưởng làng: "Xuống đất đi cháu. Nghe chuông thì chạy về đuôi rùa." |
| 0:20 | Một con thằn lằn chui ra, ngẩng kêu; hero tự bắn, nó giật lùi từng viên (04 §4.2) |
| 0:30 | Hai con hai phía, quạt đỏ, bàn tay kéo sang bên |
| 0:40 | Ba con tụm lại, nhìn rõ rồi "Sỏi khổng lồ" mới tung |
| 0:50 | Lên cấp: 3 thẻ nét |
| 1:05 | Lợn rừng cạnh tảng đá: né, nó đâm đá, choáng |
| 1:20 | Chặt cây gom đủ 10 gỗ; đất rung, chim bay, đá lăn từ sườn xa (chưa thấy gì) |

Học: né, chiêu, địa hình là vũ khí. Quyết định: thẻ. Bất ngờ: đất rung. Đêm: hai đợt từ phía bụi cỏ, không trùm. Sau đêm, Trưởng làng: "Đất rung thế không phải lở núi đâu." Mở: thẻ nét.

### Ngày 2 — Vết móng ở mỏ đá (LD, B, ~3,5 phút)
- Sáng: đặt Bàn (10 gỗ), nhận Lao. Trưởng làng: "Đứng vào ô đất, gỗ tự bay vào. Có bàn là có lao."
- 0:00 ba bậc đá; vết móng đầu tiên sáng. 0:30 Lao phá tường đá nứt giữa bậc 1 và 2. 1:00 vết thứ hai to gấp đôi, lợn đầu đàn giữ lối. 1:40 bậc trên cùng: vết móng to bằng lều, **một mảnh sừng mẻ**; đứng cạnh thì nhặt.
- Róc: "Sừng này… to hơn cả đầu cháu. Sao nó mẻ được nhỉ?"
- Học: Lao dọn cụm, đá thành tường phá được. Quyết định: Lao hay Ná làm chính. Bất ngờ: cỡ vết móng.
- Đêm: đá mang về thành đống cạnh cổng phía đông, quái đi qua bị chậm. Mở: Bàn + Lao.

### Ngày 3 — Đàn lợn chắn suối (LT, D, ~3,5 phút)
- Sáng: hai lối (chọn đường). Cụ Rùa: "Hai lối đều tới suối. Một lối yên, một lối có rương."
- 0:00 suối sâu, cầu gãy, thân gỗ dựng đứng, ba lợn rừng trên bờ. 0:30 đứng trước gỗ, chờ vệt đỏ, né: lợn húc đổ gỗ thành cầu (bài hôm qua dùng lại). 1:10 qua cầu, khỉ ném từ đảo. 1:40 **bóng sừng khổng lồ trên gờ đá bên kia**, máy quay lướt 1,5 giây, rống một tiếng rồi quay đi. 1:55 từ phía đông: tiếng đập gỗ, "Cứu!".
- Róc: "Nó nhìn mình. Sao nó không xuống?"
- Học: dụ quái làm việc hộ mình. Quyết định: lối an toàn hay rương. Bất ngờ: trùm hiện.
- Đêm: thêm một đợt khỉ từ phía suối; đã mở cầu thì không có đợt lợn phía tây. Mở: Chọn đường.

### Ngày 4 — Cái lồng (CL, M Trảng Tê Giác có sẵn, ~3,5 phút)
- Sáng: Trưởng làng: "Có tiếng kêu dưới trảng cháu ạ. Cái gì đóng lồng thì nó còn canh đấy."
- 0:00 lần theo tiếng. 0:40 Tê Giác giáp đá canh lồng. 1:00 dụ nó húc vào đá hai lần, giáp nứt. 1:30 mở lồng. 1:45 Bụp đi theo, tự ném đá khi có quái. 2:00 trên lồng có hoa văn người, không ai nói gì.
- Bụp: "Tớ là Bụp! Con sừng to đóng cái gì cũng được, ném là xong!" / Róc: "Lồng này do người làm mà?"
- Học: người cứu thành người giúp. Quyết định: đặt Bụp ở chòi hay bàn. Bất ngờ: lồng cổ hơn làng.
- Đêm: Bụp đứng chòi, ném trúng nhìn thấy được. Bụp: "Để tớ! Đứa nào leo tớ ném đứa đó!" Mở: dân làng làm việc.

### Ngày 5 — Đá lở sau lưng (TH, R, ~3 phút)
- Sáng: Bụp: "Nó húc vỡ núi đấy! Muốn đánh nó phải có cái ném to hơn tớ." Khung Máy bắn đá hiện trên mai, thiếu đá tảng.
- 0:00 hẻm dốc lên, sáng ở miệng. 0:20 đất rung, Vua Sừng Đá húc vách phía sau, đá đổ lan dần lên. 0:40 hốc trái có đá tảng: dừng 3 giây lấy hay chạy (hai hốc, cần một). 1:20 nó thò đầu qua khe, sừng mẻ đúng chỗ mảnh đã nhặt. 1:40 ra khỏi hẻm, đá bít đường.
- Bụp: "Cái sừng mẻ kìa! Húc đá là nó đau!"
- Học: báo đòn lớn, biết chỗ yếu. Quyết định: tham hốc thứ hai. Bất ngờ: bị đuổi.
- Đêm: Máy bắn đá bắn lần đầu (trao không tốn Vỏ Sò trong chương). Thua đêm thì theo luật cũ. Mở: Máy bắn đá. Không kịp lấy đá tảng: máy vẫn lắp, sáng sau có đủ.

### Ngày 6 — Đồi có đầu (TM không đồng hồ, K, ~5 phút)
Rùa đỗ lại, trời sớm, không chuông, không tốp mới; số mỏ, quái bằng một ngày thường. Kết thúc khi về đuôi rùa.
- Sáng: Cụ Rùa: "Hôm nay ta nằm nghỉ. Cháu cứ đi, nhìn cho kỹ."
- Cửa đá khoá, ba cụm đá sáng cần đập (thứ tự tự chọn). Đường vòng đi ngang một ngọn đồi phủ rêu; lại gần thì một "hang" khép lại như mí mắt. Không thoại, Cụ Rùa chỉ dừng nhai.
- Sau cửa: bia đá hình thú ôm một viên sáng, người đứng dưới.
- Cuối: một con Tê Giác Con run cạnh **trụ đá nứt**, bên kia gờ thấy ánh ấm của ổ. **Lựa chọn** (hai icon, đi tới icon nào là chọn):
  - **Đón con non về:** nó nằm cạnh lều. Đêm trùm, nó kêu, Vua Sừng Đá khựng 3 giây (một lần).
  - **Lấy trụ đá làm cọc:** con non chạy về ổ. Trên mai có thêm cọc thứ hai cho trùm húc.
  - Hai đường đều cho đúng một nhịp sơ hở, không đường nào mạnh hơn.
- Bụp: "Mang nó về là mẹ nó tới đấy!" / Trưởng làng: "Nó đang lạnh cháu ạ. Cháu quyết đi."
- Bụp tự dựng cọc thứ nhất từ đá ngày 5. Lưu `q_coc` = `con` | `tru`; không chọn mà về thì mặc định `tru`.
- Đêm: không đợt từ phía đồi; con non (nếu đón) thỉnh thoảng kêu, xa có tiếng đáp. Mở: –.

### Ngày 7 — Ổ ấm (ĐT, T, ~3 phút + trận trùm ~2 phút)
- Sáng: Cụ Rùa: "Viên đá ở đó. Ta thấy nó… ấm lắm." Trưởng làng: "Lấy được thì làng sống. Đi đi cháu."
- 0:00 ba vòng đá quanh ổ, quái giữ từng vòng. 1:00 giữa ổ: Đá Tim, ba Tê Giác Con nằm áp vào (hai nếu đã đón một). 1:30 nhặt đá: **ánh trên lưng lũ nhỏ tắt từng con**, trời tối đi một nấc, chúng rúc vào nhau. Không thoại. 1:40 tiếng rống ở xa. Mang về đuôi.
- Róc, khi lên tới lưng: "Chúng nó… lạnh rồi."
- Đêm trùm: Vua Sừng Đá: "TRẢ ĐÂY! Con ta đang lạnh!" Cọc (dụ húc, mẻ sừng, choáng 3 giây), Bụp ở chòi, Máy bắn đá, rồi nhịp của con non hoặc cọc thứ hai. Đá mang từ ngày 2 còn làm chậm cổng đông. Hạ thì quay chậm; nó không chết, gỡ giáp đá, nhìn viên đá lâu rồi lùi đi (GIẢ THUYẾT: hoạt ảnh sẵn đủ dùng).
- Thua: luật chuẩn bị trùm hiện có; cọc dựng lại, lựa chọn giữ nguyên.

### Sáng ngày 8 — Trao đá
1. Cụ Rùa nằm ủ viên đá qua đêm, sáng đẩy nó ra: "Ta không ăn nó. Ta ủ cho ấm, để người khoẻ hơn chở đi."
2. Ma Mút cúi nhận: "Ấm quá. Ta ngủ quên lâu rồi." Cả làng dọn sang; con non (nếu có) theo lên.
3. Ngoái lại: ổ tối, một bóng sừng nằm ôm lấy. Róc: "Viên đá đó… vốn là của ai hả Cụ?" Cụ Rùa không trả lời.
4. Cửa Hang Pha Lê hiện, bên trong có ánh. Hết slice. Cung trao ở sáng ngày 9, là móc đầu của chương 2.

## 8. Ảnh hưởng

### 8.1 Mã và dữ liệu phải đổi
| Chỗ | Hiện (FACT) | Đổi |
|---|---|---|
| `tribe.gd` `LAST`, `LENS` | 5; [5,8,12,15,5] | 7; [7,8,12,13,5] |
| `turtle.json` `days` | 5 mục; chỉ số 1–4 là khuôn cho vùng 2–5 (`_cave`, `_free`, `_first`, `_route_def`) | **không chèn giữa**: thêm danh sách ngày chương 1 riêng, giữ 5 mục cũ làm khuôn |
| `nights.json` `nights` | 5 đêm, trùm là mục `LAST-1` | 7 đêm; tổng quái ngày 1–7 chia lại |
| `hard.from`, `hard.cap` | 5, 13 | 7, 15: giữ đúng số của vùng 2–5 cho lượt mới |
| `stages` `from/to/mid` | 1–5…41–45 | 1–7, 8–15, 16–27, 28–40, 41–45; mid 4, 11, 21, 35 |
| `unlocks.json` | evolve 6, swap 11, event 18, ally 26 | 10, 12, 26, 30. `on()` so với `LAST`: để 6 thì tiến hoá mở ngay trong vùng 1 |
| `tgear.json` `day` | 3, 4, 5, 14, 20, 26 | máy bắn đá 5; hai món kia sau ngày 7; 23, 22, 33 |
| `layouts.json`, `poi.json` `days` | khoá theo `script_day` | dời +2 cho ngày 6–25; vùng 4 viết lại 28–40 |
| `want_nest` | `c2 >= LAST2` | `LAST2 - 1` |
| `turtle.alpha` (Lợn đầu đàn từ ngày 2, giữa ngày) | tự chen vào mọi ngày | tắt ở ngày có việc riêng, không thì phá nhịp "một chuyện một ngày" |

### 8.2 Kinh tế và cấp
- FACT (cộng `nodes` × `mult`): 5 ngày cũ mọc tối đa 266 gỗ, 125 đá. Nâng Bàn, Kho, Chòi, Rào lên trần 3 của vùng 1 cần 350 gỗ, 175 đá.
- ĐỀ XUẤT: 7 ngày mọc khoảng 310 gỗ, 160 đá (mỗi ngày ít mỏ hơn, dồn theo phòng). Đêm trùm người chơi còn thiếu một, hai bậc: còn việc để làm, nhưng không yếu hơn hiện tại. Giá công trình **giữ nguyên**. Quà vào hang (75/60) giữ nguyên; Lều dân, Chuồng vẫn mở sau trùm.
- ƯỚC TÍNH thêm 2 ngày quái cho hero thêm 1–2 cấp và vài món đồ trước trùm 1. Không chỉnh XP trước khi đo.
- Ngày thám hiểm: tổng mỏ, quái bằng ngày thường.

### 8.3 Bản lưu cũ
| Đang ở | Chuyện gì xảy ra | Cần làm |
|---|---|---|
| Vùng 1, ngày ≤4 | đi tiếp kịch bản mới | không |
| Vùng 1, ngày 5 **đã mang Đá Tim**, chờ trùm | `at_end()` = `c() >= 7` sai, trùm biến mất | `at_end` đúng thêm khi đã có cờ `heart` của vùng và chưa thắng; test migration |
| Vùng 1, kẹt ngày ≥6 | `noheart` như cũ; từ ngày 7 gặp bản đồ trùm | không kẹt |
| Vùng 2 | `day()` cũ nhỏ hơn 2 so với lịch mới nên `from = 7` làm đêm nhẹ đi (bớt khoảng 0,56 lần hệ số máu) | gắn `flags.len5` cho bản đã có `ch2`, giữ `from = 5` cho chúng |
| Vùng 4, `cn` ≤12 | đi tiếp, chỉ dải ngày ngắn hơn | công thức `foe_k` vùng 3–5 ra đúng số cũ (13−5 = 15−7; `script_day`−cap không đổi) |
| Vùng 4, `cn` 13–15 | `at_end` đúng ngay, hôm đó là ngày trùm; chỉ số ngày nội dung bị kẹp nên không lỗi | test `prep` đang dở |
| Mọi vùng | bước chuỗi thiếu khoá = đã qua các ngày trước, không phát lại | mặc định theo `cn` |

### 8.4 Đo lại bằng bot
Đêm trùm 1 (ngày 7, có và không cọc); đêm 6–7; thu hoạch 7 ngày so trần công trình; cấp và lực lúc tới trùm 1; đêm 8–15 sau khi đổi `from`; đêm trùm 40 khi bớt 2 ngày tích đồ. Cổng bot 12/12 đang chưa đạt (B45), bớt 2 ngày ở vùng 4 có thể làm xấu thêm: đo trước khi chốt.

### 8.5 Chi phí theo chương (giờ agent, chưa gồm vẽ)
| Chương | Cỡ | Dựng mới | Dùng lại được cho chương sau |
|---|---|---|---|
| 1 | **XL** | khung chuỗi + luật không kẹt; khuôn B/K, D, R, T; việc LD, LT, TH; ngày không đồng hồ; đêm đọc cờ; sửa 8.1 | gần như tất cả |
| 2 | L | khuôn X; việc HT, LC; bích hoạ | khuôn K, R, D, T |
| 3 | L | việc GL, PT | mọi khuôn |
| 4 | L (XL nếu làm V) | khuôn V | mọi kiểu việc |
| 5 | M | cảnh đồi, kết | tất cả |

Kiểu việc mới theo cỡ: HT, LD, CL gần sẵn (S–M, `_bup_follow`, `hunt_poi`); LT, TH, GL, PT, LC mỗi cái M; đêm đọc cờ M.

### 8.6 Bỏ hoặc hoãn
- Bỏ mục tiêu "Hạ N / Gom N" khỏi dòng việc chính; bỏ câu "Tham thêm chút nữa, hay về?" lặp mỗi ngày.
- Bỏ lợn đầu đàn tự chen giữa ngày chuyện.
- Hoãn: khuôn V, Q5, mở đường tắt từ nơi cũ ngoài một chỗ, mọi chuỗi vùng 2–5 cho tới khi chương 1 được người thật chơi và duyệt.
- Cắt trước nếu quá ngân sách slice: khuôn K ngày 6 (dùng B), lựa chọn giữ lại.

## 9. Lệch với tài liệu khác và điều chưa chắc
| Lệch | Xử lý đề xuất |
|---|---|
| 04 §6 có Cung, bọ pha lê, mốc bậc 2 trong slice ngày 1–7 | Với trùm ngày 7: Cung trao sáng 9, bậc 2 cần cờ `won` nên chương 1 chỉ có Ná, Lao bậc 1. Mốc bậc 2 chuyển chương 2, hoặc Lead duyệt cho mở mốc ở cấp 5 |
| 06 §4.2 xếp mở khoá theo chương 5 ngày | Dùng cột "Mở" mục 2 |
| 07 chọn slice ở hang | Theo 00B; khoảnh khắc trứng tối được đưa về ngày 7 bằng Tê Giác Con |
| 00B nói bản lưu đã qua vùng 1 không lệch | Đúng với ngày trong vùng, **sai với độ khó vùng 2** (mục 8.3) |

**Xin đổi quyết định:** ngày thám hiểm không đồng hồ mỗi chương (00B đã nêu); Máy bắn đá trong chương 1 trao bằng truyện, không bán bằng Vỏ Sò.

**Chưa chắc:** trẻ em có hiểu lũ nhỏ "lạnh" chỉ bằng ánh tắt; người chơi một ngón có chủ động dụ húc; 13 kiểu việc có đủ khác nhau khi vẫn cùng một cách điều khiển; chưa chạy game, số node của khuôn mới chưa đo; lịch vùng 2–5 là khung, chưa viết chi tiết.
