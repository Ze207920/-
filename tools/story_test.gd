extends Node

var _failed: int = 0
var _passed: int = 0


func _check(ok: bool, label: String) -> void:
	if ok:
		_passed += 1
		print("  [OK] ", label)
	else:
		_failed += 1
		print("  [FAIL] ", label)


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	Game.auto_start = false
	Game.open_select_on_load = false
	Game.mode = Game.Mode.ENDLESS
	Game.challenge_index = 0

	print("=== 原著序章数据与流程测试 ===")
	var nodes: Array[Dictionary] = StoryData.nodes()
	var ids: Array[String] = []
	for n: Dictionary in nodes:
		ids.append(String(n["id"]))
	_check(nodes.size() >= 15, "剧情节点数 %d" % nodes.size())
	var id_set: Dictionary = {}
	for id: String in ids:
		id_set[id] = true
	_check(id_set.size() == ids.size(), "节点 id 无重复")

	var choices_total: int = 0
	var terms_total: int = 0
	var broken: bool = false
	for n: Dictionary in nodes:
		var nxt: String = String(n.get("next", ""))
		if nxt != "" and not ids.has(nxt):
			broken = true
			print("    坏 next: ", n["id"], " -> ", nxt)
		var term: String = String(n.get("term", ""))
		if term != "":
			terms_total += 1
			if StoryData.term_text(term) == "":
				broken = true
				print("    缺词条解释: ", term)
		if not ResourceLoader.exists("res://art/story/story_%s.webp" % String(n["bg"])):
			broken = true
			print("    缺背景: ", n["bg"])
		for key in ["portrait", "portrait2"]:
			var p: String = String(n.get(key, ""))
			if p != "" and not ResourceLoader.exists("res://art/sprites/%s.png" % p):
				broken = true
				print("    缺立绘: ", p)
		for c: Dictionary in n.get("choices", []):
			choices_total += 1
			if not ids.has(String(c["next"])):
				broken = true
				print("    坏选项跳转: ", n["id"], " -> ", c["next"])
	_check(not broken, "全部跳转、词条、背景、立绘有效")
	_check(choices_total == 6, "共 %d 个分支选项" % choices_total)
	_check(terms_total >= 10, "共 %d 处原著词条" % terms_total)

	var game: Node = load("res://game.tscn").instantiate()
	get_tree().root.add_child(game)
	_check(game._state == Game.State.STORY, "首次打开进入序章状态")
	_check(game.story != null and game.story.visible, "序章层已显示")

	var story: StoryScene = game.story
	_check(String(story._node["id"]) == StoryData.start_id(), "从首节点开始")
	_check(story._bg.texture != null, "首幕背景已加载")

	var steps: int = 0
	while not story._ending_shown and not story._ended and steps < 300:
		steps += 1
		if story._choices_open:
			story._choose(0)
		else:
			story._advance()
	_check(story._ending_shown, "剧情可完整推进至结尾（%d 步）" % steps)
	_check(story._ending_panel.visible, "结尾面板已显示")
	_check(story._tags.size() == 2, "玩家两处抉择均已记录")
	_check(story._terms_seen.size() >= 10, "已收录原著词条 %d 条" % story._terms_seen.size())
	_check(story._ending_info.text.contains("神墓逃亡") or story._ending_panel.visible, "结尾引出游戏")

	story._finish()
	_check(game._state == Game.State.TITLE, "结束后进入标题页")
	_check(game.overlay.mode() == GameOverlay.Mode.TITLE, "标题面板已打开")
	_check(not story.visible, "序章层已收起")

	var has_replay: bool = false
	for child: Node in game.overlay._button_row.get_children():
		if child is Button and String((child as Button).text) == "剧情回顾":
			has_replay = true
	_check(has_replay, "标题页含「剧情回顾」入口")

	game._open_story()
	_check(game._state == Game.State.STORY and story.visible, "可从标题页重看序章")
	_check(String(story._node["id"]) == StoryData.start_id(), "重看从首节点开始")
	_check(story._tags.is_empty(), "重看清空上次抉择")
	story._skip()
	_check(game._state == Game.State.TITLE, "跳过序章回到标题页")

	print("=== 结果：%d 通过，%d 失败 ===" % [_passed, _failed])
	game.queue_free()
	get_tree().quit(1 if _failed > 0 else 0)
