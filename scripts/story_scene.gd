# 开场互动剧情：原著序章视觉小说层。
#
# 为什么做成 CanvasLayer + 自绘：
#   · 要盖住游戏场景（标题页、HUD），又能独立开关，不影响对局状态机；
#   · 背景 Ken Burns、手电光、飘尘、暗角、震屏都是轻量自绘，Web 端无额外依赖；
#   · 按钮用真 Button，手机触摸与键盘都能操作。
#
# 流程：首次打开游戏 → StoryScene 播放 → 结束发 finished → Game 进入标题页。
# 剧情期间 Game 保持 State.STORY，_physics_process 直接返回，不会刷怪或计时。
class_name StoryScene
extends CanvasLayer

signal finished

const TYPE_SPEED: float = 30.0
const PORTRAIT_H: float = 330.0
const FADE_TIME: float = 0.28
const TERM_TIME: float = 7.0

## 自绘氛围层：暗角、飘尘、手电光锥、红雾/蓝光脉冲。
class Atmosphere extends Control:
	var bg_key: String = "study"
	var fx: String = ""
	var clock: float = 0.0
	var _motes: Array[Dictionary] = []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		# 固定伪随机，避免每次切幕时粒子跳位得太突兀。
		var rng := RandomNumberGenerator.new()
		rng.seed = 20261222
		for i in 60:
			_motes.append({
				"x": rng.randf(),
				"y": rng.randf(),
				"speed": rng.randf_range(0.012, 0.045),
				"size": rng.randf_range(1.0, 2.8),
				"phase": rng.randf_range(0.0, TAU),
			})

	func _process(delta: float) -> void:
		clock += delta
		queue_redraw()

	func _draw() -> void:
		var s: Vector2 = size
		var w: float = s.x
		var h: float = s.y

		# 手电光锥：从画面下方偏左缓慢扫过，暖光随呼吸微动。
		var sweep: float = sin(clock * 0.55) * w * 0.09
		var origin := Vector2(w * 0.34 + sweep, h * 0.96)
		var warm: bool = bg_key == "study" or bg_key == "coffin"
		var beam_color: Color = Color(1.0, 0.84, 0.58) if warm else Color(0.55, 0.88, 1.0)
		for i in 7:
			var t: float = float(i) / 7.0
			var spread: float = lerpf(70.0, 250.0, t)
			var reach: float = lerpf(140.0, 640.0, t)
			var end := Vector2(origin.x + sweep * 0.8, origin.y - reach)
			var alpha: float = (1.0 - t) * 0.022 + 0.008
			var c: Color = beam_color
			c.a = alpha
			draw_colored_polygon(PackedVector2Array([
				origin + Vector2(-spread * 0.18, 0.0),
				origin + Vector2(spread * 0.18, 0.0),
				end + Vector2(spread, 0.0),
				end - Vector2(spread, 0.0),
			]), c)

		# 飘尘 / 雪：青铜门向下飘雪，其余场景向上浮尘。
		var mote_color: Color = Color(0.92, 0.97, 1.0)
		if bg_key == "study":
			mote_color = Color(1.0, 0.85, 0.58)
		elif bg_key == "coffin":
			mote_color = Color(1.0, 0.68, 0.52)
		elif bg_key == "tunnel":
			mote_color = Color(0.65, 0.92, 0.95)
		for m: Dictionary in _motes:
			var y: float = float(m["y"])
			if bg_key == "gate":
				y = fposmod(y + clock * float(m["speed"]) * 1.4, 1.0)
			else:
				y = fposmod(y - clock * float(m["speed"]), 1.0)
			var x: float = fposmod(float(m["x"]) + sin(clock * 0.7 + float(m["phase"])) * 0.008, 1.0)
			var c: Color = mote_color
			c.a = 0.20 + 0.30 * (0.5 + 0.5 * sin(clock * 1.8 + float(m["phase"])))
			draw_circle(Vector2(x * w, y * h), float(m["size"]), c)

		# 场景氛围脉冲：红雾 / 幽蓝 / 震动警示。
		if fx == "alert":
			var pulse: float = 0.06 + 0.05 * (0.5 + 0.5 * sin(clock * 4.5))
			draw_rect(Rect2(Vector2.ZERO, s), Color(0.75, 0.10, 0.08, pulse))
		elif fx == "glow":
			var pulse: float = 0.04 + 0.04 * (0.5 + 0.5 * sin(clock * 2.2))
			draw_rect(Rect2(Vector2.ZERO, s), Color(0.14, 0.58, 0.78, pulse))
		elif fx == "shake":
			var pulse: float = 0.03 + 0.07 * absf(sin(clock * 9.0))
			draw_rect(Rect2(Vector2.ZERO, s), Color(0.80, 0.16, 0.12, pulse))

		# 暗角：八层内缩半透明黑框，压住四周让视线聚到对话与立绘。
		for i in 8:
			var inset: float = float(i) * minf(w, h) * 0.022
			var a: float = 0.075 * (1.0 - float(i) / 8.0)
			var c := Color(0.0, 0.0, 0.0, a)
			draw_rect(Rect2(0.0, 0.0, w, inset), c)
			draw_rect(Rect2(0.0, h - inset, w, inset), c)
			draw_rect(Rect2(0.0, inset, inset, h - inset * 2.0), c)
			draw_rect(Rect2(w - inset, inset, inset, h - inset * 2.0), c)

		# 底部对话区压暗，保证文字在亮背景上也读得清。
		for i in 6:
			var t: float = float(i) / 6.0
			var top: float = h * 0.66 + t * h * 0.08
			draw_rect(Rect2(0.0, top, w, h - top), Color(0.02, 0.03, 0.05, 0.11))


