extends Node
## All sprites. Sizes are in art units, drawn at SCALE game pixels each. The sheets
## are drawn by tools/cartoon and hold several texels per unit.
## Every sheet is a horizontal strip: [path, frames, frame width, frame height, ms per frame].

const SCALE := 3.0
const SHEETS := {
	"afterburn_fire": ["res://assets/cartoon/afterburn_fire.png", 4, 16, 16, 80],
	"beam_cap": ["res://assets/cartoon/beam_cap.png", 2, 12, 12, 60],
	"beam_segment": ["res://assets/cartoon/beam_segment.png", 2, 8, 12, 60],
	"bullet_enemy": ["res://assets/cartoon/bullet_enemy.png", 2, 10, 10, 120],
	"bullet_parryable": ["res://assets/cartoon/bullet_parryable.png", 4, 16, 16, 90],
	"bullet_player": ["res://assets/cartoon/bullet_player.png", 2, 10, 6, 80],
	"explosion": ["res://assets/cartoon/explosion.png", 7, 32, 32, 70],
	"explosion_big": ["res://assets/cartoon/explosion_big.png", 7, 64, 64, 80],
	"feather": ["res://assets/cartoon/feather.png", 4, 10, 10, 90],
	"gem_gold": ["res://assets/cartoon/gem_gold.png", 2, 10, 10, 300],
	"gem_xp": ["res://assets/cartoon/gem_xp.png", 2, 10, 10, 300],
	"gravity_well": ["res://assets/cartoon/gravity_well.png", 4, 48, 48, 80],
	"hammer_smear": ["res://assets/cartoon/hammer_smear.png", 3, 48, 48, 60],
	"hit_spark": ["res://assets/cartoon/hit_spark.png", 4, 16, 16, 50],
	"mine": ["res://assets/cartoon/mine.png", 2, 12, 12, 250],
	"muzzle_flash": ["res://assets/cartoon/muzzle_flash.png", 3, 16, 16, 40],
	"overdrive_aura": ["res://assets/cartoon/overdrive_aura.png", 4, 48, 48, 80],
	"parry_flash": ["res://assets/cartoon/parry_flash.png", 4, 24, 24, 50],
	"rocket": ["res://assets/cartoon/rocket.png", 2, 14, 8, 60],
	"screech": ["res://assets/cartoon/screech.png", 3, 32, 32, 70],
	"shield_bubble": ["res://assets/cartoon/shield_bubble.png", 2, 48, 48, 200],
	"shockwave": ["res://assets/cartoon/shockwave.png", 5, 48, 48, 60],
	"smoke_puff": ["res://assets/cartoon/smoke_puff.png", 4, 10, 10, 90],
	"grit_fly": ["res://assets/cartoon/grit_fly.png", 4, 32, 32, 90],
	"grit_idle": ["res://assets/cartoon/grit_idle.png", 1, 32, 32, 100],
	"boomer_fly": ["res://assets/cartoon/boomer_fly.png", 4, 32, 32, 90],
	"boomer_idle": ["res://assets/cartoon/boomer_idle.png", 1, 32, 32, 100],
	"zip_fly": ["res://assets/cartoon/zip_fly.png", 4, 32, 32, 90],
	"grimbeak_attack": ["res://assets/cartoon/grimbeak_attack.png", 2, 64, 64, 120],
	"grimbeak_enraged_attack": ["res://assets/cartoon/grimbeak_enraged_attack.png", 2, 64, 64, 120],
	"grimbeak_enraged_idle": ["res://assets/cartoon/grimbeak_enraged_idle.png", 2, 64, 64, 200],
	"grimbeak_enraged_lunge": ["res://assets/cartoon/grimbeak_enraged_lunge.png", 1, 64, 64, 100],
	"grimbeak_idle": ["res://assets/cartoon/grimbeak_idle.png", 2, 64, 64, 200],
	"grimbeak_lunge": ["res://assets/cartoon/grimbeak_lunge.png", 1, 64, 64, 100],
	"normie_elite_fly": ["res://assets/cartoon/normie_elite_fly.png", 4, 24, 24, 110],
	"normie_fly": ["res://assets/cartoon/normie_fly.png", 4, 24, 24, 110],
	"shooter_elite_fly": ["res://assets/cartoon/shooter_elite_fly.png", 4, 24, 24, 110],
	"shooter_fly": ["res://assets/cartoon/shooter_fly.png", 4, 24, 24, 110],
	"sniper_elite_fly": ["res://assets/cartoon/sniper_elite_fly.png", 4, 24, 24, 110],
	"sniper_fly": ["res://assets/cartoon/sniper_fly.png", 4, 24, 24, 110],
	"spinner_elite_fly": ["res://assets/cartoon/spinner_elite_fly.png", 3, 28, 28, 70],
	"spinner_fly": ["res://assets/cartoon/spinner_fly.png", 3, 28, 28, 70],
	"splitter_elite_fly": ["res://assets/cartoon/splitter_elite_fly.png", 4, 28, 28, 110],
	"splitter_fly": ["res://assets/cartoon/splitter_fly.png", 4, 28, 28, 110],
	"tank_elite_fly": ["res://assets/cartoon/tank_elite_fly.png", 4, 32, 32, 110],
	"tank_fly": ["res://assets/cartoon/tank_fly.png", 4, 32, 32, 110],
	"warden_elite_fly": ["res://assets/cartoon/warden_elite_fly.png", 4, 32, 32, 110],
	"warden_fly": ["res://assets/cartoon/warden_fly.png", 4, 32, 32, 110],
	"chain_link": ["res://assets/cartoon/chain_link.png", 1, 6, 6, 100],
	"crusher_face_plate": ["res://assets/cartoon/crusher_face_plate.png", 1, 28, 4, 100],
	"crusher_spikes_down": ["res://assets/cartoon/crusher_spikes_down.png", 1, 24, 8, 100],
	"crusher_spikes_up": ["res://assets/cartoon/crusher_spikes_up.png", 1, 24, 8, 100],
	"crusher_tile": ["res://assets/cartoon/crusher_tile.png", 1, 24, 16, 100],
	"pillar_slider_spikes_down": ["res://assets/cartoon/pillar_slider_spikes_down.png", 1, 26, 8, 100],
	"pillar_slider_spikes_up": ["res://assets/cartoon/pillar_slider_spikes_up.png", 1, 26, 8, 100],
	"pillar_slider_tile": ["res://assets/cartoon/pillar_slider_tile.png", 1, 26, 16, 100],
	"pillar_spikes_down": ["res://assets/cartoon/pillar_spikes_down.png", 1, 26, 8, 100],
	"pillar_spikes_up": ["res://assets/cartoon/pillar_spikes_up.png", 1, 26, 8, 100],
	"pillar_tile": ["res://assets/cartoon/pillar_tile.png", 1, 26, 16, 100],
	"saw_blade": ["res://assets/cartoon/saw_blade.png", 2, 32, 32, 100],
	"saw_hub": ["res://assets/cartoon/saw_hub.png", 1, 10, 10, 100],
	"stomper_face_plate": ["res://assets/cartoon/stomper_face_plate.png", 1, 34, 4, 100],
	"stomper_spikes_down": ["res://assets/cartoon/stomper_spikes_down.png", 1, 30, 8, 100],
	"stomper_spikes_up": ["res://assets/cartoon/stomper_spikes_up.png", 1, 30, 8, 100],
	"stomper_tile": ["res://assets/cartoon/stomper_tile.png", 1, 30, 16, 100],
	"tunnel_wall_tile": ["res://assets/cartoon/tunnel_wall_tile.png", 1, 16, 16, 100],
	"zapper_beam_off": ["res://assets/cartoon/zapper_beam_off.png", 2, 8, 8, 120],
	"zapper_beam_on": ["res://assets/cartoon/zapper_beam_on.png", 2, 8, 8, 100],
	"zapper_node": ["res://assets/cartoon/zapper_node.png", 2, 12, 12, 100],
	"bouncer_shot": ["res://assets/cartoon/bouncer_shot.png", 2, 8, 8, 100],
	"chest": ["res://assets/cartoon/chest.png", 2, 20, 16, 250],
	"feather_icon": ["res://assets/cartoon/feather_icon.png", 1, 9, 9, 100],
	"gate_strip_cyan": ["res://assets/cartoon/gate_strip_cyan.png", 1, 8, 16, 100],
	"gate_strip_gold": ["res://assets/cartoon/gate_strip_gold.png", 1, 8, 16, 100],
	"gate_strip_pink": ["res://assets/cartoon/gate_strip_pink.png", 1, 8, 16, 100],
	"gate_strip_white": ["res://assets/cartoon/gate_strip_white.png", 1, 8, 16, 100],
	"heart_empty": ["res://assets/cartoon/heart_empty.png", 1, 9, 8, 100],
	"heart_full": ["res://assets/cartoon/heart_full.png", 1, 9, 8, 100],
	"heart_half": ["res://assets/cartoon/heart_half.png", 1, 9, 8, 100],
	"homer_ring": ["res://assets/cartoon/homer_ring.png", 4, 48, 48, 100],
	"nuke": ["res://assets/cartoon/nuke.png", 2, 16, 16, 150],
	"grit_ember_fly": ["res://assets/cartoon/grit_ember_fly.png", 4, 32, 32, 90],
	"grit_ember_idle": ["res://assets/cartoon/grit_ember_idle.png", 1, 32, 32, 100],
	"grit_void_fly": ["res://assets/cartoon/grit_void_fly.png", 4, 32, 32, 90],
	"grit_void_idle": ["res://assets/cartoon/grit_void_idle.png", 1, 32, 32, 100],
	"boomer_army_fly": ["res://assets/cartoon/boomer_army_fly.png", 4, 32, 32, 90],
	"boomer_army_idle": ["res://assets/cartoon/boomer_army_idle.png", 1, 32, 32, 100],
	"boomer_gold_fly": ["res://assets/cartoon/boomer_gold_fly.png", 4, 32, 32, 90],
	"boomer_gold_idle": ["res://assets/cartoon/boomer_gold_idle.png", 1, 32, 32, 100],
	"zip_neon_fly": ["res://assets/cartoon/zip_neon_fly.png", 4, 32, 32, 90],
	"zip_neon_idle": ["res://assets/cartoon/zip_neon_idle.png", 1, 32, 32, 100],
	"zip_ghost_fly": ["res://assets/cartoon/zip_ghost_fly.png", 4, 32, 32, 90],
	"zip_ghost_idle": ["res://assets/cartoon/zip_ghost_idle.png", 1, 32, 32, 100],
	"bg_stage1_far": ["res://assets/cartoon/bg_stage1_far.png", 1, 240, 428, 100],
	"bg_stage1_mid": ["res://assets/cartoon/bg_stage1_mid.png", 1, 240, 428, 100],
	"bg_stage1_near": ["res://assets/cartoon/bg_stage1_near.png", 1, 240, 428, 100],
	"bg_factory_far": ["res://assets/cartoon/bg_factory_far.png", 1, 240, 428, 100],
	"bg_factory_mid": ["res://assets/cartoon/bg_factory_mid.png", 1, 240, 428, 100],
	"bg_factory_near": ["res://assets/cartoon/bg_factory_near.png", 1, 240, 428, 100],
	"conveyor_tile": ["res://assets/cartoon/conveyor_tile.png", 4, 16, 28, 80],
	"hoop_passed": ["res://assets/cartoon/hoop_passed.png", 2, 48, 48, 160],
	"hoop_unpassed": ["res://assets/cartoon/hoop_unpassed.png", 2, 48, 48, 160],
	"panel_9slice": ["res://assets/cartoon/panel_9slice.png", 1, 24, 24, 100],
	"bg_aero_far": ["res://assets/cartoon/bg_aero_far.png", 1, 240, 428, 100],
	"bg_aero_mid": ["res://assets/cartoon/bg_aero_mid.png", 1, 240, 428, 100],
	"bg_aero_near": ["res://assets/cartoon/bg_aero_near.png", 1, 240, 428, 100],
	"bg_castle_far": ["res://assets/cartoon/bg_castle_far.png", 1, 240, 428, 100],
	"bg_castle_mid": ["res://assets/cartoon/bg_castle_mid.png", 1, 240, 428, 100],
	"bg_castle_near": ["res://assets/cartoon/bg_castle_near.png", 1, 240, 428, 100],
	"bg_heaven_far": ["res://assets/cartoon/bg_heaven_far.png", 1, 240, 428, 100],
	"bg_heaven_mid": ["res://assets/cartoon/bg_heaven_mid.png", 1, 240, 428, 100],
	"bg_heaven_near": ["res://assets/cartoon/bg_heaven_near.png", 1, 240, 428, 100],
	"globule_attack": ["res://assets/cartoon/globule_attack.png", 2, 64, 64, 130],
	"globule_enraged_attack": ["res://assets/cartoon/globule_enraged_attack.png", 2, 64, 64, 130],
	"globule_enraged_idle": ["res://assets/cartoon/globule_enraged_idle.png", 2, 64, 64, 220],
	"globule_idle": ["res://assets/cartoon/globule_idle.png", 2, 64, 64, 220],
	"globule_split": ["res://assets/cartoon/globule_split.png", 2, 32, 32, 200],
	"globule_split_enraged": ["res://assets/cartoon/globule_split_enraged.png", 2, 32, 32, 200],
	"hollow_king_attack": ["res://assets/cartoon/hollow_king_attack.png", 2, 96, 96, 130],
	"hollow_king_enraged_attack": ["res://assets/cartoon/hollow_king_enraged_attack.png", 2, 96, 96, 130],
	"hollow_king_enraged_idle": ["res://assets/cartoon/hollow_king_enraged_idle.png", 2, 96, 96, 220],
	"hollow_king_idle": ["res://assets/cartoon/hollow_king_idle.png", 2, 96, 96, 220],
	"tidecaller_attack": ["res://assets/cartoon/tidecaller_attack.png", 2, 96, 96, 130],
	"tidecaller_enraged_attack": ["res://assets/cartoon/tidecaller_enraged_attack.png", 2, 96, 96, 130],
	"tidecaller_enraged_idle": ["res://assets/cartoon/tidecaller_enraged_idle.png", 2, 96, 96, 220],
	"tidecaller_enraged_leap": ["res://assets/cartoon/tidecaller_enraged_leap.png", 1, 96, 96, 100],
	"tidecaller_idle": ["res://assets/cartoon/tidecaller_idle.png", 2, 96, 96, 220],
	"tidecaller_leap": ["res://assets/cartoon/tidecaller_leap.png", 1, 96, 96, 100],
	"archangel_attack": ["res://assets/cartoon/archangel_attack.png", 2, 96, 96, 130],
	"archangel_enraged_attack": ["res://assets/cartoon/archangel_enraged_attack.png", 2, 96, 96, 130],
	"archangel_enraged_idle": ["res://assets/cartoon/archangel_enraged_idle.png", 2, 96, 96, 220],
	"archangel_idle": ["res://assets/cartoon/archangel_idle.png", 2, 96, 96, 220],
	"coffin_tile": ["res://assets/cartoon/coffin_tile.png", 1, 24, 16, 100],
	"countess_attack": ["res://assets/cartoon/countess_attack.png", 2, 64, 64, 130],
	"countess_enraged_attack": ["res://assets/cartoon/countess_enraged_attack.png", 2, 64, 64, 130],
	"countess_enraged_idle": ["res://assets/cartoon/countess_enraged_idle.png", 2, 64, 64, 220],
	"countess_idle": ["res://assets/cartoon/countess_idle.png", 2, 64, 64, 220],
	"halo_ring": ["res://assets/cartoon/halo_ring.png", 4, 48, 48, 100],
	"pale_lord_attack": ["res://assets/cartoon/pale_lord_attack.png", 2, 96, 96, 130],
	"pale_lord_enraged_attack": ["res://assets/cartoon/pale_lord_enraged_attack.png", 2, 96, 96, 130],
	"pale_lord_enraged_idle": ["res://assets/cartoon/pale_lord_enraged_idle.png", 2, 96, 96, 220],
	"pale_lord_idle": ["res://assets/cartoon/pale_lord_idle.png", 2, 96, 96, 220],
	"seraph_attack": ["res://assets/cartoon/seraph_attack.png", 2, 64, 64, 130],
	"seraph_enraged_attack": ["res://assets/cartoon/seraph_enraged_attack.png", 2, 64, 64, 130],
	"seraph_enraged_idle": ["res://assets/cartoon/seraph_enraged_idle.png", 2, 64, 64, 220],
	"seraph_idle": ["res://assets/cartoon/seraph_idle.png", 2, 64, 64, 220],
	"teleport_mist": ["res://assets/cartoon/teleport_mist.png", 4, 48, 48, 100],
	"aero_normie_elite_fly": ["res://assets/cartoon/aero_normie_elite_fly.png", 4, 24, 24, 110],
	"aero_normie_fly": ["res://assets/cartoon/aero_normie_fly.png", 4, 24, 24, 110],
	"aero_shooter_elite_fly": ["res://assets/cartoon/aero_shooter_elite_fly.png", 4, 24, 24, 110],
	"aero_shooter_fly": ["res://assets/cartoon/aero_shooter_fly.png", 4, 24, 24, 110],
	"aero_sniper_elite_fly": ["res://assets/cartoon/aero_sniper_elite_fly.png", 4, 24, 24, 110],
	"aero_sniper_fly": ["res://assets/cartoon/aero_sniper_fly.png", 4, 24, 24, 110],
	"aero_spinner_elite_fly": ["res://assets/cartoon/aero_spinner_elite_fly.png", 3, 28, 28, 100],
	"aero_spinner_fly": ["res://assets/cartoon/aero_spinner_fly.png", 3, 28, 28, 100],
	"aero_splitter_elite_fly": ["res://assets/cartoon/aero_splitter_elite_fly.png", 4, 28, 28, 110],
	"aero_splitter_fly": ["res://assets/cartoon/aero_splitter_fly.png", 4, 28, 28, 110],
	"aero_tank_elite_fly": ["res://assets/cartoon/aero_tank_elite_fly.png", 4, 32, 32, 110],
	"aero_tank_fly": ["res://assets/cartoon/aero_tank_fly.png", 4, 32, 32, 110],
	"aero_warden_elite_fly": ["res://assets/cartoon/aero_warden_elite_fly.png", 4, 32, 32, 110],
	"aero_warden_fly": ["res://assets/cartoon/aero_warden_fly.png", 4, 32, 32, 110],
	"castle_normie_elite_fly": ["res://assets/cartoon/castle_normie_elite_fly.png", 4, 24, 24, 110],
	"castle_normie_fly": ["res://assets/cartoon/castle_normie_fly.png", 4, 24, 24, 110],
	"castle_shooter_elite_fly": ["res://assets/cartoon/castle_shooter_elite_fly.png", 4, 24, 24, 110],
	"castle_shooter_fly": ["res://assets/cartoon/castle_shooter_fly.png", 4, 24, 24, 110],
	"castle_sniper_elite_fly": ["res://assets/cartoon/castle_sniper_elite_fly.png", 4, 24, 24, 110],
	"castle_sniper_fly": ["res://assets/cartoon/castle_sniper_fly.png", 4, 24, 24, 110],
	"castle_spinner_elite_fly": ["res://assets/cartoon/castle_spinner_elite_fly.png", 3, 28, 28, 100],
	"castle_spinner_fly": ["res://assets/cartoon/castle_spinner_fly.png", 3, 28, 28, 100],
	"castle_splitter_elite_fly": ["res://assets/cartoon/castle_splitter_elite_fly.png", 4, 28, 28, 110],
	"castle_splitter_fly": ["res://assets/cartoon/castle_splitter_fly.png", 4, 28, 28, 110],
	"castle_tank_elite_fly": ["res://assets/cartoon/castle_tank_elite_fly.png", 4, 32, 32, 110],
	"castle_tank_fly": ["res://assets/cartoon/castle_tank_fly.png", 4, 32, 32, 110],
	"castle_warden_elite_fly": ["res://assets/cartoon/castle_warden_elite_fly.png", 4, 32, 32, 110],
	"castle_warden_fly": ["res://assets/cartoon/castle_warden_fly.png", 4, 32, 32, 110],
	"heaven_normie_elite_fly": ["res://assets/cartoon/heaven_normie_elite_fly.png", 4, 24, 24, 110],
	"heaven_normie_fly": ["res://assets/cartoon/heaven_normie_fly.png", 4, 24, 24, 110],
	"heaven_shooter_elite_fly": ["res://assets/cartoon/heaven_shooter_elite_fly.png", 4, 24, 24, 110],
	"heaven_shooter_fly": ["res://assets/cartoon/heaven_shooter_fly.png", 4, 24, 24, 110],
	"heaven_sniper_elite_fly": ["res://assets/cartoon/heaven_sniper_elite_fly.png", 4, 24, 24, 110],
	"heaven_sniper_fly": ["res://assets/cartoon/heaven_sniper_fly.png", 4, 24, 24, 110],
	"heaven_spinner_elite_fly": ["res://assets/cartoon/heaven_spinner_elite_fly.png", 3, 28, 28, 100],
	"heaven_spinner_fly": ["res://assets/cartoon/heaven_spinner_fly.png", 3, 28, 28, 100],
	"heaven_splitter_elite_fly": ["res://assets/cartoon/heaven_splitter_elite_fly.png", 4, 28, 28, 110],
	"heaven_splitter_fly": ["res://assets/cartoon/heaven_splitter_fly.png", 4, 28, 28, 110],
	"heaven_tank_elite_fly": ["res://assets/cartoon/heaven_tank_elite_fly.png", 4, 32, 32, 110],
	"heaven_tank_fly": ["res://assets/cartoon/heaven_tank_fly.png", 4, 32, 32, 110],
	"heaven_warden_elite_fly": ["res://assets/cartoon/heaven_warden_elite_fly.png", 4, 32, 32, 110],
	"heaven_warden_fly": ["res://assets/cartoon/heaven_warden_fly.png", 4, 32, 32, 110],
	"gear_beam": ["res://assets/cartoon/gear_beam.png", 2, 32, 32, 160],
	"gear_bouncer": ["res://assets/cartoon/gear_bouncer.png", 2, 32, 32, 160],
	"gear_lightning": ["res://assets/cartoon/gear_lightning.png", 2, 32, 32, 160],
	"gear_mines": ["res://assets/cartoon/gear_mines.png", 2, 32, 32, 160],
	"gear_ring": ["res://assets/cartoon/gear_ring.png", 2, 32, 32, 160],
	"gear_rockets": ["res://assets/cartoon/gear_rockets.png", 2, 32, 32, 160],
	"gear_screech": ["res://assets/cartoon/gear_screech.png", 2, 32, 32, 160],
	"gear_shield": ["res://assets/cartoon/gear_shield.png", 2, 32, 32, 160],
	"gear_well": ["res://assets/cartoon/gear_well.png", 2, 32, 32, 160],
	"dot": ["res://assets/cartoon/dot.png", 1, 8, 8, 100],
	"hammer_head": ["res://assets/cartoon/hammer_head.png", 1, 18, 20, 100],
	"zip_idle": ["res://assets/cartoon/zip_idle.png", 1, 32, 32, 100],
}

