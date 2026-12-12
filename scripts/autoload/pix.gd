extends Node
## Pixel art sprites (ENDESGA 32), drawn at an integer scale with nearest filtering.
## Every sheet is a horizontal strip: [path, frames, frame width, frame height, ms per frame].

const SCALE := 3.0
const SHEETS := {
	"afterburn_fire": ["res://assets/pixel/fx/afterburn_fire.png", 4, 16, 16, 80],
	"beam_cap": ["res://assets/pixel/fx/beam_cap.png", 2, 12, 12, 60],
	"beam_segment": ["res://assets/pixel/fx/beam_segment.png", 2, 8, 12, 60],
	"bullet_enemy": ["res://assets/pixel/fx/bullet_enemy.png", 2, 10, 10, 120],
	"bullet_parryable": ["res://assets/pixel/fx/bullet_parryable.png", 4, 16, 16, 90],
	"bullet_player": ["res://assets/pixel/fx/bullet_player.png", 2, 10, 6, 80],
	"explosion": ["res://assets/pixel/fx/explosion.png", 7, 32, 32, 70],
	"explosion_big": ["res://assets/pixel/fx/explosion_big.png", 7, 64, 64, 80],
	"feather": ["res://assets/pixel/fx/feather.png", 4, 10, 10, 90],
	"gem_gold": ["res://assets/pixel/fx/gem_gold.png", 2, 10, 10, 300],
	"gem_xp": ["res://assets/pixel/fx/gem_xp.png", 2, 10, 10, 300],
	"gravity_well": ["res://assets/pixel/fx/gravity_well.png", 4, 48, 48, 80],
	"hammer_smear": ["res://assets/pixel/fx/hammer_smear.png", 3, 48, 48, 60],
	"hit_spark": ["res://assets/pixel/fx/hit_spark.png", 4, 16, 16, 50],
	"mine": ["res://assets/pixel/fx/mine.png", 2, 12, 12, 250],
	"muzzle_flash": ["res://assets/pixel/fx/muzzle_flash.png", 3, 16, 16, 40],
	"overdrive_aura": ["res://assets/pixel/fx/overdrive_aura.png", 4, 48, 48, 80],
	"parry_flash": ["res://assets/pixel/fx/parry_flash.png", 4, 24, 24, 50],
	"rocket": ["res://assets/pixel/fx/rocket.png", 2, 14, 8, 60],
	"screech": ["res://assets/pixel/fx/screech.png", 3, 32, 32, 70],
	"shield_bubble": ["res://assets/pixel/fx/shield_bubble.png", 2, 48, 48, 200],
	"shockwave": ["res://assets/pixel/fx/shockwave.png", 5, 48, 48, 60],
	"smoke_puff": ["res://assets/pixel/fx/smoke_puff.png", 4, 10, 10, 90],
	"grit_fly": ["res://assets/pixel/birds/grit_fly_sheet.png", 4, 32, 32, 90],
	"grit_idle": ["res://assets/pixel/birds/grit_idle.png", 1, 32, 32, 100],
	"boomer_fly": ["res://assets/pixel/birds/boomer_fly_sheet.png", 4, 32, 32, 90],
	"boomer_idle": ["res://assets/pixel/birds/boomer_idle.png", 1, 32, 32, 100],
	"zip_fly": ["res://assets/pixel/birds/zip_fly_sheet.png", 4, 32, 32, 90],
	"grimbeak_attack": ["res://assets/pixel/enemies/grimbeak_attack.png", 2, 64, 64, 120],
	"grimbeak_enraged_attack": ["res://assets/pixel/enemies/grimbeak_enraged_attack.png", 2, 64, 64, 120],
	"grimbeak_enraged_idle": ["res://assets/pixel/enemies/grimbeak_enraged_idle.png", 2, 64, 64, 200],
	"grimbeak_enraged_lunge": ["res://assets/pixel/enemies/grimbeak_enraged_lunge.png", 1, 64, 64, 100],
	"grimbeak_idle": ["res://assets/pixel/enemies/grimbeak_idle.png", 2, 64, 64, 200],
	"grimbeak_lunge": ["res://assets/pixel/enemies/grimbeak_lunge.png", 1, 64, 64, 100],
	"normie_elite_fly": ["res://assets/pixel/enemies/normie_elite_fly.png", 4, 24, 24, 110],
	"normie_fly": ["res://assets/pixel/enemies/normie_fly.png", 4, 24, 24, 110],
	"shooter_elite_fly": ["res://assets/pixel/enemies/shooter_elite_fly.png", 4, 24, 24, 110],
	"shooter_fly": ["res://assets/pixel/enemies/shooter_fly.png", 4, 24, 24, 110],
	"sniper_elite_fly": ["res://assets/pixel/enemies/sniper_elite_fly.png", 4, 24, 24, 110],
	"sniper_fly": ["res://assets/pixel/enemies/sniper_fly.png", 4, 24, 24, 110],
	"spinner_elite_fly": ["res://assets/pixel/enemies/spinner_elite_fly.png", 3, 28, 28, 70],
	"spinner_fly": ["res://assets/pixel/enemies/spinner_fly.png", 3, 28, 28, 70],
	"splitter_elite_fly": ["res://assets/pixel/enemies/splitter_elite_fly.png", 4, 28, 28, 110],
	"splitter_fly": ["res://assets/pixel/enemies/splitter_fly.png", 4, 28, 28, 110],
	"tank_elite_fly": ["res://assets/pixel/enemies/tank_elite_fly.png", 4, 32, 32, 110],
	"tank_fly": ["res://assets/pixel/enemies/tank_fly.png", 4, 32, 32, 110],
	"warden_elite_fly": ["res://assets/pixel/enemies/warden_elite_fly.png", 4, 32, 32, 110],
	"warden_fly": ["res://assets/pixel/enemies/warden_fly.png", 4, 32, 32, 110],
	"zip_idle": ["res://assets/pixel/birds/zip_idle.png", 1, 32, 32, 100],
}

var _tex := {}


func _ready() -> void:
	for k in SHEETS:
		_tex[k] = load(SHEETS[k][0])


func frames(name: String) -> int:
	return int(SHEETS[name][1])


## Length of one play-through of the animation, in seconds.
func length(name: String) -> float:
	return SHEETS[name][1] * SHEETS[name][4] / 1000.0


## Frame index for a looping animation at time t (seconds).
func loop_frame(name: String, t: float) -> int:
	var s: Array = SHEETS[name]
	return int(t * 1000.0 / s[4]) % int(s[1])


## Draws one frame centred on pos (or on `anchor`, in sprite pixels, when given).
## rot and flip need a transform, so plain upright sprites stay cheap and batch.
func draw(ci: CanvasItem, name: String, pos: Vector2, frame := 0, scale := SCALE, rot := 0.0, mod := Color.WHITE, flip := false, anchor := Vector2(-1, -1)) -> void:
	var s: Array = SHEETS[name]
	var w: float = s[2]
	var h: float = s[3]
	var src := Rect2(w * (frame % int(s[1])), 0, w, h)
	var a := anchor if anchor.x >= 0.0 else Vector2(w, h) / 2.0
	if rot == 0.0 and not flip:
		ci.draw_texture_rect_region(_tex[name], Rect2(pos - a * scale, Vector2(w, h) * scale), src, mod)
		return
	ci.draw_set_transform(pos, rot, Vector2(-scale if flip else scale, scale))
	ci.draw_texture_rect_region(_tex[name], Rect2(-a, Vector2(w, h)), src, mod)
	ci.draw_set_transform(Vector2.ZERO)