var _nodes: Dictionary = {}
var _current_id: String = ""
var _node: Dictionary = {}
var _shown_chars: int = 0
var _char_accum: float = 0.0
var _node_time: float = 0.0
var _tags: Array[String] = []
var _terms_seen: Array[String] = []
var _active_term: String = ""
var _term_time: float = 0.0
var _bg_key: String = ""
var _transition: float = 0.0
var _shake_time: float = 0.0
var _choice_buttons: Array[Button] = []
## _ended 表示已发出 finished、正在退出序章；_ending_shown 表示结尾面板已展示。
## 两者必须分开，否则结尾一出现就不能再点「进入游戏」。
var _ended: bool = false
var _ending_shown: bool = false
var _choices_open: bool = false
var _full_text: String = ""

var _root: Control = null
var _bg: TextureRect = null
var _veil: ColorRect = null
var _atmos: Atmosphere = null
var _portrait_left: TextureRect = null
var _portrait_right: TextureRect = null
var _chapter_label: Label = null
var _progress_label: Label = null
var _skip_button: Button = null
var _mute_button: Button = null
var _term_card: PanelContainer = null
var _term_title: Label = null
var _term_body: Label = null
var _dialog: Control = null
var _speaker_label: Label = null
var _text_label: Label = null
var _continue_label: Label = null
var _choice_box: VBoxContainer = null
var _ending_panel: PanelContainer = null
var _ending_info: Label = null
var _ending_button: Button = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 40
	for item: Dictionary in StoryData.nodes():
		_nodes[String(item["id"])] = item
	_build()
	_set_node(StoryData.start_id(), true)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = UiStyle.theme()
	add_child(_root)

	_bg = TextureRect.new()
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.pivot_offset = Vector2(640.0, 360.0)
	# 四周多铺 18 像素，震屏时不会露出黑边。
	_bg.offset_left = -18.0
	_bg.offset_top = -18.0
	_bg.offset_right = 18.0
	_bg.offset_bottom = 18.0
	_root.add_child(_bg)

	_atmos = Atmosphere.new()
	_atmos.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_atmos)

	_veil = ColorRect.new()
	_veil.color = Color(0.0, 0.0, 0.0, 1.0)
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_veil)

	# 左右角色立绘：底部落在对话框上沿，淡入 + 轻微呼吸。
	_portrait_left = _make_portrait()
	_root.add_child(_portrait_left)
	_portrait_right = _make_portrait()
	_root.add_child(_portrait_right)

	# 顶部章节条：章节名 + 进度点 + 跳过 / 静音。
	var top := PanelContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_top = 12.0
	top.offset_left = 24.0
	top.offset_right = -24.0
	top.add_theme_stylebox_override("panel", _soft_panel())
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(top)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 12)
	top.add_child(top_row)

	_chapter_label = Label.new()
	_chapter_label.add_theme_font_size_override("font_size", 16)
	_chapter_label.add_theme_color_override("font_color", Color(0.96, 0.86, 0.64))
	top_row.add_child(_chapter_label)

	_progress_label = Label.new()
	_progress_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_progress_label.add_theme_font_size_override("font_size", 12)
	_progress_label.add_theme_color_override("font_color", UiStyle.DIM)
	top_row.add_child(_progress_label)

	_skip_button = _make_small_button("跳过序章")
	_skip_button.pressed.connect(_skip)
	top_row.add_child(_skip_button)

	_mute_button = _make_small_button("静音")
	_mute_button.pressed.connect(_toggle_mute)
	top_row.add_child(_mute_button)
	_refresh_mute_label()

	# 原著词条卡：右侧弹出，讲清「粽子」「尸蟞」等行话。
	_term_card = PanelContainer.new()
	_term_card.add_theme_stylebox_override("panel", _term_panel())
	_term_card.custom_minimum_size = Vector2(290.0, 116.0)
	_term_card.clip_contents = true
	_term_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_term_card)
	var term_box := VBoxContainer.new()
	term_box.add_theme_constant_override("separation", 4)
	_term_card.add_child(term_box)
	_term_title = Label.new()
	_term_title.add_theme_font_size_override("font_size", 13)
	_term_title.add_theme_color_override("font_color", Color(0.98, 0.82, 0.50))
	term_box.add_child(_term_title)
	_term_body = Label.new()
	_term_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_term_body.custom_minimum_size = Vector2(250.0, 78.0)
	_term_body.add_theme_font_size_override("font_size", 12)
	_term_body.add_theme_color_override("font_color", Color(0.88, 0.91, 0.96))
	term_box.add_child(_term_body)
	_term_card.visible = false

	# 选项列表：竖排在对话框上方，触摸也能点。
	_choice_box = VBoxContainer.new()
	_choice_box.add_theme_constant_override("separation", 8)
	_choice_box.alignment = BoxContainer.ALIGNMENT_END
	_root.add_child(_choice_box)

	# 底部对话框：自绘半透明面板 + 金色边线。位置和尺寸统一由 _layout 显式给出。
	_dialog = _DialogBox.new()
	_dialog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_dialog)

	var dbox := MarginContainer.new()
	dbox.add_theme_constant_override("margin_left", 26)
	dbox.add_theme_constant_override("margin_right", 26)
	dbox.add_theme_constant_override("margin_top", 14)
	dbox.add_theme_constant_override("margin_bottom", 14)
	_dialog.add_child(dbox)

	var dvbox := VBoxContainer.new()
	dvbox.add_theme_constant_override("separation", 6)
	dbox.add_child(dvbox)

	_speaker_label = Label.new()
	_speaker_label.add_theme_font_size_override("font_size", 15)
	_speaker_label.add_theme_color_override("font_color", Color(0.98, 0.82, 0.50))
	dvbox.add_child(_speaker_label)

	_text_label = Label.new()
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.custom_minimum_size = Vector2(0.0, 62.0)
	_text_label.add_theme_font_size_override("font_size", 17)
	_text_label.add_theme_color_override("font_color", UiStyle.TEXT)
	_text_label.add_theme_constant_override("line_spacing", 6)
	dvbox.add_child(_text_label)

	_continue_label = Label.new()
	_continue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_continue_label.add_theme_font_size_override("font_size", 12)
	_continue_label.add_theme_color_override("font_color", UiStyle.ACCENT)
	dvbox.add_child(_continue_label)

	# 结尾面板：交代原著脉络与玩法入口。
	_ending_panel = PanelContainer.new()
	_ending_panel.add_theme_stylebox_override("panel", UiStyle.panel_style())
	_ending_panel.custom_minimum_size = Vector2(540.0, 0.0)
	_root.add_child(_ending_panel)
	var ebox := MarginContainer.new()
	ebox.add_theme_constant_override("margin_left", 34)
	ebox.add_theme_constant_override("margin_right", 34)
	ebox.add_theme_constant_override("margin_top", 26)
	ebox.add_theme_constant_override("margin_bottom", 24)
	_ending_panel.add_child(ebox)
	var evbox := VBoxContainer.new()
	evbox.add_theme_constant_override("separation", 10)
	ebox.add_child(evbox)
	var etitle := Label.new()
	etitle.text = "神墓逃亡"
	etitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etitle.add_theme_font_size_override("font_size", 36)
	etitle.add_theme_color_override("font_color", Color(0.98, 0.86, 0.62))
	evbox.add_child(etitle)
	var esub := Label.new()
	esub.text = "序章完 · 墓门已开"
	esub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	esub.add_theme_font_size_override("font_size", 13)
	esub.add_theme_color_override("font_color", UiStyle.ACCENT)
	evbox.add_child(esub)
	_ending_info = Label.new()
	_ending_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ending_info.custom_minimum_size = Vector2(470.0, 0.0)
	_ending_info.add_theme_font_size_override("font_size", 14)
	_ending_info.add_theme_color_override("font_color", Color(0.85, 0.89, 0.95))
	_ending_info.add_theme_constant_override("line_spacing", 7)
	evbox.add_child(_ending_info)
	_ending_button = _make_primary_button("进入《神墓逃亡》")
	_ending_button.pressed.connect(_finish)
	evbox.add_child(_ending_button)
	_ending_panel.visible = false

	_layout()


