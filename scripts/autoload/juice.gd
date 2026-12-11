extends Node
## Hit feedback: screen shake, hitstop, impact frames, flashes, particles, popups.

const INVERT := preload("res://shaders/invert.gdshader")

var shake := 0.0
var world: Node2D
var fx: Fx
var _stopping := false
var _invert: ColorRect
var _flash: ColorRect
var _flash_a := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	_flash = ColorRect.new()
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.color = Color(1, 1, 1, 0)
	layer.add_child(_flash)
	_invert = ColorRect.new()
	_invert.set_anchors_preset(Control.PRESET_FULL_RECT)
	_invert.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = INVERT
	_invert.material = mat
	_invert.visible = false
	layer.add_child(_invert)


func _process(delta: float) -> void:
	var real: float = delta / max(Engine.time_scale, 0.001)
	_flash_a = max(0.0, _flash_a - real * 3.0)
	_flash.color.a = _flash_a
	if world == null or not is_instance_valid(world):
		return
	if shake > 0.0:
		world.position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake
		shake = move_toward(shake, 0.0, 70.0 * real)
	else:
		world.position = Vector2.ZERO


func add_shake(amount: float) -> void:
	shake = max(shake, amount)


## Freeze the game for a moment so big hits land.
func hitstop(seconds: float, scale := 0.05) -> void:
	if _stopping:
		return
	_stopping = true
	Engine.time_scale = scale
	await get_tree().create_timer(seconds, true, false, true).timeout
	Engine.time_scale = 1.0
	_stopping = false


## Ultrakill-style impact frame: the screen inverts for a couple of frames.
func impact_frame(seconds := 0.05) -> void:
	_invert.visible = true
	await get_tree().create_timer(seconds, true, false, true).timeout
	_invert.visible = false


func flash(color: Color, strength := 0.5) -> void:
	_flash.color = Color(color, strength)
	_flash_a = strength


func burst(pos: Vector2, color: Color, count: int, speed := 300.0) -> void:
	if fx and is_instance_valid(fx):
		fx.burst(pos, color, count, speed)


func ring(pos: Vector2, radius: float, color: Color) -> void:
	if fx and is_instance_valid(fx):
		fx.ring(pos, radius, color)


var _popups: Array = []


func popup(text: String, pos: Vector2, color := Color.WHITE, size := 34) -> void:
	if world == null or not is_instance_valid(world):
		return
	# too many popups at once just becomes noise and costs frames
	_popups = _popups.filter(func(p): return is_instance_valid(p))
	if _popups.size() >= 10 and size < 44:
		return
	var t := FloatText.new()
	_popups.append(t)
	t.text = text
	t.color = color
	t.size = size
	t.position = pos
	world.add_child(t)
