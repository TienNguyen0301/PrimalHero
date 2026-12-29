class_name HuntMap
extends RefCounted
## Bố cục bản đồ săn của B4.3: hàm thuần theo ngày và lối, KHÔNG gọi số ngẫu nhiên chung vì màn chọn đường gọi để xem trước.
## Chưa có bố cục nào bật nên luôn trả {}; nội dung thuộc B4.3.2.2.
static func base(_day: int, _route: String) -> Dictionary:  # {paths, clusters, nodes, anchors} để đè lên bố cục cũ, {} = giữ bố cục cũ
	return {}