var _tex := {}
## Characters and props only one map uses, by how their sheet names start.
const MAP_ART := {
	"bg_aero": ["aero_", "globule", "tidecaller"],
	"bg_castle": ["castle_", "countess", "pale_lord", "coffin_tile"],
	"bg_heaven": ["heaven_", "seraph", "archangel"],
	"bg_stage1": ["grimbeak", "hollow_king"],
}
var _icons := {}


## Rounded font for every label and drawn string (OFL, see assets/fonts/LICENSE.txt).
const FONT_PATH := "res://assets/fonts/Fredoka-SemiBold.ttf"
const TITLE_FONT_PATH := "res://assets/fonts/Fredoka-Bold.ttf"
var title_font: Font

var _res := {}  # texels per art unit


func _ready() -> void:
	for k in SHEETS:
		if _map_of(k) == "":
			_load(k)
	ThemeDB.fallback_font = load(FONT_PATH)
	title_font = load(TITLE_FONT_PATH)
	# config/name stays as it was: it names the save folder, so changing it
	# would lose everyone's progress
	get_window().title = "Bonk Bird"


func _load(name: String) -> void:
	_tex[name] = load(SHEETS[name][0])
	_res[name] = _tex[name].get_width() / float(SHEETS[name][1] * SHEETS[name][2])


