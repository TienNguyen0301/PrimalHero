# A. Nghiên cứu tiến trình và kiến trúc progression (Agent A, 02/01/2027)

Chỉ nghiên cứu và đề xuất. Không sửa mã. Không làm lại phần đã có ở `../01_NGHIEN_CUU_GIU_CHAN.md` và `../nghien_cuu/` (giữ chân, ngày 1).

**Nhãn:** FACT = có nguồn (đoạn trích = chỉ thấy kết quả tìm kiếm; đọc = đã đọc trang) · SUY = suy luận của tôi, gồm cả hiểu biết chung về game chưa kiểm được bằng nguồn trong đợt này. Không chơi trực tiếp game nào.

## 0. Kết luận
1. Vấn đề không phải thiếu hệ thống mà là **thiếu "nơi để đem sức mạnh đi dùng"** ngoài chuyện chính. Nên thêm ít loại việc phụ, dùng lại hệ đã có.
2. Mốc mở việc phụ đầu tiên: **sáng ngày 8** (sau trùm 1, khoảng phút 25–35, SUY từ 3–5 phút/ngày). Không chạm ngày 1–7.
3. Việc phụ là **một chuyến tuỳ chọn mỗi sáng**, không tính ngày, không kéo theo đêm, không hết hạn, không trừ gì khi thua.
4. Thưởng việc phụ chủ yếu là **cách chơi mới** (thẻ nét, biến thể, người, thú), không phải số.
5. Toàn bộ 45 ngày khoảng 135–225 phút (SUY): mỗi phiên phải tự trọn, không trông vào "cuối game mới hay".

