extends Node
## Cổng quảng cáo / mua hàng / thống kê: bản giả cho prototype, chưa nối SDK nào, không gửi dữ liệu ra ngoài.
signal reward_ready(ok: bool)
var log_events: Array[Dictionary] = []

func _exit_tree() -> void:  # thả bộ nhớ dùng chung trước khi engine đóng
	Toon._shared.clear(); Toon._shader = null; UiKit._theme = null; UiKit.title = null; EnemyBar._sh = null

var ad_sec: float = 3.0
var _ad: CanvasLayer
func show_rewarded(_place: String) -> void:  # bản giả lập: hiện khung 3 giây rồi trả thưởng, chưa có quảng cáo thật. Nối SDK thì chỉ thay hàm này
	if _ad: return
	_ad = CanvasLayer.new(); _ad.layer = 60; add_child(_ad); var was := get_tree().paused; get_tree().paused = true
	var b := ColorRect.new(); b.color = Color(0.02, 0.03, 0.03, 0.97); b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _ad.add_child(b); var v := VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_child(v)
	v.add_child(UiKit.label("Test Ads", 84, UiKit.AMBER, UiKit.title, true)); var n := UiKit.label("", 120, UiKit.CREAM, UiKit.title, true); v.add_child(n)
	var left := ad_sec
	while left > 0.0:
		n.text = str(ceili(left)); await get_tree().create_timer(minf(1.0, left)).timeout; left -= 1.0
	_ad.queue_free(); _ad = null; get_tree().paused = was; reward_ready.emit(true)
func purchase(sku: String) -> bool:  # mua thử: không trừ tiền. Alpha tắt hẳn bằng "sell" trong shop.json; nối cổng thanh toán thật thì chỉ thay hàm này
	if not bool(Data.shop.sell): return false
	track("purchase_test", {"sku": sku}); return true
func track(event: String, params: Dictionary = {}) -> void:
	log_events.append({"event": event, "params": params, "t": Time.get_ticks_msec()})
	if log_events.size() > 200:
		log_events.pop_front()
