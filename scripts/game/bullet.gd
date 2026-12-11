class_name Bullet
extends Node2D
## A pooled bullet. Never freed: BulletPool turns it on and off.

var active := false
var vel := Vector2.ZERO
var radius := 8.0
var damage := 1.0
var pierce := 0
var hostile := false
var parryable := false
var launched := false
var color := Color.WHITE
var life := 0.0
var hit_ids := {}
var grazed := false
## What fired it: blaster, launch (hit by the hammer) or parry.
var source := "blaster"


func activate(pos: Vector2, velocity: Vector2, is_hostile: bool, r: float, dmg: float, c: Color, pierce_count := 0, can_parry := false) -> void:
	active = true
	visible = true
	set_physics_process(true)
	position = pos
	vel = velocity
	hostile = is_hostile
	radius = r
	damage = dmg
	color = c
	pierce = pierce_count
	parryable = can_parry
	launched = false
	life = 6.0
	hit_ids.clear()
	grazed = false
	source = "blaster"
	queue_redraw()


func deactivate() -> void:
	active = false
	visible = false
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	position += vel * delta
	life -= delta
	if life <= 0.0 or position.x < -80 or position.x > Arena.W + 80 or position.y < -80 or position.y > Arena.H + 80:
		deactivate()


func _draw() -> void:
	if launched:
		draw_line(-vel.normalized() * radius * 5.0, Vector2.ZERO, Color(color, 0.45), radius * 1.4)
	draw_circle(Vector2.ZERO, radius, color)
	if parryable:
		draw_arc(Vector2.ZERO, radius + 6.0, 0.0, TAU, 28, Color.WHITE, 3.0)