class _DialogBox extends PanelContainer:
	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color(0.03, 0.04, 0.07, 0.88))
		draw_rect(Rect2(0.0, 0.0, r.size.x, 2.0), Color(0.80, 0.64, 0.36, 0.65))


func _layout() -> void:
	if get_viewport() == null or not is_instance_valid(_root):
		return
	var view: Vector2 = get_viewport().get_visible_rect().size
	var scale: float = minf(view.x / 1280.0, view.y / 720.0)
	var ph: float = PORTRAIT_H * scale
	if is_instance_valid(_portrait_left):
		_portrait_left.size = Vector2(ph * 0.85, ph)
		_portrait_left.position = Vector2(view.x * 0.06, view.y - ph - 156.0 * scale)
	if is_instance_valid(_portrait_right):
		_portrait_right.size = Vector2(ph * 0.85, ph)
		_portrait_right.position = Vector2(view.x * 0.94 - ph * 0.85, view.y - ph - 156.0 * scale)
	if is_instance_valid(_dialog):
		_dialog.size = Vector2(view.x - 48.0 * scale, 146.0 * scale)
		_dialog.position = Vector2(24.0 * scale, view.y - 166.0 * scale)
	if is_instance_valid(_choice_box):
		_choice_box.size = Vector2(520.0 * scale, 3.0 * 52.0 * scale)
		_choice_box.position = Vector2(view.x * 0.5 - 260.0 * scale,
				view.y - 182.0 * scale - 3.0 * 52.0 * scale)
	if is_instance_valid(_term_card):
		_term_card.size = Vector2(290.0 * scale, 116.0 * scale)
		_term_card.position = Vector2(view.x - 314.0 * scale, 84.0 * scale)
		_term_body.custom_minimum_size = Vector2(250.0 * scale, 78.0 * scale)
	if is_instance_valid(_ending_panel):
		_ending_panel.size = Vector2(540.0 * scale, 340.0 * scale)
		_ending_panel.position = Vector2((view.x - 540.0 * scale) * 0.5,
				(view.y - 340.0 * scale) * 0.5)


