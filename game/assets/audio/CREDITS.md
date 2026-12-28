# Nguồn âm thanh

Toàn bộ tiếng động, nhạc nền và tiếng nền trong game được tự tổng hợp bằng numpy, không lấy mẫu từ nguồn ngoài:

- `sfx/`: `tools/am_thanh/tieng.py` (gỗ, đá, trống da, vỏ sò, dây cung, thú gầm, nhạc hiệu).
- `music/bgm_*.ogg`, `amb/amb_rung.ogg`, `amb/amb_dem.ogg`: `tools/am_thanh/nhac.py`.
- Khối dựng tiếng chung: `tools/am_thanh/nen.py`.

Không còn dùng và không đóng vào bản web: `sfx/nhat_da.ogg`, `sfx/nhat_vat_pham.ogg` (Kenney, CC0), `amb/amb_gio.ogg` (tự tổng hợp trước đây).
