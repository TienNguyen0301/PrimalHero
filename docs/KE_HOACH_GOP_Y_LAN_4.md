# Kế hoạch theo góp ý ngày 24/12/2026
Bạn đã duyệt cả bốn đợt. **Làm xong cả bốn trong ngày 24/12/2026**, đã đưa lên primalhero.tieny.xyz cùng ngày. PvP và tiền thật để sau. Tất cả mục dưới đây là thêm ngoài kịch bản V0.3. Mọi con số giá là đề xuất, chỉnh sau khi có người chơi thật.

## 1. Màn hình chính
Chạm vào mặt nhân vật không còn mở gì, chỉ để xem máu và cấp. Các nút nằm sẵn dưới màn hình:

```
 [cần điều khiển]   [Nhân vật] [Cửa hàng]      (đá)(bom)(bom)
                                                 ( KỸ NĂNG )
```
- **Nhân vật**, **Cửa hàng** nằm giữa đáy, chỗ ba ô đá bom đang đứng. Có chấm đỏ khi có đồ mới hoặc quà miễn phí.
- Ba ô đá, bom thu nhỏ, xếp vòng cung quanh nút kỹ năng ở góc phải.
- Bấm mở thì game tự dừng. Ban đêm vẫn bấm được.

## 2. Màn Nhân vật
Bố cục kiểu XP Hero, vẽ bằng bộ khung đá và gỗ của game mình, không lấy hình của họ.

```
          Tên, cấp, lực chiến
 [Đá]                          [Mũ]
 [Bom 1]     HERO 3D           [Áo]
 [Bom 2]   đứng trên bệ đá     [Giày]
 [Kỹ năng]                     [Vòng cổ]
             [Thú cưỡi]
 ------- Mặc tốt nhất ------- 
 Túi: Vũ khí | Trang bị | Kỹ năng | Thú | Skin
 [ ][ ][ ][ ][ ]   viền màu theo độ hiếm, số cấp ở góc,
 [ ][ ][ ][ ][ ]   mũi tên xanh khi nâng được
```
- Bấm một ô đang mặc: túi lọc ra đúng loại đó.
- Bấm một món: hiện thẻ nhỏ so với món đang mặc, có nút **Mặc** và **Nâng cấp**.
- Đồ mới tốt hơn vẫn tự mặc như bạn đã chốt, trừ ô nào bạn đã tự tay chọn.

## 3. Cưỡi thú
Nguyên nhân: hero chưa có động tác ngồi, và con thú đang dùng lại model lợn rừng của quái.
- Làm dáng ngồi thật: gập gối, hai chân kẹp hông thú, người nhún theo bước, tay vẫn ném được. Áp cho cả Róc, Bụp, Mèo.
- Dựng 3 thú nhà mới, có yên và dây cương, mắt to, dáng tròn, không giống quái:

| Thú | Mở khi | Khác nhau |
|---|---|---|
| Lợn Gai | Chuồng thú cấp 1 | Húc văng quái nhỏ khi chạy |
| Thằn Lằn Gió | Chuồng thú cấp 3 | Chạy nhanh nhất |
| Tê Giác Con | Hạ Thạch Vương | Đỡ bớt đòn, húc mạnh nhất |

## 4. Nhìn ra con rùa
Nguyên nhân: máy quay bám sát người nên đầu và chân rùa luôn nằm ngoài khung. Tôi đã thử 4 góc trong game, góc ngoài cùng bên trái là hiện tại:

![Bốn góc máy đã thử](img/goc_nhin_rua.jpg)

- Đề xuất **góc thứ 2 khi đứng trên lưng rùa**: thấy đầu, vành mai và cả làng.
- **Góc thứ 3 trong khoảng 2 giây** mỗi sáng và lúc vừa lên lưng: thấy cả con rùa đang đi rồi mới kéo gần lại.
- Người và chữ nhỏ đi ở góc 2, nên phải phóng to bảng giá xây và làm viền sáng quanh hero.
- Làm lại rùa cho đẹp: mắt và mặt rõ hơn, vảy mai có vân phát sáng, rêu và cây nhỏ, chân lộ ra hai bên, đầu quay nhìn khi có quái, bụi mỗi bước chân.

## 5. Tiền tệ
| | Dùng để | Kiếm ở đâu |
|---|---|---|
| **Gỗ, đá** (đang có) | Chỉ để xây làng | Đi săn, dân khai thác |
| **Vỏ Sò**, tiền chính | Nâng vũ khí, trang bị, thú; mua đồ trong cửa hàng | Quái, giữ được đêm, nhiệm vụ, rương |
| **Ngọc Rùa**, tiền nạp | Skin, mai rùa, thú trang trí, rương, đổi ra Vỏ Sò | Nạp tiền; cho miễn phí khi hạ trùm và qua mốc ngày |

## 6. Cửa hàng bán gì
| Quầy | Bán | Trả bằng |
|---|---|---|
| **Hôm nay** | 1 quà miễn phí, 5 món đổi mỗi ngày | Vỏ Sò, vài món Ngọc |
| **Rương** | Rương gỗ, rương pha lê; ghi rõ tỉ lệ ra đồ | Xem quảng cáo, Vỏ Sò, Ngọc |
| **Trang trí** | Skin hero, mai rùa, yên thú, kiểu lều | Ngọc |
| **Nạp** | Gói Ngọc 25.000đ, 129.000đ, 249.000đ; gói tân thủ 49.000đ; gỡ quảng cáo 79.000đ | Tiền thật |

