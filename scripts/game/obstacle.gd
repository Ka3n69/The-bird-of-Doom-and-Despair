class_name Obstacle
extends Node2D
## Scrolling hazards, timed to the music like a rhythm platformer.
## pillar:  hangs from the ceiling or rises from the floor. Can slide up and down
##          (bob) or be half of a crusher that slams shut on the beat.
## zapper:  electric beam between two nodes, some spinning. "Pulse" beams switch
##          on and off with the beat, so lanes open and close in rhythm.
## saw:     spinning blade, some riding a vertical rail.

const BEAT := 60.0 / 128.0

var kind := "pillar"
## Look override: "coffin" for the Pale Lord's coffins.
var skin := ""
var size := Vector2(80, 400)  # pillar
var from_top := true          # pillar
var length := 280.0           # zapper
var angle := 0.0              # zapper
var spin := 0.0               # zapper / saw
var radius := 46.0            # saw
## Saw on an arm: orbits around the node (orbit_r > 0), or swings like a
## pendulum hanging from it when swing_amp > 0.
var orbit_r := 0.0
var orbit_speed := 0.0
var orbit_phase := 0.0
var swing_amp := 0.0
var swing_up := false
var min_dist := INF           # closest the bird came, for close-call bonuses
var scored := false
var touched := false
var t := 0.0
## Vertical bob: slides around base_y.
var bob_amp := 0.0
var bob_speed := 0.0
var bob_phase := 0.0
var base_y := 0.0
## Crusher: two pillars slam together at crush_center every crush_beats beats,
## squeezing the gap down to crush_min: you have to be dead centre to slip through.
var crush := false
var crush_center := 0.0
var crush_gap := 300.0
var crush_beats := 2
var crush_min := 96.0
## Pulse beam: on for one beat, off for one beat. pulse_odd flips which beats.
var pulse := false
var pulse_odd := false


func half_width() -> float:
	if kind == "pillar":
		return size.x / 2.0
	if kind == "saw":
		return radius + orbit_r
	return length / 2.0


## How far this obstacle can reach sideways from its node, moving parts included.
func reach() -> float:
	match kind:
		"pillar":
			return size.x / 2.0
		"saw":
			if swing_amp > 0.0:
				return absf(orbit_r) * sin(minf(swing_amp, PI / 2.0)) + radius
			return absf(orbit_r) + radius + 10.0
	if spin != 0.0:
		return length / 2.0 + 17.0
	return absf(cos(angle)) * length / 2.0 + 17.0


## Where the saw blade actually is (it can hang off an arm).
func saw_center() -> Vector2:
	if orbit_r <= 0.0:
		return position
	var a := orbit_phase + t * orbit_speed
	if swing_amp > 0.0:
		a = (-PI / 2.0 if swing_up else PI / 2.0) + sin(orbit_phase + t * orbit_speed) * swing_amp
	return position + Vector2.from_angle(a) * orbit_r


func is_on() -> bool:
	return not pulse or (int(t / BEAT) % 2 == 1) != pulse_odd


## 0 = shut, 1 = fully open. Open most of the cycle, slams shut fast, holds, reopens.
func crush_open() -> float:
	var period := BEAT * crush_beats
	var p := fmod(t, period) / period
	if p < 0.6:
		return 1.0
	if p < 0.7:
		return 1.0 - (p - 0.6) / 0.1
	if p < 0.85:
		return 0.0
	return (p - 0.85) / 0.15


func _physics_process(delta: float) -> void:
	position.x -= Arena.SCROLL_SPEED * RunState.speed_mult * delta
	angle += spin * delta
	t += delta
	if bob_amp > 0.0:
		position.y = base_y + sin(t * bob_speed + bob_phase) * bob_amp
	if crush:
		var g := lerpf(crush_min, crush_gap, crush_open())
		var h := (crush_center - Arena.TOP if from_top else Arena.BOTTOM - crush_center) - g / 2.0
		h = maxf(h, 10.0)
		size.y = h
		position.y = Arena.TOP + h / 2.0 if from_top else Arena.BOTTOM - h / 2.0
	if position.x < -400.0:
		queue_free()
	if kind != "pillar" or crush or bob_amp > 0.0:
		queue_redraw()


