class_name Bullet
extends RefCounted
## One bullet as plain data. BulletPool moves and draws every bullet in a single
## node, which is far cheaper in the browser than one node per bullet.

var active := false
var position := Vector2.ZERO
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


func deactivate() -> void:
	active = false


## Kept so older call sites still work; drawing happens in BulletPool.
func queue_redraw() -> void:
	pass
