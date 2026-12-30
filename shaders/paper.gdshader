shader_type spatial;
// Konoha HD paper/clay look: vertex-colour albedo, triplanar procedural detail,
// wind-swayed foliage and a small backlight term for leaf translucency.
render_mode cull_back, diffuse_burley, specular_schlick_ggx, depth_draw_opaque;

uniform sampler2D detail_noise : filter_linear_mipmap, repeat_enable;
uniform float detail_strength : hint_range(0.0, 0.6) = 0.17;
uniform float detail_scale : hint_range(0.05, 2.0) = 0.24;
uniform float wind_strength : hint_range(0.0, 0.5) = 0.10;
uniform float backlight_strength : hint_range(0.0, 0.6) = 0.16;
uniform vec3 tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float roughness_bias : hint_range(-0.2, 0.2) = 0.0;
// 0 = foliage is detected from vertex alpha == 1.0 (old proxy trees); 1 = force
// foliage wind/backlight on a material that uses ordinary vertex-colour alpha
// (the original source tree meshes). Default 0 keeps the architecture shader
// behaviour unchanged.
uniform float force_foliage : hint_range(0.0, 1.0) = 0.0;

varying vec3 v_world_pos;
varying vec3 v_world_normal;
varying vec3 v_base_color;
varying float v_roughness;

void vertex() {
	v_base_color = COLOR.rgb;
	v_roughness = clamp(COLOR.a, 0.05, 1.0);
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_pos = wp;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	// Only foliage vertices carry alpha == 1.0; trunks / architecture stay still.
	if (COLOR.a > 0.995 || force_foliage > 0.5) {
		float phase = wp.x * 0.17 + wp.z * 0.13 + TIME * 1.15;
		float gust = sin(phase) + 0.35 * sin(phase * 2.3 + wp.y * 0.35);
		float weight = 0.55 + 0.45 * sin(TIME * 0.61 + wp.x * 0.035 + wp.z * 0.028);
		VERTEX.x += gust * wind_strength * weight;
		VERTEX.z += cos(phase * 0.73 + 0.8) * wind_strength * 0.55 * weight;
		VERTEX.y += sin(phase * 1.7) * wind_strength * 0.22 * weight;
	}
}

float triplanar_detail(vec3 p, vec3 world_normal) {
	vec3 an = abs(world_normal);
	vec3 w = an * an;
	w *= w;
	w /= max(w.x + w.y + w.z, 0.0001);
	float nx = texture(detail_noise, p.zy).r;
	float ny = texture(detail_noise, p.xz).r;
	float nz = texture(detail_noise, p.xy).r;
	return nx * w.x + ny * w.y + nz * w.z;
}

void fragment() {
	vec3 base = v_base_color * tint;
	float foliage = max(step(0.995, v_roughness), force_foliage);
	float rough = clamp(v_roughness + roughness_bias, 0.35, 1.0);
	float p = triplanar_detail(v_world_pos * detail_scale, normalize(v_world_normal));
	// Stone and plaster get more grain; painted roofs stay cleaner; leaves only get mild variation.
	float mask = mix(0.30, 1.0, smoothstep(0.72, 0.98, rough)) * (1.0 - 0.55 * foliage);
	float grain = mix(1.0, 0.80 + 0.40 * p, detail_strength * mask + detail_strength * 0.4);
	// Very subtle warm/cool drift breaks up flat vertex colours at large distances.
	float drift = (p - 0.5) * 0.10 * (1.0 - 0.5 * foliage);
	ALBEDO = base * grain + vec3(drift, drift * 0.75, -drift * 0.4);
	ROUGHNESS = rough;
	SPECULAR = mix(0.20, 0.06, foliage);
	METALLIC = 0.0;
	BACKLIGHT = base * backlight_strength * foliage;
}
