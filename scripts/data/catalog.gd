class_name Catalog
## Every content file the game uses. Add new .tres files here.

const ENEMIES := {
	"normie": preload("res://data/enemies/normie.tres"),
	"shooter": preload("res://data/enemies/shooter.tres"),
	"tank": preload("res://data/enemies/tank.tres"),
	"spinner": preload("res://data/enemies/spinner.tres"),
	"splitter": preload("res://data/enemies/splitter.tres"),
	"sniper": preload("res://data/enemies/sniper.tres"),
	"warden": preload("res://data/enemies/warden.tres"),
}
## Late enemies that get mixed into waves once the bird is strong enough.
const LATE_ENEMIES := ["splitter", "sniper", "warden"]

const STAGES: Array[StageData] = [
	preload("res://data/stages/stage_1.tres"),
	preload("res://data/stages/stage_2.tres"),
	preload("res://data/stages/stage_3.tres"),
]

const UPGRADES: Array[UpgradeData] = [
	preload("res://data/upgrades/rapid_fire.tres"),
	preload("res://data/upgrades/twin_shot.tres"),
	preload("res://data/upgrades/heavy_rounds.tres"),
	preload("res://data/upgrades/piercing.tres"),
	preload("res://data/upgrades/magnet.tres"),
	preload("res://data/upgrades/patch_up.tres"),
	preload("res://data/upgrades/hot_hammer.tres"),
	preload("res://data/upgrades/big_hammer.tres"),
	preload("res://data/upgrades/heavy_hammer.tres"),
	preload("res://data/upgrades/volatile.tres"),
	preload("res://data/upgrades/rocket_pod.tres"),
	preload("res://data/upgrades/gravity_well.tres"),
	preload("res://data/upgrades/beamer.tres"),
	preload("res://data/upgrades/bubble_shield.tres"),
	preload("res://data/upgrades/blood_feathers.tres"),
	preload("res://data/upgrades/infinite_damage.tres"),
	preload("res://data/upgrades/infinite_hammer.tres"),
	preload("res://data/upgrades/bullet_storm.tres"),
	preload("res://data/upgrades/doom_hammer.tres"),
	preload("res://data/upgrades/napalm_pods.tres"),
	preload("res://data/upgrades/black_hole.tres"),
	preload("res://data/upgrades/death_ray.tres"),
	preload("res://data/upgrades/gravity_bouncer.tres"),
	preload("res://data/upgrades/homer_ring.tres"),
	preload("res://data/upgrades/chain_lightning.tres"),
	preload("res://data/upgrades/mine_trail.tres"),
	preload("res://data/upgrades/screech.tres"),
	preload("res://data/upgrades/tailwind.tres"),
	preload("res://data/upgrades/afterburner.tres"),
	preload("res://data/upgrades/lucky_feather.tres"),
	preload("res://data/upgrades/combo_fuel.tres"),
	preload("res://data/upgrades/overclock.tres"),
	preload("res://data/upgrades/second_wind.tres"),
	preload("res://data/upgrades/pinball.tres"),
	preload("res://data/upgrades/halo.tres"),
	preload("res://data/upgrades/thunderhead.tres"),
	preload("res://data/upgrades/minefield.tres"),
	preload("res://data/upgrades/doom_screech.tres"),
]


static func upgrade(id: String) -> UpgradeData:
	for u in UPGRADES:
		if u.id == id:
			return u
	return null
