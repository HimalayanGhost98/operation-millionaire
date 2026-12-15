shader_type spatial;
render_mode cull_disabled;
uniform vec4 lacquer : source_color = vec4(.6,.06,.04,1.);
uniform vec4 alloy : source_color = vec4(.83,.86,.87,1.);
uniform float stop_light = 0.;
uniform float beam = 0.;
uniform float signal = 0.;
varying float side;
void vertex(){
	side=VERTEX.x;
}
void fragment(){
	int id=int(round(UV.x));
	vec3 n=normalize(NORMAL);
	if(dot(n,VIEW)<0.) n=-n;
	NORMAL=n;
	vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,n);
	float edge=pow(1.-clamp(dot(n,VIEW),0.,1.),3.);
	float horizon=smoothstep(-.13,.19,ray.y);
	vec3 sky=mix(vec3(.036,.042,.055),vec3(.30,.49,.68),horizon);
	sky+=vec3(.41,.46,.51)*exp(-abs(ray.y-.18)*7.4);
	ROUGHNESS=.44;
	METALLIC=.13;
	ALBEDO=vec3(.017,.022,.031);
	if(id==0 || id==1){
		vec3 base=id==0 ? lacquer.rgb : vec3(.012,.019,.028);
		ALBEDO=base*.92+sky*(.074+.32*edge);
		ROUGHNESS=.235;
		METALLIC=.34;
	}else if(id==3){
		ALBEDO=vec3(.009,.032,.052)+sky*(.26+.61*edge);
		METALLIC=.48;
		ROUGHNESS=.14;
	}else if(id==4 || id==10){
		ALBEDO=id==4 ? alloy.rgb*.65+sky*.36 : vec3(.073,.102,.128);
		ROUGHNESS=.25;
		METALLIC=.65;
	}else if(id==5){
		ALBEDO=vec3(.74,.83,.92);
		EMISSION=ALBEDO*(.3+beam*2.8);
	}else if(id==6 || id==9){
		ALBEDO=vec3(.66,.009,.006);
		if(id==6) EMISSION=ALBEDO*(.31+stop_light*3.);
	}else if(id==7){
		ALBEDO=vec3(.48,.15,.01);
		if(side*signal>0.) EMISSION=vec3(2.5,1.04,.02);
	}else if(id==8){
		ALBEDO=vec3(.018,.018,.021);
		METALLIC=0.;
		ROUGHNESS=.9;
	}else if(id==11){
		ALBEDO=vec3(.97,.51,.008);
		EMISSION=ALBEDO*.24;
	}
}