## The map a sheet belongs to (its sky's name), or "" for art every map shares.
func _map_of(name: String) -> String:
	if name.begins_with("bg_"):
		return name.get_slice("_", 0) + "_" + name.get_slice("_", 1)
	for map in MAP_ART:
		for prefix in MAP_ART[map]:
			if name.begins_with(prefix):
				return map
	return ""


## Loads one map's sky, enemies and bosses and lets go of the other maps', to save
## phone memory. A sheet from another map still loads by itself when it is drawn.
func use_sky(base: String) -> void:
	if _tex.has(base + "_far"):
		return
	for k in _tex.keys():
		var map := _map_of(k)
		if map != "" and map != base:
			_tex.erase(k)
			_res.erase(k)
	for k in SHEETS:
		if _map_of(k) == base and not _tex.has(k):
			_load(k)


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
	if not _res.has(name):
		_load(name)
	var rs: float = _res[name]
	var src := Rect2(w * (frame % int(s[1])) * rs, 0, w * rs, h * rs)
	var a := anchor if anchor.x >= 0.0 else Vector2(w, h) / 2.0
	if rot == 0.0 and not flip:
		ci.draw_texture_rect_region(_tex[name], Rect2(pos - a * scale, Vector2(w, h) * scale), src, mod)
		return
	ci.draw_set_transform(pos, rot, Vector2(-scale if flip else scale, scale))
	ci.draw_texture_rect_region(_tex[name], Rect2(-a, Vector2(w, h)), src, mod)
	ci.draw_set_transform(Vector2.ZERO)


