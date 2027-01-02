# Beastback — bộ vẽ bổ sung đợt 2

Bản bàn giao art, không thay source game, không đổi chỉ số hoặc cơ chế.

## A — 6 icon AS-02
[A_building_icons](A_building_icons): Lều dân, Bếp, Lán gỗ, Mỏ đá, Lò rèn, Kho. Icon tách PNG RGBA 192px và bản 1024px, tờ gốc lưu riêng; dùng mapping trong thư mục để đối chiếu. Lều dân, Bếp và Lán gỗ theo mô tả của người dùng vì chưa có ảnh model mới; ba công trình còn lại theo bảng progression V1.

## B — 3 icon sửa lỗi
[B_minor_icons](B_minor_icons): Thẻ nét Phá đòn không cắt mép, Nỏ bậc 1 và 5 chỉ có một mũi tên.

## C — quái và trùm phụ
- [C_enemy_views](C_enemy_views): góc sau và góc trên, theo hàng, cột trái là sau, phải là trên.
- [C_enemy_attacks](C_enemy_attacks): ba pose cho mỗi quái, theo hàng, cột trái là chuẩn bị, giữa là phát đòn, phải là hồi thế/kết thúc.
- [C_MAPPING.csv](C_MAPPING.csv): ID đề xuất từ BESTIARY.csv, vị trí trong từng tờ, hành vi cần kiểm lại.
- [C_boss_attack](C_boss_attack): ba đòn của Bọ Cạp Tinh Vương, mỗi đòn ba pose.

**Giới hạn:** tài liệu `docs/b4x/ve_lai_dot_2/YEU_CAU_VE_LAI.md` và ảnh mẫu hiện chưa truy cập được từ nhánh game trên remote. Vì vậy C là bộ 10 ứng viên được chọn theo các hành vi mới đã báo cáo, KHÔNG phải xác nhận chính xác tám quái ở Đợt 1. Đối chiếu danh sách tám con thật trước khi dựng, báo thiếu nếu có. Các tờ pose/góc nhìn là concept reference, không phải sprite hoạt ảnh hoặc model 3D. Giữ BESTIARY V2 làm thiết kế chuẩn, thống nhất tỷ lệ, số chân/ngà/vảy và các sai khác nhỏ giữa góc nhìn khi dựng rig. Các động tác là minh họa, không thay luật đòn/AI đã nghiệm thu.

## Cách tích hợp
1. Gắn A/B theo tên và so lại với model, xem thử trong UI 64px và trên màn nhỏ.
2. Chọn đúng quái Đợt 1 từ mapping C; dùng concept gốc cùng với tờ góc sau/trên, kiểm ở camera thật của game.
3. Dựng animation theo nhịp báo đòn/phát đòn/hồi thế, song song test đối phó bằng di chuyển.
4. Không ghi đè asset tốt chưa có yêu cầu; chụp ảnh sau tích hợp đối chứng.

## Bổ sung — sáu góc Nỏ & tư thế chiến đấu
- [B_weapon_turnarounds](B_weapon_turnarounds): WP-xbow-1 và WP-xbow-5, sáu góc, mỗi cây chỉ một mũi tên.
- [BOSS_03_bo_cap_attacks_v2.png](C_boss_attack/BOSS_03_bo_cap_attacks_v2.png): 4 hàng, 12 pose; ba hàng cũ giữ nguyên, hàng 4 là đâm trụ / kẹt đuôi và hở lưng / rút đuôi loạng choạng. [Hàng 4 gốc riêng](C_boss_attack/BOSS_03_bo_cap_attack04_stuck.png).
- [EX-tro-vulture_recovery_v2.png](C_enemy_attacks/EX-tro-vulture_recovery_v2.png): pose HỒI mới, thay cho ô hàng 2 cột 3 của `C_enemy_attacks/C02_tro_attack.png`. Mỏ cắm xuống đất, hai cánh xoè rũ, chân bám đất giằng rút mỏ; không bay lên. Các pose còn lại giữ nguyên. Dùng pose riêng để dựng animation, không dùng khung hồi cũ.
