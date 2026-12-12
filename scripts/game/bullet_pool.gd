class_name BulletPool
extends Node2D
## Pre-made bullets that get reused. All live bullets are moved and drawn here
## in one pass: no per-bullet nodes, so hundreds of bullets stay smooth on phones.

const SIZE := 700

## Live bullets only. Others may be inactive until the next compaction, so check b.active.
var bullets: Array[Bullet] = []
var _free: Array[Bullet] = []
## One soft white circle texture: every bullet is a tinted quad, which the
## renderer batches into a few draw calls instead of hundreds of polygons.
var _dot: ImageTexture


func _ready() -> void:
	for i in SIZE:
		_free.append(Bullet.new())
	var n := 32
	var img := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var d := Vector2(x + 0.5 - n / 2.0, y + 0.5 - n / 2.0).length() / (n / 2.0)
			img.set_pixel(x, y, Color(1, 1, 1, clampf((1.0 - d) * 8.0, 0.0, 1.0)))
	_dot = ImageTexture.create_from_image(img)


## Most enemy bullets allowed at once. Past this, enemies hold fire, so the
## screen never fills with an undodgeable wall. Parryable shots always get through.
var hostile_count := 0


func hostile_cap() -> int:
	return mini(60 + 2 * RunState.level, 110) + 10 * RunState.heat


func fire(pos: Vector2, velocity: Vector2, hostile: bool, radius: float, damage: float, color: Color, pierce := 0, parryable := false) -> Bullet:
	if _free.is_empty():
		return null
	if hostile and not parryable and hostile_count >= hostile_cap():
		return null
	if hostile:
		hostile_count += 1
	var b: Bullet = _free.pop_back()
	b.activate(pos, velocity, hostile, radius, damage, color, pierce, parryable)
	bullets.append(b)
	return b


func _physics_process(delta: float) -> void:
	var keep: Array[Bullet] = []
	hostile_count = 0
	for b in bullets:
		if b.active:
			b.position += b.vel * delta
			b.life -= delta
			var p := b.position
			if b.life <= 0.0 or p.x < -80 or p.x > Arena.W + 80 or p.y < -80 or p.y > Arena.H + 80:
				b.active = false
		if b.active:
			keep.append(b)
			if b.hostile:
				hostile_count += 1
		else:
			_free.append(b)
	bullets = keep
	queue_redraw()


var _t := 0.0


func _process(delta: float) -> void:
	_t += delta


## Pixel sprites at 2x so their size matches the collision radius (10px art = 20px).
func _draw() -> void:
	var fe := Pix.loop_frame("bullet_enemy", _t)
	var fp := Pix.loop_frame("bullet_player", _t)
	var fpar := Pix.loop_frame("bullet_parryable", _t)
	for b in bullets:
		if not b.active:
			continue
		if b.launched:
			draw_line(b.position - b.vel.normalized() * b.radius * 5.0, b.position, Color(b.color, 0.45), b.radius * 1.4)
		if b.parryable:
			Pix.draw(self, "bullet_parryable", b.position, fpar, 2.0 * b.radius / 16.0 * 1.1)
		elif b.hostile:
			Pix.draw(self, "bullet_enemy", b.position, fe, maxf(2.0, round(b.radius / 3.0)))
		else:
			Pix.draw(self, "bullet_player", b.position, fp, 2.0)
