class_name TitleMenu
extends Control
## Bird select on the title screen: flip through birds, unlock them with
## feathers, buy each bird's own upgrades, then FLY.

var main: Node
var index := 0
var preview: Bird
var _name: Label
var _tagline: Label
var _stats: Label
var _feathers: Label
var _fly: Button
var _daily: Button
var _collection: CollectionPanel
var _unlock: Button
var _test_maps: Button
var _rows: Array = []  # [label, pips label, button, track]
var _doom_l: Label
var _map_l: Label
var _map_btns: Array = []
var _doom_info: Label
var _doom_btns: Array = []
var t := 0.0
var _card := Look.box(Color.TRANSPARENT, Look.CARD, 28, 0)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	index = max(0, Meta.bird_index(Meta.selected))

	preview = Bird.new()
	preview.main = main
	preview.preview = true
	preview.set_physics_process(false)
	preview.position = Vector2(Arena.W / 2.0, 470)
	preview.scale = Vector2(1.8, 1.8)
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(preview)

	_feathers = _label(Vector2(0, 30), Vector2(Arena.W - 30, 50), 30, Color("f9e2af"), HORIZONTAL_ALIGNMENT_RIGHT)
	_name = _label(Vector2(0, 560), Vector2(Arena.W, 70), 58, Color.WHITE)
	_tagline = _label(Vector2(70, 630), Vector2(Arena.W - 140, 80), 26, Color.WHITE)
	_tagline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_stats = _label(Vector2(0, 710), Vector2(Arena.W, 40), 26, Color("f38ba8"))

	var left := _button("<", Vector2(30, 410), Vector2(110, 120), Color("cba6f7"), 60)
	left.pressed.connect(func(): _flip(-1))
	var right := _button(">", Vector2(Arena.W - 140, 410), Vector2(110, 120), Color("cba6f7"), 60)
	right.pressed.connect(func(): _flip(1))

	for i in Meta.TRACKS.size():
		var tr: Dictionary = Meta.TRACKS[i]
		var y := 762.0 + i * 82.0
		var l := _label(Vector2(60, y), Vector2(330, 40), 28, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
		var info := _label(Vector2(60, y + 36), Vector2(380, 30), 19, Color("e0d8ff"), HORIZONTAL_ALIGNMENT_LEFT)
		info.text = tr["info"]
		var b := _button("", Vector2(Arena.W - 250, y), Vector2(190, 70), Color("f9e2af"), 26)
		b.pressed.connect(func(): _buy(tr["id"]))
		_rows.append([l, info, b, tr])

	# map picker: maps unlock one at a time by beating the previous map's final boss
	var ml := _button("<", Vector2(110, 350), Vector2(70, 46), Color("89b4fa"), 26)
	ml.pressed.connect(func(): _map(-1))
	var mr := _button(">", Vector2(Arena.W - 180, 350), Vector2(70, 46), Color("89b4fa"), 26)
	mr.pressed.connect(func(): _map(1))
	_map_btns = [ml, mr]
	_map_l = _label(Vector2(180, 350), Vector2(Arena.W - 360, 46), 26, Color("89b4fa"))
	# DOOM picker (like Balatro stakes): unlocked one at a time by winning
	var dl := _button("<", Vector2(40, 1010), Vector2(80, 72), Color("f38ba8"), 36)
	dl.pressed.connect(func(): _doom(-1))
	var dr := _button(">", Vector2(Arena.W - 120, 1010), Vector2(80, 72), Color("f38ba8"), 36)
	dr.pressed.connect(func(): _doom(1))
	_doom_btns = [dl, dr]
	_doom_l = _label(Vector2(120, 1008), Vector2(Arena.W - 240, 40), 28, Color("f38ba8"))
	_doom_info = _label(Vector2(120, 1046), Vector2(Arena.W - 240, 40), 18, Color.WHITE)
	_doom_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_unlock = _button("", Vector2(110, 800), Vector2(Arena.W - 220, 130), Color("f9e2af"), 36)
	_unlock.pressed.connect(_do_unlock)
	_fly = _button("FLY", Vector2(40, 1095), Vector2(380, 130), Color("a6e3a1"), 56)
	_fly.pressed.connect(func(): Meta.daily = false; main._start_run())
	_daily = _button("", Vector2(440, 1095), Vector2(240, 130), Color("89b4fa"), 26)
	_daily.pressed.connect(func(): main.start_daily())
	# tap the bird to cycle its skins
	var skin_btn := Button.new()
	skin_btn.flat = true
	skin_btn.position = Vector2(170, 380)
	skin_btn.size = Vector2(380, 180)
	skin_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	skin_btn.pressed.connect(_next_skin)
	add_child(skin_btn)
	var coll := _button("COLLECTION", Vector2(20, 26), Vector2(200, 56), Color("cba6f7"), 22)
	coll.pressed.connect(func(): _collection.open())
	var how := _button("HOW TO PLAY", Vector2(230, 26), Vector2(200, 56), Color("f9a826"), 22)
	how.pressed.connect(func(): Meta.daily = false; main._start_run(true))
	# TEMP playtest helper: remove before release
	_test_maps = _button("TEST: UNLOCK MAPS", Vector2(440, 26), Vector2(260, 56), Color("f38ba8"), 20)
	_test_maps.pressed.connect(_unlock_all_maps)
	# own layer so it covers the whole title screen, HUD text included
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	_collection = CollectionPanel.new()
	layer.add_child(_collection)
	if "--collection" in OS.get_cmdline_user_args():
		_collection.open.call_deferred()
	_refresh()


func _label(pos: Vector2, size: Vector2, font_size: int, color: Color, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = size
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", Pix.fs(font_size))
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Look.INK)
	add_child(l)
	return l


func _button(text: String, pos: Vector2, size: Vector2, border: Color, font_size: int) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = size
	b.add_theme_font_size_override("font_size", Pix.fs(font_size))
	var st := Look.box(border)
	var pressed := st.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(border, 0.35)
	var off := st.duplicate() as StyleBoxFlat
	off.border_color = Color(border, 0.25)
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", st)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", off)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	add_child(b)
	return b