## Tiles a 1-frame-high strip down a rect (pillars, walls). Width is stretched to fit the rect.
func tile_v(ci: CanvasItem, name: String, r: Rect2, frame := 0, mod := Color.WHITE, scale := SCALE) -> void:
	var s: Array = SHEETS[name]
	var w: float = s[2]
	var h: float = s[3]
	if not _res.has(name):
		_load(name)
	var rs: float = _res[name]
	var th := h * scale
	var y := r.position.y
	while y < r.end.y - 0.01:
		var part := minf(th, r.end.y - y)
		ci.draw_texture_rect_region(_tex[name], Rect2(r.position.x, y, r.size.x, part), Rect2(w * frame * rs, 0, w * rs, h * part / th * rs), mod)
		y += th


## Tiles a strip along a line from a to b (beams), rotated to match.
func tile_line(ci: CanvasItem, name: String, a: Vector2, b: Vector2, frame := 0, mod := Color.WHITE, scale := SCALE) -> void:
	var s: Array = SHEETS[name]
	var w: float = s[2]
	var h: float = s[3]
	if not _res.has(name):
		_load(name)
	var rs: float = _res[name]
	var len := a.distance_to(b)
	ci.draw_set_transform(a, (b - a).angle(), Vector2.ONE)
	var x := 0.0
	var tw := w * scale
	while x < len - 0.01:
		var part := minf(tw, len - x)
		ci.draw_texture_rect_region(_tex[name], Rect2(x, -h * scale / 2.0, part, h * scale), Rect2(w * frame * rs, 0, w * part / tw * rs, h * rs), mod)
		x += tw
	ci.draw_set_transform(Vector2.ZERO)