func _ends() -> Array:
	var off := Vector2.from_angle(angle) * length / 2.0
	return [position - off, position + off]


## Distance from a point to the surface of this obstacle.
func surface_distance(p: Vector2) -> float:
	if kind == "pillar":
		var r := Rect2(position - size / 2.0, size)
		return p.distance_to(Vector2(clamp(p.x, r.position.x, r.end.x), clamp(p.y, r.position.y, r.end.y)))
	if kind == "saw":
		return p.distance_to(saw_center()) - radius
	if not is_on():
		return INF
	var e := _ends()
	return Geometry2D.get_closest_point_to_segment(p, e[0], e[1]).distance_to(p) - 8.0


func _draw() -> void:
	if kind == "pillar":
		# sliding pillars overhang the arena: only draw the part inside it
		var r := Rect2(-size / 2.0, size).intersection(Rect2(-size.x, Arena.TOP - position.y, size.x * 2.0, Arena.BOTTOM - Arena.TOP))
		if r.size.y <= 0.0:
			return
		if skin == "coffin":
			Pix.tile_v(self, "coffin_tile", r)
			return
		# thin tunnel slices: plain wall tiles
		if size.x < 60.0:
			Pix.tile_v(self, "tunnel_wall_tile", r)
			return
		var base := "pillar"
		if crush:
			base = "stomper" if size.x > 85.0 else "crusher"
		elif bob_amp > 0.0:
			base = "pillar_slider"
		var tip_y := size.y / 2.0 if from_top else -size.y / 2.0
		# body tiles grow away from the tip so the cut-off end is the one off screen
		var body := r
		if from_top:
			body = Rect2(r.position.x, r.position.y, r.size.x, maxf(0.0, tip_y - r.position.y))
		else:
			body = Rect2(r.position.x, tip_y, r.size.x, maxf(0.0, r.end.y - tip_y))
		Pix.tile_v(self, base + "_tile", body)
		# spikes on the open end (8px tall art = 24 game px, matching the old spikes)
		var sh := 8.0 * Pix.SCALE
		if from_top:
			Pix.tile_v(self, base + "_spikes_down", Rect2(r.position.x, tip_y, r.size.x, sh))
		else:
			Pix.tile_v(self, base + "_spikes_up", Rect2(r.position.x, tip_y - sh, r.size.x, sh))
		if crush:
			var plate := base + "_face_plate"
			var ph := 4.0 * Pix.SCALE
			var pw: float = Pix.SHEETS[plate][2] * Pix.SCALE * size.x / (Pix.SHEETS[base + "_tile"][2] * Pix.SCALE)
			Pix.tile_v(self, plate, Rect2(-pw / 2.0, tip_y - (ph if from_top else 0.0), pw, ph))
	elif kind == "saw":
		if bob_amp > 0.0:
			# the rail it rides on
			var top := base_y - bob_amp - position.y
			draw_line(Vector2(0, top - radius), Vector2(0, top + bob_amp * 2.0 + radius), Color(1, 1, 1, 0.12), 6.0)
		var c := saw_center() - position
		if orbit_r > 0.0:
			if swing_amp > 0.0:
				Pix.tile_line(self, "chain_link", Vector2.ZERO, c)
			else:
				draw_arc(Vector2.ZERO, orbit_r, 0.0, TAU, 40, Color(1, 1, 1, 0.08), 3.0)
			Pix.draw(self, "saw_hub", Vector2.ZERO)
		# art radius ~15px; scale it to the real hitbox radius
		Pix.draw(self, "saw_blade", c, Pix.loop_frame("saw_blade", t), radius / 15.0, angle)
	else:
		var off := Vector2.from_angle(angle) * length / 2.0
		if pulse and not is_on():
			# off: dashed guide, flickering just before it turns on
			var left := BEAT - fmod(t, BEAT)
			Pix.tile_line(self, "zapper_beam_off", -off, off, 1 if left < 0.15 and int(t * 20.0) % 2 == 0 else 0, Color.WHITE, 2.0)
		else:
			Pix.tile_line(self, "zapper_beam_on", -off, off, Pix.loop_frame("zapper_beam_on", t), Color.WHITE, 2.0)
		for p in [-off, off]:
			Pix.draw(self, "zapper_node", p, Pix.loop_frame("zapper_node", t))