func _make_portrait() -> TextureRect:
	var rect := TextureRect.new()
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.visible = false
	return rect


func _soft_panel() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.03, 0.05, 0.08, 0.72)
	s.border_color = Color(0.55, 0.45, 0.28, 0.55)
	s.set_border_width_all(1)
	s.set_corner_radius_all(8)
	s.content_margin_left = 14.0
	s.content_margin_right = 14.0
	s.content_margin_top = 6.0
	s.content_margin_bottom = 6.0
	return s


func _term_panel() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.05, 0.07, 0.11, 0.94)
	s.border_color = Color(0.85, 0.68, 0.38, 0.80)
	s.set_border_width_all(1)
	s.set_corner_radius_all(10)
	s.content_margin_left = 14.0
	s.content_margin_right = 14.0
	s.content_margin_top = 10.0
	s.content_margin_bottom = 10.0
	return s


func _make_small_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_color_override("font_color", UiStyle.TEXT)
	b.add_theme_stylebox_override("normal", UiStyle.button_style(Color(0.10, 0.13, 0.18, 0.9), UiStyle.BORDER))
	b.add_theme_stylebox_override("hover", UiStyle.button_style(Color(0.16, 0.22, 0.30, 0.95), UiStyle.ACCENT))
	b.add_theme_stylebox_override("pressed", UiStyle.button_style(Color(0.20, 0.28, 0.36, 0.95), UiStyle.ACCENT))
	return b