- **Doanh thu đến từ:** quầy Nạp, quảng cáo tự chọn xem, sau này là thẻ mùa. Tới giờ vẫn là 0 đồng.
- Đợt này làm đủ cửa hàng và tiền trong game. Quầy Nạp để ở chế độ **mua thử, không trừ tiền**, vì tiền thật cần bạn mở tài khoản nhà phát triển.
- Mọi món tăng sức mạnh đều kiếm được bằng cách chơi. Nạp tiền chỉ nhanh hơn, để sau này làm PvP không bị chê là ai nạp người đó thắng.

## 7. Trang bị cho rùa và PvP (làm sau)
- **Trang bị rùa:** 4 ô Mai, Đầu, Chân, Vũ khí lưng. Ví dụ mai gai phản đòn, máy bắn đá, sừng húc. Làm trước, vì dùng được luôn khi giữ làng ban đêm.
- **PvP kiểu đánh lén:** rùa của bạn gặp bản sao rùa của người khác, hai bên tự đánh, bạn điều khiển hero. Không cần hai người cùng lúc trên mạng.
- PvP cần máy chủ, tài khoản người chơi và chống gian lận, nên chỉ làm khi đã có người chơi thật.

## 8. Thứ tự làm
| Đợt | Gồm | Xong khi |
|---|---|---|
| **1** | Màn hình chính, màn Nhân vật, góc nhìn rùa | Người mới tự tìm được chỗ đổi đồ, nhìn vào biết đang ở trên lưng rùa |
| **2** | Dáng cưỡi, 3 thú mới, làm lại con rùa | Hero ngồi đúng trên cả 3 thú |
| **3** | Vỏ Sò, Ngọc Rùa, cửa hàng, mua thử | Kiếm, tiêu, mua được trọn vòng; bot chơi không bị thiếu tiền |
| **4** | Trang bị cho rùa | Mỗi món đổi hẳn cách giữ đêm |
| **Sau** | PvP, tiền thật | Có máy chủ và tài khoản nhà phát triển |

## 9. Số đang dùng trong game
Mọi số nằm trong `game/data/shop.json`, `tgear.json`, `mounts.json`, `nights.json`, chỉnh không phải sửa mã.

**Vỏ Sò kiếm được:** quái thường 1–3, quái to nhiều hơn; giữ một đêm 15 + 3 × số ngày; xong việc trong ngày 8; rương ngoài rừng 20.
**Ngọc Rùa miễn phí:** hạ trùm 20; mốc ngày 3, 5, 8, 10, 13 được 10, 10, 15, 15, 20.

**Trang bị Cụ Rùa:**
| Ô | Món | Mở khi | Ban đêm |
|---|---|---|---|
| Vũ khí lưng | Máy bắn đá | Ngày 3 | Bắn đá tảng vào chỗ đông quái nhất |
| Chân | Vòng chân gai | Ngày 4 | Quái leo lên thì mất 22% máu |
| Mai | Mai gai | Ngày 5 | Quái đánh lều, rào thì bị đâm lại |
| Đầu | Mũ sừng húc | Hạ Vua Sừng Đá | Húc văng cả đám, 13 giây một lần |
| Mai | Mai khiên đá | Ngày 2 trong hang | Lều thêm 35% máu, quái leo chậm hơn 40% |
| Chân | Giày đá nặng | Ngày 3 trong hang | Dậm chân, quái đang leo rơi xuống |
| Vũ khí lưng | Nỏ xương lớn | Ngày 5 trong hang | Tên xuyên cả hàng quái |
| Đầu | Vương miện băng | Hạ Thạch Vương | Đóng băng mọi quái trên lưng |

**Khác kịch bản V0.3:** kịch bản cho trang bị rùa mở từ ngày 22, bản này mở từ ngày 3 để thử sớm. Từ ngày 6 quái đêm khoẻ thêm 28% máu và 10% sức đánh mỗi ngày, vì người chơi giờ nâng cấp được nhiều thứ. Bot chơi thử hết chặng 2: nâng cấp đều thì không thua đêm nào, không nâng gì thì thua 2 đêm, cả hai vẫn hạ được trùm.

## 10. Chỉnh sau khi bạn chơi bản công khai
- Góc nhìn ban ngày trên lưng rùa giờ gần và đi theo hero, giống hệt góc đêm đánh quái. Con rùa chỉ hiện trọn khoảng 1 giây đầu mỗi ngày, bấm chạy là vào góc gần ngay. Muốn ngắm cả con thì mở màn Cụ Rùa.
- Thẻ "đồ mới" chờ chữ "Ngày…" tắt rồi mới hiện; câu hướng dẫn không còn nằm dưới thanh máu lều.
- Màn Dân làng: trước đây có nhiều công trình là tràn khỏi đáy màn. Giờ dùng khung gọn như màn Làng, hiện đủ 7 công trình, có hình người đang làm ở góc ô. Mọi bảng kiểu cũ nếu dài quá thì tự cuộn.
