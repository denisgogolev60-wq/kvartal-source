shader_type spatial;
// мелкие предметы. COLOR.a*8: 0 краска, 1 металл, 2 лампа, 3 кузов, 4 стекло, 5 знак, 6 сетка, 7 листва. INSTANCE_CUSTOM.r — случайное, a — копоть
render_mode cull_disabled;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
global uniform vec4 g_flash; global uniform float g_night; global uniform vec3 g_amb; global uniform float g_wet;
varying vec3 wp; varying vec3 lp; varying flat float kd; varying flat float rn; varying flat float bu;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; lp=VERTEX; kd=floor(COLOR.a*8.0); rn=INSTANCE_CUSTOM.r; bu=INSTANCE_CUSTOM.a; }
void fragment(){
	vec3 c=COLOR.rgb*COLOR.rgb; float n=texture(noise_t,(wp.xz+wp.y)*0.31).r; float rough=0.7; float spec=0.3; vec3 em=vec3(0.0);
	if (kd<0.5) c*=0.80+0.35*n; else if (kd<1.5){ c*=0.75+0.4*n; rough=0.42; spec=0.55; }
	else if (kd<2.5){ em=vec3(1.0,0.72,0.40)*step(0.02,g_night)*3.0*(1.0-bu); }
	else if (kd<3.5){ c=rn<0.35?vec3(0.62,0.62,0.60):(rn<0.6?vec3(0.05,0.12,0.24):(rn<0.8?vec3(0.36,0.05,0.035):vec3(0.45,0.36,0.08))); rough=0.35; spec=0.5; }
	else if (kd<4.5){ rough=0.12; spec=0.6; em=g_amb*c*0.4; }
	else if (kd<5.5){ float z=lp.y-2.65, y=-lp.z; float tr=step(abs(y)*1.75+z,0.2)*step(-0.2,z); float ln=tr*step(abs(y+z*0.35),0.035); c=mix(mix(vec3(0.01,0.06,0.34),vec3(0.80),tr),vec3(0.01),ln); rough=0.35; em=c*0.12*step(0.02,g_night); }
	else if (kd<6.5){ if (fract((FRAGCOORD.x+FRAGCOORD.y)*0.25)>0.3) discard; }
	else c*=0.7+0.8*n;
	c=mix(c,vec3(0.018),clamp(bu,0.0,0.92)); c*=0.86; ALBEDO=c; ROUGHNESS=mix(rough,rough*0.6,g_wet); SPECULAR=spec;
	if (!FRONT_FACING) NORMAL=-NORMAL;
	if (g_flash.w>0.01){ vec3 fl=g_flash.xyz-wp; float fd=length(fl); em+=c*vec3(1.0,0.60,0.27)*g_flash.w*0.6/(1.0+fd*fd*0.0011); }
	EMISSION=em;
}