func _make_primary_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", 18)
	b.add_theme_color_override("font_color", Color(1.0, 0.97, 0.90))
	b.add_theme_stylebox_override("normal", UiStyle.button_style(Color(0.34, 0.24, 0.13), Color(0.92, 0.72, 0.38), 2))
	b.add_theme_stylebox_override("hover", UiStyle.button_style(Color(0.46, 0.32, 0.16), Color(1.0, 0.86, 0.52), 2))
	b.add_theme_stylebox_override("focus", UiStyle.button_style(Color(0.46, 0.32, 0.16), Color(1.0, 0.86, 0.52), 2))
	b.add_theme_stylebox_override("pressed", UiStyle.button_style(Color(0.56, 0.38, 0.18), Color(1.0, 0.90, 0.60), 2))
	return b


func _make_choice_button(index: int, text: String) -> Button:
	var b := Button.new()
	b.text = "%d.  %s" % [index + 1, text]
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 15)
	b.add_theme_color_override("font_color", UiStyle.TEXT)
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.94, 0.80))
	b.add_theme_stylebox_override("normal", UiStyle.button_style(Color(0.06, 0.09, 0.14, 0.94), Color(0.62, 0.50, 0.30)))
	b.add_theme_stylebox_override("hover", UiStyle.button_style(Color(0.18, 0.22, 0.28, 0.97), Color(0.96, 0.78, 0.44), 2))
	b.add_theme_stylebox_override("pressed", UiStyle.button_style(Color(0.28, 0.24, 0.18, 0.98), Color(0.98, 0.84, 0.52), 2))
	b.pressed.connect(_choose.bind(index))
	return b


func _set_node(id: String, instant: bool = false) -> void:
	if not _nodes.has(id):
		_finish()
		return
	_node = _nodes[id]
	_current_id = id
	_full_text = String(_node.get("text", ""))
	_shown_chars = 0
	_char_accum = 0.0
	_node_time = 0.0
	_choices_open = false
	_ending_shown = false
	_clear_choices()
	_ending_panel.visible = false
	_speaker_label.text = String(_node.get("speaker", "旁白"))
	_text_label.text = ""
	_continue_label.text = ""
	_chapter_label.text = String(_node.get("chapter", ""))
	var idx: int = _order_index(id)
	_progress_label.text = "第 %d / %d 节" % [idx + 1, _nodes.size()]

	var next_bg: String = String(_node.get("bg", "study"))
	_transition = FADE_TIME if (not instant or _bg_key == "") else 0.0
	if next_bg != _bg_key:
		_bg_key = next_bg
		_atmos.bg_key = next_bg
		_bg.texture = load("res://art/story/story_%s.webp" % next_bg)
	_veil.visible = _transition > 0.0
	_veil.color.a = clampf(_transition / FADE_TIME, 0.0, 1.0)
	var fx: String = String(_node.get("fx", ""))
	_atmos.fx = fx
	if fx == "shake" and not instant:
		_shake_time = 0.55

	_apply_portrait(_portrait_left, String(_node.get("portrait", "")))
	_apply_portrait(_portrait_right, String(_node.get("portrait2", "")))

	var term: String = String(_node.get("term", ""))
	if term != "":
		if not _terms_seen.has(term):
			_terms_seen.append(term)
		_active_term = term
		_term_time = TERM_TIME
		_term_title.text = "原著词条 · " + term
		_term_body.text = StoryData.term_text(term)
		_term_card.visible = true
	_layout()