## Font size for a label, never too small to read on a phone.
static func fs(n: float) -> int:
	return maxi(18, int(round(n * 1.05)))


## Draws a 9-slice panel (corner size in sprite pixels) stretched over rect.
func nine(ci: CanvasItem, name: String, r: Rect2, corner := 8.0, scale := SCALE, mod := Color.WHITE) -> void:
	var s: Array = SHEETS[name]
	var w: float = s[2]
	var h: float = s[3]
	if not _res.has(name):
		_load(name)
	var rs: float = _res[name]
	var c := corner * scale
	var xs := [r.position.x, r.position.x + c, r.end.x - c, r.end.x]
	var ys := [r.position.y, r.position.y + c, r.end.y - c, r.end.y]
	var us := [0.0, corner, w - corner, w]
	var vs := [0.0, corner, h - corner, h]
	for i in 3:
		for j in 3:
			ci.draw_texture_rect_region(_tex[name], Rect2(xs[i], ys[j], xs[i + 1] - xs[i], ys[j + 1] - ys[j]), Rect2(us[i] * rs, vs[j] * rs, (us[i + 1] - us[i]) * rs, (vs[j + 1] - vs[j]) * rs), mod)


## Power-up icon (16x16 units on a rounded tile; evolutions have a gold rim).
func icon_path(id: String) -> String:
	return "res://assets/cartoon/icon_%s.png" % id


func icon_tex(id: String) -> Texture2D:
	if not _icons.has(id):
		_icons[id] = load(icon_path(id)) if ResourceLoader.exists(icon_path(id)) else null
	return _icons[id]


func icon(ci: CanvasItem, id: String, pos: Vector2, scale := SCALE, mod := Color.WHITE) -> void:
	var t := icon_tex(id)
	if t:
		ci.draw_texture_rect(t, Rect2(pos - Vector2(8, 8) * scale, Vector2(16, 16) * scale), false, mod)


## BBCode for an inline icon in a RichTextLabel.
func icon_bb(id: String, size := 40, dim := false) -> String:
	if not ResourceLoader.exists(icon_path(id)):
		return ""
	return "[img=%dx%d%s]%s[/img]" % [size, size, " color=#ffffff60" if dim else "", icon_path(id)]
