class_name UpgradeData
extends Resource
## One level-up card. Changes a stat in RunState.stats.

@export var id := ""
@export var title := ""
@export_multiline var description := ""
@export var max_level := 3
@export var stat := ""
@export_enum("add", "mul", "heal") var mode: String = "add"
@export var amount := 1.0
## Only offered while the bird is missing hearts.
@export var only_when_hurt := false