func _flip(dir: int) -> void:
	index = wrapi(index + dir, 0, Meta.BIRDS.size())
	var b: Dictionary = Meta.BIRDS[index]
	if Meta.is_unlocked(b["id"]):
		Meta.selected = b["id"]
		Meta.save_game()
	Sfx.play("pickup", -6.0, 0.0, 1.2 + 0.1 * index)
	_refresh()


func _map(dir: int) -> void:
	var m := clampi(Meta.map + dir, 0, Maps.count() - 1)
	if m == Meta.map:
		Sfx.play("block", -8.0)
		return
	Meta.map = m
	Meta.save_game()
	Sfx.play("pickup", -6.0, 0.0, 0.8 + 0.15 * m)
	_refresh()


func _unlock_all_maps() -> void:
	Meta.maps_unlocked = Maps.count() - 1
	Meta.save_game()
	Sfx.play("pickup", -4.0, 0.0, 1.4)
	_refresh()


func _doom(dir: int) -> void:
	var d := clampi(Meta.doom + dir, 0, Meta.doom_unlocked)
	if d == Meta.doom:
		Sfx.play("block", -8.0)
		return
	Meta.doom = d
	Meta.save_game()
	Sfx.play("rankup" if dir > 0 else "pickup", -6.0, 0.0, 0.6 + 0.08 * d)
	if dir > 0:
		Juice.flash(Color("f38ba8"), 0.12)
	_refresh()


func _next_skin() -> void:
	var b: Dictionary = Meta.BIRDS[index]
	var skins: Array = Meta.SKINS.get(b["id"], [])
	if skins.is_empty() or not Meta.is_unlocked(b["id"]):
		return
	var i: int = (Meta.skin.get(b["id"], 0) + 1) % skins.size()
	Meta.skin[b["id"]] = i
	Meta.save_game()
	Sfx.play("pickup", -4.0, 0.0, 1.0 + 0.2 * i)
	_refresh()


func _buy(track_id: String) -> void:
	var b: Dictionary = Meta.BIRDS[index]
	if Meta.buy_track(b["id"], track_id):
		Sfx.play("powerup", -2.0)
		Juice.flash(Color("f9e2af"), 0.12)
	else:
		Sfx.play("block", -8.0)
	_refresh()


func _do_unlock() -> void:
	var b: Dictionary = Meta.BIRDS[index]
	if Meta.unlock(b["id"]):
		Sfx.play("rankup", 0.0, 0.0, 1.2)
		Juice.flash(b["body"], 0.3)
	else:
		Sfx.play("block", -8.0)
	_refresh()


