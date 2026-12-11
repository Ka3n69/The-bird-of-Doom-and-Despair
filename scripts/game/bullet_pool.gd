class_name BulletPool
extends Node2D
## Pre-made bullets that get reused, so the browser never stutters creating them.

const SIZE := 400

var bullets: Array[Bullet] = []


func _ready() -> void:
	for i in SIZE:
		var b := Bullet.new()
		add_child(b)
		b.deactivate()
		bullets.append(b)


func fire(pos: Vector2, velocity: Vector2, hostile: bool, radius: float, damage: float, color: Color, pierce := 0, parryable := false) -> Bullet:
	for b in bullets:
		if not b.active:
			b.activate(pos, velocity, hostile, radius, damage, color, pierce, parryable)
			return b
	return null
