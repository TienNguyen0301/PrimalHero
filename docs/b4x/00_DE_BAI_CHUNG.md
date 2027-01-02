# B4X — Đề bài chung cho 8 agent (Lead viết, 31/12/2026)

Game: **Beastback: Bộ Lạc Cự Thú** (PrimalHero, "Làng Trên Lưng Rùa"). Godot 4.7, GDScript, màn dọc 9:16, 3D nhìn từ cao 59°. Đợt này CHỈ nghiên cứu và thiết kế; chưa ai sửa code.

## 1. Feedback thật của người chơi (bản 1.5)
Nhịp quá nhanh, chưa kịp tận hưởng · săn, gom, xây lặp lại · bản đồ trong vùng giống nhau · vũ khí, trang bị, kỹ năng chưa hấp dẫn · VFX thiếu chất lượng, thiếu bản sắc, không hợp kỹ năng · UI và thứ tự mở khoá chưa hợp lý · thiếu phiêu lưu, bất ngờ, cảm xúc, lý do quay lại.
**Không được** chữa bằng cách tăng giờ farm, thêm vật phẩm, tăng số quái.

Lưu ý: trước đây chủ dự án từng chê game **chậm**. Nên "quá nhanh" là nội dung trôi quá nhanh và không đọng lại, KHÔNG phải hero chạy nhanh. Đừng đề xuất làm chậm thao tác.

## 2. Lead tự chơi bản 1.5 (FACT, 31/12/2026)
- Bước khỏi rùa khoảng 5 giây là gặp 3 thằn lằn đầu đời. Kỹ năng "Sỏi khổng lồ" **tự tung** từ xa, 110 sát thương lên con 40 máu: cả 3 chết trong chưa tới 1 giây, khi người chơi còn chưa thấy rõ con quái. Nhiệm vụ "Hạ 3 thằn lằn con" xong ở giây thứ 8.
- Giây 23: lên cấp 2, bảng chọn thẻ hiện: "Máu +20", "Nổ rộng +10%", "Đánh nhanh +8%". Ba thẻ đều là con số, không thẻ nào đổi cách chơi.
- Ngày 1 dài 60 giây. Cây to nhất cho đồ sau khoảng 2 giây đứng cạnh. Chặt 2 cây là đủ mục tiêu.
- Đêm 1: 6 con chia hai đợt cùng hướng. Đứng yên cạnh lều, không chạm màn hình, thắng, không mất máu.
- Trọn một ngày và đêm đầu: khoảng 100 giây. Không có khoảnh khắc nào phải quyết định.
- Đất: cỏ và đường đất, màu đều nhau; không có mốc lớn nào để nhớ. Quái đứng chờ trên đường.

## 3. Những điều chủ dự án ĐÃ CHỐT (không đề xuất trái; muốn đổi thì ghi riêng mục "Xin đổi quyết định" kèm lý do)
- Chơi một tay: chỉ kéo để chạy. Vũ khí tự đánh, kỹ năng tự tung; chạm nút kỹ năng thì tung ngay. **Không thêm nút chiến đấu.**
- 6 loại vũ khí × 8 bậc, 10 cấp lên 1 bậc, **tiến hoá** thay ghép. 1 ô chính + 2 ô phụ, loại nào cũng lắp được mọi ô; chỉ ô chính có kỹ năng. Kỹ năng bắn ra chính vũ khí hay đạn của loại đó, đúng hình bậc đang cầm. Từng chê: đá nảy nảy, "ném đá mà có lốc xoáy".
- 4 ô trang bị × 8 bậc, 21 thú cưỡi, 6 cự thú (Rùa → Ma Mút → Tê Tê → Ba Sừng → Rồng → Hươu), 5 hero, 13–14 công trình. Hạ trùm vùng thì cả làng dọn sang cự thú mới, công trình giữ nguyên.
- Không sảnh. **Quay chậm chỉ khi hạ boss.** Không dải chữ hướng dẫn, chỉ bàn tay và mũi tên. Không bắt người chơi đoán mò công thức.
- UI thoáng, ít viền, chỉ ô đồ có viền độ hiếm; tính năng mới vào hai cột nút, không thêm ô chữ; chữ không tràn.
- Cây đá thấy là khai thác được; không rải cây đá trang trí trong vùng đi được (giật, gây hiểu lầm). Viền map vẽ gộp.
- Art: ChatGPT vẽ concept, rồi dựng 3D; **không tự chế icon từ khối đơn giản**. Âm thanh: không tự tổng hợp bằng mã, nhờ công cụ tạo tiếng thật.
- Đòn đánh phải "đã tay". Mỗi ngày một nơi khác. Xây phải thấy được xây.
- Ưu tiên chạy đúng và đẹp trên PC trước; Redmi Note 8 không phải điều kiện chặn. Vẫn phải nhẹ: mục tiêu dưới 700 node, giật chủ yếu do dịch shader giữa trận (vật liệu mới phải vào `warm.gd`).
- Bản lưu của người chơi không được hỏng: `schema_version` 3, migration có test. Không tự push, merge, phát hành.

