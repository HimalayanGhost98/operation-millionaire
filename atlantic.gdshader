shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform sampler2D swell : repeat_enable, filter_linear_mipmap;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform bool mobile=false;
uniform float storm = 0.0;
uniform float dusk = 0.0;
uniform float sunrise = 0.0;
uniform float night = 0.0;
varying vec2 ocean;
varying float height;

void vertex(){
	// Concentrate vertices where the breakers are. Stretch the outer rows to the horizon.
	vec2 p = VERTEX.xz;
	p.x += 280.0*pow(max(0.0,(p.x-3.0)/32.0),3.0);
	p.y += sign(p.y)*250.0*pow(abs(p.y)/88.0,6.0);
	VERTEX.xz = p;
	ocean = (MODEL_MATRIX*vec4(VERTEX,1.0)).xz;
	float t = TIME*(1.0+0.34*storm);
	float x = ocean.x;
	float z = ocean.y;
	float chop = textureLod(swell,vec2(x+t,z)*.039,0.0).r-.5;
	height = .11*sin(.83*x+.26*z+1.43*t+chop*2.5)
		+.08*sin(1.31*x-.53*z+1.72*t)+.05*sin(.62*x+.85*z+.83*t)+.28*chop;
	VERTEX.y += height*(1.0+storm*.55)*smoothstep(45.5,49.0,x);
	// Reverse Z in Godot 4.4 compatibility. Keep distant water just inside the far plane.
	POSITION = PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.0);
	POSITION.z=max(POSITION.z,-.99999*POSITION.w);
}
void fragment(){
	float t=TIME*(1.0+.34*storm);
	vec2 p=ocean;
	float drift=texture(swell,p*.023+vec2(t*.014,0.)).r;
	float a=texture(swell,p*vec2(.14,.095)+vec2(t*.061,t*.012)).r;
	float b=texture(swell,vec2(.23*p.x-.18*p.y,.14*p.x+.28*p.y)+vec2(.095,-.04)*t).r;
	float fleck=b;
	if (!mobile || p.x<54.) fleck=texture(swell,p*.67+vec2(.19*t,.035*t)+a*.085).r;
	float wash=45.4+.46*sin(t*1.2+p.y*.44+drift*4.)+2.1*(drift-.5)+.85*(a-.5)+.3*(b-.5);
	float d=p.x-wash;
	float depth=smoothstep(0.,21.,d+drift*4.-1.5);
	vec3 sea=mix(vec3(.23,.49,.49),vec3(.055,.23,.35),depth);
	float ripple=.48*a+.31*b+.21*fleck-.5;
	sea+=vec3(.7,1.,1.)*(.36*ripple+.10*(drift-.5)+.19*height);
	sea=mix(sea,sea*.6+vec3(.06,.07,.06),storm);
	float glancing=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	sea=mix(sea,vec3(.55,.69,.79),glancing*.29);
	sea+=vec3(.28,.19,.10)*smoothstep(.16,.33,ripple+height*.34)*(.25+sunrise);
	float shore=1.-smoothstep(.02,.65,abs(d-.1)+.32*(fleck-.5));
	float break_distance=d-2.3-.68*sin(t*1.24+drift*5.)-1.7*(a-.5);
	float lace=1.-smoothstep(.03,1.15,abs(break_distance));
	float foam=shore+smoothstep(.43,.74,.36*b+.64*fleck+lace*.3+height*.26)*(.9*lace+.54*(1.-smoothstep(.5,4.,d)));
	sea=mix(sea,vec3(.90,.95,.93),clamp(foam*(.48+fleck),0.,.95));
	float sand=.9;
	if(p.x<48.) sand=texture(grain,p*.52).r;
	vec3 beach=mix(vec3(.91,.82,.63),vec3(.60,.53,.42),smoothstep(41.,44.7,p.x+drift-.5))*sand;
	vec3 color=mix(beach,sea,smoothstep(-.17,.07,d));
	float haze=smoothstep(38.,240.,length(p-CAMERA_POSITION_WORLD.xz));
	ALBEDO=mix(color,vec3(.25,.42,.54),haze*.65);
	ROUGHNESS=.96;
	SPECULAR=0.;
	EMISSION=vec3(.09,.045,.025)*(sunrise+dusk*.33)*glancing*(1.-night);
}
