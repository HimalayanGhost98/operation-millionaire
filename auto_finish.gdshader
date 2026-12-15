shader_type spatial;
render_mode cull_disabled;
uniform sampler2D palette : source_color, filter_linear_mipmap;
// Kenney Car Kit 3.1 uses dedicated palette cells for glass and lenses.
void fragment() {
	vec3 paint = texture(palette, UV).rgb;
	vec2 cell = floor(UV*vec2(8.0,4.0));
	ALBEDO = paint * 0.83;
	METALLIC = 0.18;
	ROUGHNESS = 0.38;
	if (cell.y == 3.0 && cell.x == 0.0) {
		float rim = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),3.0);
		vec3 direction = mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
		ALBEDO = mix(vec3(0.014,0.041,0.064),vec3(0.13,0.28,0.36),smoothstep(0.1,0.9,direction.y));
		ALBEDO += rim*0.12;
		ROUGHNESS = 0.2;
		METALLIC = 0.44;
	} else if (cell.y == 3.0 && cell.x == 1.0) {
		EMISSION = vec3(0.8,0.78,0.62);
	} else if (cell.y == 3.0 && cell.x == 2.0) {
		EMISSION = vec3(0.55,0.02,0.01);
	}
}
