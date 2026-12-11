class_name Obstacle
extends Node2D
## Scrolling hazards. Pillars hang from the ceiling or rise from the floor;
## zappers are electric beams between two nodes, some of them spinning.

var kind := "pillar"
var size := Vector2(80, 400)  # pillar
var from_top := true          # pillar
var length := 280.0           # zapper
var angle := 0.0              # zapper
var spin := 0.0               # zapper
var min_dist := INF           # closest the bird came, for close-call bonuses
var scored := false
var touched := false
var t := 0.0


func half_width() -> float:
	return size.x / 2.0 if kind == "pillar" else length / 2.0


func _physics_process(delta: float) -> void:
	position.x -= Arena.SCROLL_SPEED * RunState.speed_mult * delta
	angle += spin * delta
	t += delta
	if position.x < -400.0:
		queue_free()
	if kind == "zapper":
		queue_redraw()


func _ends() -> Array:
	var off := Vector2.from_angle(angle) * length / 2.0
	return [position - off, position + off]


## Distance from a point to the surface of this obstacle.
func surface_distance(p: Vector2) -> float:
	if kind == "pillar":
		var r := Rect2(position - size / 2.0, size)
		return p.distance_to(Vector2(clamp(p.x, r.position.x, r.end.x), clamp(p.y, r.position.y, r.end.y)))
	var e := _ends()
	return Geometry2D.get_closest_point_to_segment(p, e[0], e[1]).distance_to(p) - 8.0


func _draw() -> void:
	if kind == "pillar":
		var r := Rect2(-size / 2.0, size)
		draw_rect(r, Color("1e1e2e"))
		# hazard stripes down the sides
		var stripe := 34.0
		var y := r.position.y
		while y < r.end.y:
			draw_rect(Rect2(r.position.x, y, 8, stripe / 2.0), Color("f38ba8"))
			draw_rect(Rect2(r.end.x - 8, y + stripe / 2.0, 8, min(stripe / 2.0, r.end.y - y - stripe / 2.0)), Color("f38ba8"))
			y += stripe
		# spikes on the open end
		var tip_y := r.end.y if from_top else r.position.y
		var dir := 1.0 if from_top else -1.0
		var n := 4
		for i in n:
			var x0 := r.position.x + i * size.x / n
			var x1 := x0 + size.x / n
			draw_colored_polygon(PackedVector2Array([Vector2(x0, tip_y), Vector2(x1, tip_y), Vector2((x0 + x1) / 2.0, tip_y + dir * 22.0)]), Color("f38ba8"))
	else:
		var off := Vector2.from_angle(angle) * length / 2.0
		var w := 7.0 + sin(t * 45.0) * 2.5
		draw_line(-off, off, Color(0.98, 0.89, 0.69, 0.25), w * 3.0)
		draw_line(-off, off, Color("f9e2af"), w)
		for p in [-off, off]:
			draw_circle(p, 17.0, Color("45475a"))
			draw_circle(p, 9.0, Color("f9e2af"))
