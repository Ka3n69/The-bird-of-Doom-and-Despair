class_name Fx
extends Node2D
## Cheap particles and rings, all drawn by one node.

var parts: Array = []  # [pos, vel, age, life, color, size]
var rings: Array = []  # [pos, radius, age, life, color]
var anims: Array = []  # [name, pos, age, scale, rot] pixel sprite animations, played once


## Plays a pixel sprite animation once at pos.
func anim(name: String, pos: Vector2, scale := Pix.SCALE, rot := 0.0) -> void:
	if anims.size() >= (14 if Juice.low_fx else 40):
		return
	anims.append([name, pos, 0.0, scale, rot])


const MAX_PARTS := 350


func burst(pos: Vector2, color: Color, count: int, speed := 300.0) -> void:
	# past the cap, bursts get thinner instead of piling up
	var cap := MAX_PARTS / 3 if Juice.low_fx else MAX_PARTS
	if Juice.low_fx:
		count = maxi(1, count / 3)
	if parts.size() > cap:
		count = mini(count, 2)
	if parts.size() > cap * 2:
		return
	for i in count:
		var v := Vector2.from_angle(randf() * TAU) * randf_range(speed * 0.3, speed)
		parts.append([pos, v, 0.0, randf_range(0.25, 0.55), color, randf_range(3.0, 6.0)])


func ring(pos: Vector2, radius: float, color: Color) -> void:
	if rings.size() > (8 if Juice.low_fx else 30):
		return
	rings.append([pos, radius, 0.0, 0.3, color])


func _process(delta: float) -> void:
	for i in range(parts.size() - 1, -1, -1):
		var p: Array = parts[i]
		p[2] += delta
		if p[2] >= p[3]:
			parts.remove_at(i)
			continue
		p[0] += p[1] * delta
		p[1] *= pow(0.02, delta)
	for i in range(anims.size() - 1, -1, -1):
		anims[i][2] += delta
		if anims[i][2] >= Pix.length(anims[i][0]):
			anims.remove_at(i)
	for i in range(rings.size() - 1, -1, -1):
		rings[i][2] += delta
		if rings[i][2] >= rings[i][3]:
			rings.remove_at(i)
	queue_redraw()


func _draw() -> void:
	for a in anims:
		var fr := int(a[2] / Pix.length(a[0]) * Pix.frames(a[0]))
		Pix.draw(self, a[0], a[1], fr, a[3], a[4])
	for p in parts:
		var t: float = 1.0 - p[2] / p[3]
		var s: float = p[5] * t
		draw_rect(Rect2(p[0] - Vector2(s, s), Vector2(s, s) * 2.0), Color(p[4], t))
	for r in rings:
		var t: float = r[2] / r[3]
		draw_arc(r[0], r[1] * (0.4 + 0.6 * t), 0.0, TAU, 28, Color(r[4], 1.0 - t), 6.0 * (1.0 - t) + 1.0)
