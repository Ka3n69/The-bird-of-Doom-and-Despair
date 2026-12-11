shader_type canvas_item;
// Impact frame: inverts the whole screen for a moment on big hits.
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	COLOR = vec4(vec3(1.0) - c, 1.0);
}
