shader_type canvas_item;
// Reading overlay for the title screen: dark at the start edge, fading out.
uniform vec4 dark_color : source_color = vec4(0.025, 0.038, 0.052, 0.96);
uniform vec4 clear_color : source_color = vec4(0.025, 0.038, 0.052, 0.0);
uniform vec2 dir = vec2(1.0, 0.0);
uniform float start = 0.0;
uniform float extent = 0.75;
uniform float power = 1.35;

void fragment() {
	float t = clamp((dot(UV, dir) - start) / max(extent, 0.001), 0.0, 1.0);
	t = pow(t, power);
	COLOR = mix(dark_color, clear_color, t);
}
