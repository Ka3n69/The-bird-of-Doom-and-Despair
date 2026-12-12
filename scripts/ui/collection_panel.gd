class_name CollectionPanel
extends Control
## Everything you've found so far: evolutions (??? until discovered), skins, records.

var _body: RichTextLabel


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.03, 0.06, 0.98)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var title := Label.new()
	title.text = "COLLECTION"
	title.add_theme_font_size_override("font_size", Pix.fs(56))
	title.add_theme_color_override("font_color", Color("f9e2af"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 110)
	title.size = Vector2(Arena.W, 70)
	add_child(title)
	# long list: drag to scroll
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(60, 200)
	scroll.size = Vector2(Arena.W - 120, 850)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_body = RichTextLabel.new()
	_body.bbcode_enabled = true
	_body.fit_content = true
	_body.scroll_active = false
	_body.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_body.custom_minimum_size = Vector2(Arena.W - 140, 0)
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_theme_font_size_override("normal_font_size", Pix.fs(25))
	_body.add_theme_constant_override("line_spacing", 4)
	scroll.add_child(_body)
	var close := Button.new()
	close.text = "BACK"
	close.position = Vector2(160, 1080)
	close.size = Vector2(Arena.W - 320, 110)
	close.add_theme_font_size_override("font_size", Pix.fs(44))
	var st := StyleBoxFlat.new()
	st.bg_color = Color("1e1e2e")
	st.border_color = Color("f9e2af")
	st.set_border_width_all(4)
	st.set_corner_radius_all(20)
	for k in ["normal", "hover", "pressed"]:
		close.add_theme_stylebox_override(k, st)
	close.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	close.pressed.connect(func(): visible = false)
	add_child(close)


func open() -> void:
	var lines: Array[String] = []
	var have_items := Meta.UNLOCKS.keys().filter(func(id): return Meta.items.has(id)).size()
	lines.append("UNLOCKED ITEMS  %d / %d" % [have_items, Meta.UNLOCKS.size()])
	for id in Meta.UNLOCKS:
		var it := Catalog.upgrade(id)
		var nm: String = it.title if it else id
		if Meta.items.has(id):
			lines.append("  %s %s" % [Pix.icon_bb(id), nm])
		else:
			var key: String = Meta.UNLOCKS[id][1]
			var need := int(Meta.UNLOCKS[id][2])
			var prog := mini(Meta.progress_value(key), need)
			lines.append("  %s LOCKED %s: %s  (%d/%d)" % [Pix.icon_bb(id, 40, true), nm, Meta.UNLOCKS[id][0], prog, need])
	lines.append("")
	# every power-up with its icon (locked ones dimmed)
	lines.append("ALL POWER-UPS")
	for u in Catalog.UPGRADES:
		if u.is_evolution():
			continue
		var locked: bool = Meta.UNLOCKS.has(u.id) and not Meta.items.has(u.id)
		lines.append("  %s %s: %s" % [Pix.icon_bb(u.id, 40, locked), u.title, u.description])
	lines.append("")
	var evos: Array = Catalog.UPGRADES.filter(func(u): return u.is_evolution())
	var found := evos.filter(func(u): return Meta.discovered.has(u.id)).size()
	lines.append("EVOLUTIONS  %d / %d" % [found, evos.size()])
	for u in evos:
		if Meta.discovered.has(u.id):
			lines.append("  %s %s: %s" % [Pix.icon_bb(u.id), u.title, u.description])
		else:
			# locked recipe: show the ingredients so players know what to chase
			var parts: Array = []
			for r in u.requires:
				var ru := Catalog.upgrade(r)
				parts.append(ru.title if ru else r)
			lines.append("  %s ???  = max %s" % [Pix.icon_bb(u.id, 40, true), " + ".join(parts)])
	lines.append("")
	var total := 0
	var have := 0
	for b in Meta.BIRDS:
		var skins: Array = Meta.SKINS.get(b["id"], [])
		for i in skins.size():
			total += 1
			if Meta.is_unlocked(b["id"]) and Meta.skin_unlocked(b["id"], i):
				have += 1
	lines.append("SKINS  %d / %d   (clear stages with each bird)" % [have, total])
	lines.append("")
	lines.append("RECORDS")
	lines.append("  Wins (final boss beaten): %d" % Meta.wins)
	lines.append("  Maps unlocked: %d / %d" % [Meta.maps_unlocked + 1, Maps.count()])
	lines.append("  Best endless HEAT: %d" % Meta.best_heat)
	lines.append("  Best score: %d" % Meta.best_score)
	lines.append("  Bosses beaten: %d" % Meta.bosses_beaten)
	lines.append("  Missions done: %d" % Meta.missions_done)
	lines.append("  Today's daily best: %d" % (Meta.daily_best if Meta.daily_day == Meta.today() else 0))
	_body.text = "\n".join(lines)
	visible = true