## 4. Nơi đọc (CHỈ ĐỌC)
- Mã và dữ liệu đúng bản 1.5: `~/lam_viec/ph_b432/goi_sach/game/` (scripts, data; bốn công tắc `poi.json` đều bật).
- Tài liệu: `~/lam_viec/ph_b432/w/docs/`: `KICH_BAN_LANG_TREN_LUNG_RUA.md`, `B43_MASTER_DESIGN_PROPOSAL.md`, `b43/` (GAMEPLAY_DEPTH_BPLUS rất đáng đọc), `GAME_PROGRESSION_AND_BALANCE.md`, `B45_BAO_CAO_CUOI.md`, `ENDGAME_VONG_XOAY.md`, `lo_trinh/noi_dung.txt`, `Y_TUONG_*.md`.
- Ảnh chụp trong game: `/tmp/claude-1000/s/522718998840/scratchpad/anh/<phần>/*.png` (đang được chụp thêm; `new day night boss danh vung vung2 hang v3 v4 v5 trum2 t3 t4 ui2 vk kn cuoi toi s_* map`).

## 5. Luật làm việc
- Chỉ được ghi ĐÚNG MỘT file của mình trong `/mnt/hdd/tiennh/GameFree/PrimalHero/docs/b4x/`. Không sửa gì khác. Không git. **Không chạy Godot** (Lead đang dùng). Không mở trình duyệt Claude_Browser. File tạm: thư mục con mang tên mình trong `/tmp/claude-1000/s/522718998840/scratchpad/`.
- Không gọi thêm agent, trừ `web-fetch` để đọc trang web nếu có.
- Viết tiếng Việt, đi thẳng vào việc, tối đa khoảng 300 dòng. Bảng khi so sánh. Không viết lại điều đã có trong đề bài.
- Nhãn bằng chứng: **FACT** (đọc trong mã, dữ liệu, kèm file:dòng), **NGUỒN** (link, ghi rõ "đã đọc trang" hay "chỉ thấy đoạn trích tìm kiếm"), **ƯỚC TÍNH**, **GIẢ THUYẾT**. Không bịa nguồn, số liệu, trích dẫn. Trích nguyên văn dưới 15 từ.
- Mọi đề xuất trả lời: *giúp người chơi vui hơn, tò mò hơn, hay có mục tiêu rõ hơn như thế nào?* Kèm chi phí (S <1 giờ, M 1–4, L 4–12, XL >12 giờ làm của agent) và cách tận dụng thứ đã có.
- Không chép nhân vật, bản đồ, UI, tên gọi của game khác; chỉ rút nguyên lý.
- Đề xuất ít mà sắc. Phải nói rõ thứ gì nên **bỏ hoặc hoãn**. Vertical Slice dự kiến là một chương 5–7 ngày game liên tiếp: đánh dấu phần nào của mình cần cho slice.
- Trả lời cuối cho Lead: dưới 400 từ, gồm 5 kết luận quan trọng nhất, chỗ mâu thuẫn với quyết định cũ, điều chưa chắc.
