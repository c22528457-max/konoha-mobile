shader_type spatial;
// 木叶村手机端统一材质：所有场景几何都用顶点色，单材质合批，移动端开销极低。
render_mode cull_back, diffuse_lambert, specular_disabled;

varying vec3 vcol;

void vertex() {
	vcol = COLOR.rgb;
}

void fragment() {
	ALBEDO = vcol;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