func _refresh() -> void:
	var b: Dictionary = Meta.BIRDS[index]
	var mp: Dictionary = Maps.LIST[Meta.map]
	var map_open := Meta.map <= Meta.maps_unlocked
	_test_maps.visible = Meta.maps_unlocked < Maps.count() - 1
	_map_l.text = mp["name"] if map_open else "LOCKED: beat %s" % Maps.LIST[Meta.map - 1]["name"]
	_map_l.add_theme_color_override("font_color", mp["accent"] if map_open else Color(1, 1, 1, 0.45))
	(_map_btns[0] as Button).disabled = Meta.map <= 0
	(_map_btns[1] as Button).disabled = Meta.map >= Maps.count() - 1
	var owned := Meta.is_unlocked(b["id"])
	var look := Meta.look(b["id"])
	var si: int = Meta.skin.get(b["id"], 0)
	var skins: Array = Meta.SKINS.get(b["id"], [])
	var skin_ok := si == 0 or Meta.skin_unlocked(b["id"], si)
	if skins.size() > si:
		look["body"] = skins[si]["body"]
		look["wing"] = skins[si]["wing"]
	preview.apply_look(look)
	preview.modulate = Color.WHITE if owned and skin_ok else Color(0.25, 0.25, 0.3)
	_feathers.text = "%d FEATHERS" % Meta.feathers
	_name.text = b["name"]
	_name.add_theme_color_override("font_color", b["body"])
	_tagline.text = b["tagline"]
	_stats.text = "%d HEARTS   ·   BIRD %d OF %d" % [int(b["hearts"]), index + 1, Meta.BIRDS.size()]
	if owned and skins.size() > 1:
		var sk: Dictionary = skins[si]
		if skin_ok:
			_stats.text = "%d HEARTS  ·  SKIN: %s (tap bird)" % [int(b["hearts"]), sk["name"]]
		else:
			_stats.text = "%s SKIN LOCKED: clear %d stage%s with %s" % [sk["name"].to_upper(), sk["stages"], "" if sk["stages"] == 1 else "s", b["name"]]
	for row in _rows:
		var tr: Dictionary = row[3]
		var lv := Meta.track_level(b["id"], tr["id"])
		var cost := Meta.track_cost(b["id"], tr["id"])
		(row[0] as Label).text = "%s  %d/%d" % [tr["name"], lv, Meta.TRACK_COSTS.size()]
		var btn: Button = row[2]
		btn.text = "MAX" if cost < 0 else "BUY %d" % cost
		btn.disabled = cost < 0 or cost > Meta.feathers
		for n in row.slice(0, 3):
			n.visible = owned
	_unlock.visible = not owned
	_unlock.text = "UNLOCK  ·  %d FEATHERS" % b["cost"]
	_unlock.disabled = Meta.feathers < int(b["cost"])
	_fly.disabled = not owned or not map_open
	_fly.text = "FLY" if owned and map_open else "LOCKED"
	if Meta.doom_unlocked == 0:
		_doom_l.text = "DOOM LEVELS"
		_doom_info.text = "Beat a final boss to unlock DOOM 1"
	elif Meta.doom == 0:
		_doom_l.text = "DOOM 0  ·  normal"
		_doom_info.text = "Up to DOOM %d  ·  +25%% feathers each" % Meta.doom_unlocked
	else:
		var dd: Array = RunState.DOOMS[Meta.doom - 1]
		_doom_l.text = "DOOM %d  ·  x%.2f FEATHERS" % [Meta.doom, Meta.doom_reward(Meta.doom)]
		_doom_info.text = "+ %s" % dd[1]
	for db in _doom_btns:
		db.visible = Meta.doom_unlocked > 0
		db.disabled = false
	(_doom_btns[0] as Button).disabled = Meta.doom <= 0
	(_doom_btns[1] as Button).disabled = Meta.doom >= Meta.doom_unlocked
	var played := Meta.daily_day == Meta.today()
	_daily.text = "DAILY RUN\nbest %d" % Meta.daily_best if played else "DAILY RUN\n+%d first try" % Meta.DAILY_BONUS


func _draw() -> void:
	draw_style_box(_card, Rect2(20, 560, Arena.W - 40, 520))


func _process(delta: float) -> void:
	t += delta
	visible = main.mode == "title"
	preview.position.y = 470 + sin(t * 2.5) * 10.0