func _order_index(id: String) -> int:
	var i: int = 0
	for node: Dictionary in StoryData.nodes():
		if String(node["id"]) == id:
			return i
		i += 1
	return 0


func _apply_portrait(rect: TextureRect, key: String) -> void:
	if key == "":
		rect.visible = false
		rect.texture = null
		return
	var tex := load("res://art/sprites/%s.png" % key) as Texture2D
	if tex == null:
		rect.visible = false
		return
	rect.texture = tex
	rect.modulate = Color(1.0, 1.0, 1.0, 1.0)
	rect.visible = true


func _process(delta: float) -> void:
	if _ended:
		return
	_node_time += delta
	# 打字机：点击可立即全显，避免长句等得不耐烦。
	if _shown_chars < _full_text.length():
		_char_accum += delta * TYPE_SPEED
		var count: int = mini(int(_char_accum), _full_text.length())
		if count != _shown_chars:
			_shown_chars = count
			_text_label.text = _full_text.substr(0, count)
		if _shown_chars >= _full_text.length():
			_on_line_complete()
	# 过渡黑幕淡出。
	if _transition > 0.0:
		_transition = maxf(0.0, _transition - delta)
		_veil.visible = true
		_veil.color.a = clampf(_transition / FADE_TIME, 0.0, 1.0)
	else:
		_veil.visible = false
	# 震屏：只抖背景与立绘，不动文字，保证可读性。
	if _shake_time > 0.0:
		_shake_time = maxf(0.0, _shake_time - delta)
		var amp: float = _shake_time * 14.0
		var off := Vector2(sin(_node_time * 71.0) * amp, cos(_node_time * 63.0) * amp * 0.6)
		_bg.offset_left = -18.0 + off.x
		_bg.offset_right = 18.0 + off.x
		_bg.offset_top = -18.0 + off.y
		_bg.offset_bottom = 18.0 + off.y
	else:
		_bg.offset_left = -18.0
		_bg.offset_right = 18.0
		_bg.offset_top = -18.0
		_bg.offset_bottom = 18.0
	# 背景缓慢推近，让静态插画「活」起来。
	var zoom: float = 1.0 + clampf(_node_time / 14.0, 0.0, 1.0) * 0.055
	_bg.scale = Vector2(zoom, zoom)
	# 立绘轻微呼吸与淡入。
	var breathe: float = sin(_node_time * 1.7) * 0.004
	var alpha: float = clampf(_node_time / 0.35, 0.0, 1.0)
	if _portrait_left.visible:
		_portrait_left.modulate.a = alpha
		_portrait_left.scale = Vector2(1.0 + breathe, 1.0 + breathe)
	if _portrait_right.visible:
		_portrait_right.modulate.a = alpha
		_portrait_right.scale = Vector2(1.0 - breathe, 1.0 - breathe)
	# 术语卡自动淡出。
	if _term_card.visible:
		_term_time -= delta
		if _term_time <= 0.0:
			_term_card.visible = false


func _on_line_complete() -> void:
	if _choices_open or _ended:
		return
	var choices: Array = _node.get("choices", [])
	if not choices.is_empty():
		_show_choices(choices)
	elif bool(_node.get("ending", false)):
		_show_ending()
	else:
		var touch: bool = GameOverlay.is_touch_device()
		_continue_label.text = "点击继续 ▲" if touch else "空格 / 点击继续 ▲"


