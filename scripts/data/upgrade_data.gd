class_name UpgradeData
extends Resource
## One level-up pick. Changes a stat in RunState.stats.
## Weapons are stats too (rockets, well, beam): 0 means you don't have it yet.
## Evolutions list the upgrades that must be maxed first in `requires`.

@export var id := ""
@export var title := ""
@export_multiline var description := ""
@export var max_level := 3
@export var stat := ""
@export_enum("add", "mul", "heal") var mode: String = "add"
@export var amount := 1.0
## Only offered while the bird is missing hearts.
@export var only_when_hurt := false
## Evolution: offered once every upgrade listed here is at max level.
@export var requires: PackedStringArray = PackedStringArray()
## Extra stats added on top (used by evolutions).
@export var extra: Dictionary = {}


func is_evolution() -> bool:
	return not requires.is_empty()


## Takes an inventory slot: everything except evolutions (they replace their
## ingredients' slots), heals and the stack-forever picks.
func takes_slot() -> bool:
	return not is_evolution() and mode != "heal" and not id.begins_with("infinite_")


func is_weapon() -> bool:
	return stat in ["rockets", "well", "beam", "shield", "bouncer", "ring", "lightning", "mines", "screech"]
