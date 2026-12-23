# Graybox level layout proposals
Mục tiêu đưa art concept vào Godot, không phải map procedural hoặc gameplay chính thức. Dùng một tile world XZ 60×60m, origin tâm. Nhân vật spawn ở vùng dưới theo camera; checkpoint đầu và đường vòng. Giai đoạn Rừng Sỏi bám GDD: 3 cụm quái, 1 chest, 1 collection, 1 boss gate. Bốn vùng tiếp theo đề xuất cùng structure để đo camera và thời lượng trước khi mở rộng.

## Quy ước
X = ngang map, Z = dọc map, -Z = hướng cửa boss; entry ở Z=+25. Lối chính nên rộng đủ né, không đặt collider trang trí che hẹp lối. Nghĩa của tọa độ là center, world unit meter. Tọa độ và radius là seed đề xuất chưa cân bằng, không phải production values.

| Vùng | Bố cục | Hazard |
|---|---|---|
| Rừng Sỏi | Vòng quanh boulder và cây, 3 cụm quái cách nhau | Không hazard mở đầu; học combo |
| Đầm Xương | Causeway 2 nhánh xen nước nông, fossil gateway | Độc tím ngoài lối chính, nước làm lộ đường |
| Núi Lửa | Hai vòng quanh basalt, lava ở hai biên, đường tắt qua khe nóng | Lava/heat, có vùng safe |
| Băng Nguyên | Sân rộng có băng giữa, lối tuyết không trượt vòng ngoài | Trượt có thể đo trước, không đường cụt nguy hiểm |
| Thung Lũng Cổ | Hành lang ruin mở, nền tròn ở giữa làm landmark, cổng vault phía trên | Rào/di tích thấp, năng lượng theo telegraph |

Bố trí arena boss trong scene riêng có vòng tránh và camera zoom đủ thấy boss + warning. Không spawn enemy ngoài arena boss đầu. Xem arena visual reference; hình minh họa không chứa dữ liệu collider. Kích thước không được khóa trước playtest: neutral arena khoảng 28m đường kính là seed đề xuất, kiểm tra bằng movement 4m/s và warning theo GDD.
