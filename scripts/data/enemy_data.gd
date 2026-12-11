class_name EnemyData
extends Resource
## Stats for one enemy type. Make a new .tres in data/enemies to add an enemy.

@export var id := ""
@export_enum("charger", "shooter", "sniper") var behaviour: String = "charger"
@export var hp := 1.0
@export var radius := 26.0
@export var speed := 150.0
## Chargers: speed of the charge after the wind-up.
@export var charge_speed := 280.0
@export var windup := 0.55
@export var contact_damage := 1.0
@export var xp := 1
@export var color := Color.WHITE
@export var heavy := false
## Shooters: seconds between shots, and every Nth shot is a parryable charged shot.
@export var shot_interval := 1.6
@export var charged_every := 4
## Shooters: aimed (1 shot), spread (3 shots) or ring (a spinning circle of bullets).
@export_enum("aimed", "spread", "ring") var pattern: String = "aimed"
## Splits into this many small chargers when it dies.
@export var split := 0
## Front shield: shots from the bird's side barely hurt it. Hammer, blasts, beams and wells do.
@export var shielded := false
## Shows up only from this bird level.
@export var min_level := 0