## 1. Các game tham khảo
| Game | Mở gì, lúc nào | Dạy bằng chơi | Việc phụ nối vòng chính | Lý do quay lại | KHÔNG nên học |
|---|---|---|---|---|---|
| **Cult of the Lamb** | FACT: 4 vùng, mỗi vùng 4 lượt; vào vùng cần đủ số tín đồ (1 / 7 / 9). Xúc xắc, câu cá mở khi gặp người lạ trong chuyến đi ([trích](https://gamerjournalist.com/how-to-unlock-all-map-locations-in-cult-of-the-lamb/), [trích](https://techraptor.net/gaming/guides/cult-of-lamb-map-and-locations-guide)) | SUY: gặp người → có ngay một lượt chơi thử | FACT: giữ hai nửa đơn giản, đứng được riêng ([đọc, 01 B13](https://gamedeveloper.com/design/interview-corralling-the-inherent-cuteness-of-cult-of-the-lamb)) | SUY: điểm mới trên bản đồ, làng lớn lên | Việc chăm sóc có đồng hồ (đói, bẩn) thành việc vặt |
| **Dave the Diver** | FACT: trại cá chương 2, trại lúa chương 3, đua cá ngựa quanh chương 3 ([trích](https://primagames.com/gaming/best-ways-to-use-the-fish-farm-in-dave-the-diver), [trích](https://gamertweak.com/get-fish-farm-dave-the-diver), [trích](https://primagames.com/gaming/dave-the-diver-seahorse-racing-guide); nguồn lệch nhau về chi tiết) | FACT: làm xong nhiệm vụ phụ thì được thao tác mới trên vòng cũ, vd rót bia ([đọc](https://gamedeveloper.com/design/dave-the-diver)) | FACT: việc phụ không cắt nhịp ngày, chủ yếu khiến đi tìm nguyên liệu khác; khách VIP là mục tiêu ngắn (cùng nguồn) | SUY: 25 giờ vẫn còn thứ mới | Mỗi việc phụ một bộ điều khiển riêng; nhiều màn quản lý |
| **Hades** | FACT: Pact of Punishment (tự chọn độ khó) mở sau khi hạ trùm cuối lần đầu; mỗi vũ khí có 4 dạng, mở bằng Titan Blood; vũ khí mở bằng chìa ([trích](https://www.powerpyx.com/hades-trophy-guide-roadmap), [trích](https://www.trueachievements.com/game/Hades/walkthrough/4)). FACT: tặng quà nhân vật được bùa mang theo | SUY: mỗi thứ mở ở nhà, thử ngay ở lượt sau | SUY: danh sách lời tiên tri (mua ở thợ nhà) gợi thử vũ khí, ân huệ chưa dùng | FACT: chuyện nhớ việc người chơi đã làm (01 B17) | 55 mục tiêu một lúc; nhiều loại tiền; độ khó cộng máu quái |
| **The Wandering Village** | FACT: công nghệ mở theo cây nghiên cứu; đội đi tìm đồ mở bằng một nhà riêng; tri thức lấy từ phế tích; tin cậy của thú xây dần ([trích](https://www.thegamer.com/wandering-village-beginners-tips-guide/), [trích](https://techraptor.net/gaming/guides/wandering-village-onbu-guide)) | SUY: gặp vùng độc thì mới thấy cần nghiên cứu | Đội đi xa chạy song song khi làng vẫn sống | SUY: cự thú đi tới đâu, cảnh đổi tới đó | FACT: bị chê cây nghiên cứu thẳng, UI mờ; tin cậy khó hiểu (cùng hai nguồn) |
| **Kingdom Two Crowns** | FACT: 5 đảo, đảo sau khó hơn; tiền quý từ đảo 2; thú cưỡi, ẩn sĩ nằm ở đảo riêng và **giữ qua lượt** ([trích](https://kingdomthegame.fandom.com/wiki/Islands_in_Two_Crowns), [trích](https://progameguides.com/kingdom-two-crowns/how-to-get-and-use-hermits-in-kingdom-two-crowns/)) | SUY: thấy tượng, ném xu, thấy kết quả; không chữ | Quay lại đảo cũ bằng thú mới để lấy thứ còn sót | SUY: bí mật tự tìm; đảo thử thách tách riêng | Quá mù mờ, mất nhiều tiến độ khi thua |
| **Valheim** | FACT: nhặt vật liệu mới lần đầu thì học công thức; trùm mở vùng và bậc kế; bàn thợ, lò rèn nâng riêng ([trích](https://game8.co/games/Valheim/archives/321762), [trích](https://allthings.how/valheim-progression-guide-every-biome-boss-and-key-drop/)) | Thấy đồ → biết mình làm được gì | SUY: hầm ngục, xây nhà tự chọn, phục vụ trùm kế | SUY: chân trời còn vùng chưa tới | Gom lặp, đi lại xa, sửa đồ |
| **Archero 2** | FACT: qua ải 1 mở thẻ thiên phú, qua vài ải mở thêm nhân vật; Seal Battle 2 lượt/ngày; Gold Cave 1 vé/ngày; tiến ải còn bị chặn bởi tầng tháp ([trích](https://progameguides.com/archero-2/archero-2-beginners-guide/), [trích](https://theriagames.com/archero-2/guides/gold-cave), [trích](https://apps.apple.com/ca/app/archero-2/id6502820653)) | Mỗi mode vẫn là cùng cách đánh, đổi luật thắng | Mode phụ đổi ra tiền cho ải chính | Vé ngày, mùa 28 ngày | Vé, đồng hồ thật, tường sức mạnh bắt cày mode phụ |
| **Survivor.io** | FACT: xong chương 1 mở chương 2 và nhận thưởng treo máy; mỗi chương kèm thử thách (Trials); thú khoảng ải 9 (nguồn người chơi, chưa chắc) ([trích](https://www.appgamer.com/survivorio/how-to-unlock-chapter-2), [trích](https://www.appgamer.com/survivorio/answers/74007-how-do-we-unlock-pets-system)) | Thử thách = bản đồ đã biết thêm một luật | Thử thách bám theo chương đã qua | Phần thưởng lần đầu | Thưởng treo máy, chồng lớp chỉ số (01 B16) |
| **Capybara Go** | FACT: xong chương 1 mở mục trang bị; thú, sưu tập, thú cưỡi mở dần theo chương; đa số sự kiện sau tháp 15 ([đọc](https://theriagames.com/capybara-go/guides/beginners)) | Mỗi lần mở là thêm một ô ở màn cũ | Hầm, tháp, đấu trường | Danh sách 14 việc hằng ngày (cùng nguồn) | **Chính danh sách 14 việc đó** |

Điểm chung (SUY): (1) trùm đầu là cổng mở việc phụ; (2) thứ mở ra do **tìm thấy hoặc gặp ai** nhớ lâu hơn mở theo cấp; (3) game mobile hay biến việc phụ thành lịch điểm danh, ta không dùng.

## 2. Nguyên lý và cách áp vào vòng ngày/đêm
| # | Nguyên lý | Áp dụng cụ thể |
|---|---|---|
| N1 | Mở bằng việc xảy ra, không bằng bảng thông báo | Hạ trùm, cứu người, nhặt mảnh lần đầu → vật/người xuất hiện **trên lưng thú**; đứng cạnh là dùng |
| N2 | Thử ngay trong một phút sau khi mở | Không mở thứ phải chờ đủ nguyên liệu mới thử; lượt đầu miễn phí |
| N3 | Việc phụ dùng cùng ngón tay, đổi **luật thắng** | Giữ vòng sáng, né toàn bộ, hạ trước khi chạy thoát, chỉ dùng một vũ khí. Không minigame |
| N4 | Hai nửa nuôi nhau | Chuyến phụ mang về một vật đổi trận đêm (bẫy, viện binh, mồi); xây công trình mở loại chuyến mới |
| N5 | Thưởng là lựa chọn, không chỉ số | Thẻ nét thêm, biến thể đòn, thú, người. Chuyến chính vẫn qua được nếu bỏ hết việc phụ |
| N6 | Quay lại nơi cũ bằng năng lực mới | Dùng lại bản đồ đã qua + tư chất thú Húc/Nhảy/Lội/Lửa (Master Design mục 9); nơi cũ, mục đích mới |
| N7 | Khó hơn bằng luật, không bằng máu | Thử thách chơi lại = bản đồ, trùm đã biết + một điều kiện tự chọn; thưởng lần đầu mỗi điều kiện |
| N8 | Thấy được mình còn thiếu gì | Một chỗ trưng bày trên lưng (sọ thú, di vật, thú trong chuồng) với ô trống hình bóng; không thêm danh sách chữ |
| N9 | Không phạt người bỏ qua | Không hết hạn, không vé, không chuỗi ngày; thua chuyến phụ không hỏng nhà, không mất đồ |
| N10 | Dùng lại trước khi xây mới | `hunt_poi`, sự kiện ngẫu nhiên, thuần thú, trùm, địa hình, Nhiệm vụ đã có; ghép, không dựng hệ song song |

## 3. Nhịp đề xuất (SUY, cần thử người thật; phút tính theo 3–5 phút/ngày)
| Loại | Nhịp | Ví dụ |
|---|---|---|
| Mở **lớn** (loại việc hoặc trục phát triển mới) | cách nhau 20–30 phút, khoảng 5–7 ngày; tổng **5–6 lần** cả game | chuyến phụ, thú tinh anh, di tích, biến thể vũ khí, thử thách trùm |
| Mở **nhỏ** (thẻ, công trình, người, món) | mỗi 1–2 ngày, 3–10 phút | đã có trong lịch Master Design mục 6 |
| Số hệ mới cùng lúc | **1**; hệ kế chỉ mở sau khi hệ trước đã được dùng ít nhất một lần, cách tối thiểu 2 ngày | Ngày sang vùng (cự thú + vũ khí) không mở thêm việc phụ |
| Việc phụ đang "gọi" trên màn | tối đa **2** dấu trên bản đồ, 1 chấm đỏ | còn lại nằm yên |
| Tỉ lệ thời gian | chính **70%**, phụ **30%**; người bỏ phụ vẫn qua, người mê phụ tối đa khoảng 50% | 1 chuyến phụ mỗi sáng, 60–90 giây |

Gợi ý mốc lớn để Agent B chỉnh: ngày 8 chuyến phụ + chỗ trưng bày · 11–13 thú tinh anh/thuần hoá (nối Chuồng) · 17–19 di tích ngắn và di vật · 23 biến thể vũ khí (tinh thông) · 29–31 thử thách trùm đã hạ · 35 nhánh đường dài. Lấp đúng đoạn 28–39 vốn rỗng.

## 4. Kiến trúc nhiều nhánh
```mermaid
flowchart TD
  M["Chuyện chính: ngày → đêm → trùm"]
  P["Chuyến phụ tuỳ chọn (1 mỗi sáng)"]
  M -->|"trùm, người cứu được mở loại chuyến"| P
  M -->|gỗ đá| L["Làng: công trình, dân"]
  M -->|XP| B["Build: thẻ nét, vũ khí, kỹ năng"]
  P -->|"biến thể, di vật"| B
  P -->|"thú mới, tư chất"| T["Bạn đồng hành"]
  P -->|"mẫu vật, chiến tích"| S["Sưu tập trên lưng"]
  L -->|"chuồng, lò rèn, đài mở cách chơi"| P
  L -->|phòng thủ đêm| M
  B -->|"đổi cách chạy"| M
  B --> C["Thử thách chơi lại"]
  T -->|"mở lối cũ, ngách phụ"| P
  T -->|sức đêm| M
  C -->|"dạng vũ khí, vẻ ngoài"| S
  M -->|viên đá, vùng mới| R["Cự thú: đổi nhà, đồ trên mai"]
  R -->|"đi tới nơi mới"| P
```

| Trục | Ngắn (1 ngày) | Vừa (1 vùng) | Dài (cả game và sau đó) | Nuôi trục nào |
|---|---|---|---|---|
| Sức hero | lên một cấp | một bậc vũ khí | đủ bộ | đêm, trùm |
| Build | thử một thẻ nét | một mốc tinh thông (làm một **hành động** N lần, vd dụ húc vách) | 5 phong cách | thử thách |
| Cự thú | đồ trên mai bắn đêm đó | đổi cự thú | 6 cự thú | làng, chuyến phụ |
| Làng, dân | một công trình | cứu một người | đủ người, đủ nhà | mở loại chuyến |
| Bạn đồng hành | đi cùng một chuyến | thuần một thú tinh anh | bộ bốn tư chất | ngách, đêm |
| Sưu tập | một mẫu vật | trọn kệ một vùng | đủ 5 kệ | lý do quay lại vùng cũ |
| Thử thách | một điều kiện | ba điều kiện của trùm vùng | toàn bộ trùm | sưu tập, vẻ ngoài |

Quy tắc chống trùng: mỗi trục chỉ có **một nơi xem** và **một loại thưởng chính**; không thêm tiền tệ; mục tiêu mới đi vào Nhiệm vụ hoặc chỗ trưng bày, không mở kiểu thưởng thứ sáu (Master Design C3 đã đếm năm).

**Luật cho mọi việc phụ:** không tăng `day` · không kích đêm · không đổi độ khó đêm chính (chú ý vài phép tính đang dựa số ngày, Master Design 14.2) · lưu ngay khi về, thoát giữa chừng thì mất riêng chuyến đó · chơi lại không cho gỗ đá đáng kể (tránh cày) · trạng thái mới chỉ thêm khoá có mặc định, giữ `schema_version` 3.

## 5. Ba cảnh báo lớn nhất
1. **Việc phụ thành việc bắt buộc rồi thành việc vặt.** Nếu chuyến phụ cho sức mạnh hay gỗ đá đáng kể, người chơi sẽ thấy phải làm mỗi sáng: ngày dài thêm 30–50%, đúng cái "grind" cần tránh. Chặn: thưởng lần đầu, thiên về lựa chọn; không cân bằng đêm, trùm theo việc phụ; đo xem người bỏ hết vẫn qua.
2. **Dồn mở khoá và chấm đỏ.** Sáng sau trùm 1 đã có khoảng 11 thứ mới (Master Design C5, D9 **còn chờ duyệt**). Thêm việc phụ ngày 8 mà không rải (D9) thì tệ hơn. D9 nên được duyệt trước.
3. **Phạm vi nội dung chạy trước vòng lõi.** Năm loại hoạt động mới, mỗi loại cần thưởng, UI, cân bằng, test. Trong khi người chơi thật chưa xác nhận ba ngày đầu vui. Đề xuất chỉ thử **một** khung "chuyến phụ" + 2 biến thể (di tích ngắn, thú tinh anh) + thử thách trùm; đạt mới nhân ra. Hoãn: đua, câu, trồng, minigame riêng.

## Điểm cần chủ dự án quyết
- Master Design hiện có móc câu "bóng ngày mai" và "sáng mai lộ đầu mối kế"; đề bài đợt này yêu cầu **không gợi ý chuyện ngày sau**. Đề xuất ở đây chỉ dùng mục tiêu tự chọn đã mở làm lý do quay lại. Cần chốt bỏ phần móc câu kia.
- Master Design ghi "không thêm giờ farm, vũ khí, thú"; "biến thể vũ khí" phải hiểu là dạng hành vi của 6 loại sẵn có, và "thú tinh anh" dùng model thú sẵn có.
- "Một chuyến phụ mỗi sáng" là giới hạn theo ngày trong game, không theo giờ thật; có nên giới hạn hay cho chơi tự do cần thử.

## Hạn chế
Phần lớn nguồn chỉ là đoạn trích tìm kiếm, nhiều nguồn là hướng dẫn bên thứ ba, có chỗ mâu thuẫn; mốc mở khoá của game mobile đổi theo bản. Không có nguồn nào đo được số phút giữa các lần mở: toàn bộ mục 3 là SUY.