func _show_choices(choices: Array) -> void:
	_choices_open = true
	_continue_label.text = "选择你的行动"
	_clear_choices()
	for i in choices.size():
		var entry: Dictionary = choices[i]
		var b := _make_choice_button(i, String(entry.get("text", "")))
		_choice_box.add_child(b)
		_choice_buttons.append(b)
	_layout()


func _clear_choices() -> void:
	for b: Button in _choice_buttons:
		_choice_box.remove_child(b)
		b.queue_free()
	_choice_buttons.clear()


func _choose(index: int) -> void:
	if not _choices_open or _ended:
		return
	var choices: Array = _node.get("choices", [])
	if index < 0 or index >= choices.size():
		return
	var entry: Dictionary = choices[index]
	var tag: String = String(entry.get("tag", ""))
	if tag != "":
		_tags.append(tag)
	AudioManager.play("click")
	_choices_open = false
	_clear_choices()
	_set_node(String(entry.get("next", "")))


func _show_ending() -> void:
	_continue_label.text = ""
	var lines: Array[String] = [
		"序章抉择　%s" % (" · ".join(_tags) if not _tags.is_empty() else "随队前行"),
		"已收录原著词条　%d 条" % _terms_seen.size(),
		"",
		"自动攻击，专心走位；升级三选一，每位角色三招技能。",
		"生存模式无尽，挑战模式八关递进，地狱模式八位墓主轮番苏醒。",
		"",
		"你就是这支摸金小队的领队。墓门已开，活下去，走出去。",
	]
	_ending_info.text = "\n".join(lines)
	_ending_shown = true
	_ending_panel.visible = true
	_layout()
	_ending_button.grab_focus()
	AudioManager.play("levelup")


func _advance() -> void:
	if _ended or _choices_open or _ending_shown:
		return
	if _shown_chars < _full_text.length():
		_shown_chars = _full_text.length()
		_text_label.text = _full_text
		_on_line_complete()
		return
	AudioManager.play("click")
	_set_node(String(_node.get("next", "")))


## 从标题页「剧情回顾」重看时调用：清掉上一轮的选择与词条记录重头播。
func restart() -> void:
	_tags.clear()
	_terms_seen.clear()
	_active_term = ""
	_ended = false
	_ending_shown = false
	_choices_open = false
	_choice_box.visible = true
	_ending_panel.visible = false
	_term_card.visible = false
	_veil.visible = false
	_transition = 0.0
	_set_node(StoryData.start_id(), true)


func _skip() -> void:
	if _ended:
		return
	_finish()


func _finish() -> void:
	if _ended:
		return
	_ended = true
	AudioManager.play("click")
	finished.emit()


func _toggle_mute() -> void:
	AudioManager.muted = not AudioManager.muted
	AudioManager.play("click")
	_refresh_mute_label()


func _refresh_mute_label() -> void:
	if is_instance_valid(_mute_button):
		_mute_button.text = "取消静音" if AudioManager.muted else "静音"


func _input(event: InputEvent) -> void:
	if not visible:
		return
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if _ended:
		if key.keycode == KEY_SPACE or key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER:
			get_viewport().set_input_as_handled()
			finished.emit()
		return
	if key.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_skip()
	elif _choices_open:
		if key.keycode == KEY_1 or key.keycode == KEY_KP_1:
			get_viewport().set_input_as_handled()
			_choose(0)
		elif key.keycode == KEY_2 or key.keycode == KEY_KP_2:
			get_viewport().set_input_as_handled()
			_choose(1)
		elif key.keycode == KEY_3 or key.keycode == KEY_KP_3:
			get_viewport().set_input_as_handled()
			_choose(2)
	elif _ending_shown:
		if key.keycode == KEY_SPACE or key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER:
			get_viewport().set_input_as_handled()
			_finish()
	elif key.keycode == KEY_SPACE or key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER:
		get_viewport().set_input_as_handled()
		_advance()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or _ended or _choices_open or _ending_shown:
		return
	var mouse := event as InputEventMouseButton
	if mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
		_advance()
		return
	var touch := event as InputEventScreenTouch
	if touch != null and touch.pressed:
		_advance()
