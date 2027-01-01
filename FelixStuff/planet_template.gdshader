shader_type spatial;

uniform sampler2D tex: source_color, hint_default_white;

instance uniform vec3 modulate: source_color = vec3(1);

void fragment() {
	ALBEDO = modulate * texture(tex, UV).rgb;
}
