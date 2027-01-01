
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

uniform vec4 grid_color : source_color = vec4(0.1, 0.9, 1.0, 1.0);
uniform float grid_scale = 1.0;
uniform float line_width = 0.025;
uniform float glow_strength = 2.0;

uniform float fade_radius = 0.45;
uniform float fade_softness = 0.12;

void fragment() {
	vec2 uv = UV * grid_scale;

	vec2 grid = abs(fract(uv - 0.5) - 0.5);
	vec2 derivative = fwidth(uv);

	vec2 lines = smoothstep(
		line_width + derivative,
		line_width - derivative,
		grid
	);

	float line = max(lines.x, lines.y);

	float d = distance(UV, vec2(0.5));
	float fade = 1.0 - smoothstep(
		fade_radius - fade_softness,
		fade_radius,
		d
	);

	float intensity = line * fade;

	ALBEDO = grid_color.rgb;
	EMISSION = grid_color.rgb * intensity * glow_strength;
	ALPHA = intensity * grid_color.a;
}
