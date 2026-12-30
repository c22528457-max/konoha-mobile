shader_type spatial;
// Low-power variant: no texture fetches, no triplanar sampling, no backlight.
render_mode cull_back, diffuse_lambert, specular_disabled, depth_draw_opaque;

uniform vec3 tint : source_color = vec3(1.0, 1.0, 1.0);

varying vec3 v_base_color;
varying float v_roughness;

void vertex() {
	v_base_color = COLOR.rgb;
	v_roughness = clamp(COLOR.a, 0.05, 1.0);
}

void fragment() {
	ALBEDO = v_base_color * tint;
	ROUGHNESS = clamp(v_roughness, 0.35, 1.0);
	SPECULAR = 0.0;
	METALLIC = 0.0;
}
