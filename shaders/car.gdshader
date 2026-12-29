shader_type spatial;
// painted-detail cars. tex.a: 0 rubber/plastic, .34 metal, .60 paint, .80 lamp, 1 glass. INSTANCE_CUSTOM rgb paint, a damage (>1.5 alarm)
render_mode cull_back;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
global uniform vec3 g_amb; global uniform float g_time; global uniform float g_wet; global uniform float g_snow;
uniform vec2 lod=vec2(-1.0,1e6);
varying flat vec4 cu; varying flat float id; varying vec3 lp; varying vec3 wn; varying vec3 wp;
global uniform vec4 g_flash;
void vertex(){
	vec3 o=MODEL_MATRIX[3].xyz; float ld=distance(o,CAMERA_POSITION_WORLD); if (lod.y<1e5&&(ld<lod.x||ld>=lod.y)) VERTEX=vec3(0.0,-3.0,0.0);
	cu=INSTANCE_CUSTOM; lp=VERTEX; id=fract(sin(dot(o.xz,vec2(12.9898,78.233)))*43758.5453); float k=clamp(cu.a,0.0,1.0);
	if (k>0.05){ float up=smoothstep(0.55,1.4,lp.y); VERTEX.y-=k*up*(0.20+0.24*sin(lp.z*2.3+id*9.0)*sin(lp.x*3.1+id*5.0)); VERTEX+=NORMAL*k*0.07*(sin(lp.z*7.0+lp.y*5.0+id*20.0)+sin(lp.x*9.0-lp.z*4.0)); VERTEX.y=max(VERTEX.y,0.0); }
	vec4 w=MODEL_MATRIX*vec4(VERTEX,1.0); wp=w.xyz; wn=normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz);
}
void fragment(){
	vec4 t=texture(tex,UV); float ao=COLOR.r; float m=t.a; float dmg=clamp(cu.a,0.0,1.0);
	float paint=smoothstep(0.40,0.54,m)*(1.0-smoothstep(0.64,0.72,m)), lamp=smoothstep(0.70,0.77,m)*(1.0-smoothstep(0.84,0.92,m)), glass=smoothstep(0.90,0.97,m);
	vec4 n=texture(noise_t,lp.zy*0.23+lp.xx*0.17+id), n2=texture(noise_t,lp.xz*0.9+lp.y*0.7);
	vec3 c=mix(t.rgb,t.rgb*1.22*cu.rgb,paint);
	float dirt=clamp((0.62-lp.y)*1.3+n.r*0.7-0.28,0.0,1.0)*(0.35+0.65*id)*(1.0-lamp*0.6); float film=(0.10+0.20*id)*n.g;
	c=mix(c,vec3(0.17,0.15,0.125),clamp(dirt*0.75+film*(1.0-glass*0.5),0.0,0.85));
	float rust=paint*step(0.62,id)*smoothstep(0.62,0.72,n2.g*0.6+n.b*0.3+smoothstep(0.6,0.25,lp.y)*0.22); c=mix(c,vec3(0.13,0.055,0.022),rust*0.8);
	vec3 N=normalize(wn); vec3 V=normalize(wp-CAMERA_POSITION_WORLD); vec3 r=reflect(V,N); float ndv=clamp(-dot(V,N),0.0,1.0);
	// clear coat mirrors the sky, the horizon line and the ground
	float cl=textureLod(noise_t,vec2(atan(r.x,r.z)*0.4,r.y*0.6)+id,1.5).r; vec3 sky=mix(g_amb*1.7,g_amb*vec3(0.80,0.98,1.28),smoothstep(0.05,0.7,r.y)); sky=mix(sky,g_amb*2.0,smoothstep(0.5,0.7,cl)*0.6);
	float hz=0.10+0.10*textureLod(noise_t,vec2(atan(r.x,r.z)*0.9+id,0.3),0.0).b; vec3 env=mix(g_amb*vec3(0.20,0.20,0.17),mix(g_amb*0.32,sky,smoothstep(hz-0.03,hz+0.05,r.y)),smoothstep(-0.05,0.02,r.y));
	float F=mix(0.045,1.0,pow(1.0-ndv,5.0)); float gloss=(paint*(1.0-rust)+glass*1.5+lamp)*(1.0-dirt*0.85)*(1.0-dmg); 
	float burnt=smoothstep(0.25,0.9,dmg); vec3 bc=mix(vec3(0.022,0.020,0.019),vec3(0.16,0.075,0.035),smoothstep(0.45,0.7,n.g*0.6+n2.b*0.4)); c=mix(c,bc,burnt*0.96); c=mix(c,vec3(0.24,0.23,0.21),0.35*step(0.2,dmg)*n.b*(1.0-burnt));
	float sn=g_snow*smoothstep(0.5,0.8,N.y+(n.r-0.5)*0.4); c=mix(c,vec3(0.8,0.83,0.88),sn);
	if (dmg>0.45&&glass>0.5) c=vec3(0.012);
	ALBEDO=c*ao; AO=ao; ROUGHNESS=mix(mix(0.72,0.24,max(paint,max(glass,lamp))),0.92,max(burnt,max(dirt*0.8,max(rust,sn)))); ROUGHNESS=mix(ROUGHNESS,0.2,g_wet*0.6*max(N.y,0.0));
	METALLIC=0.0; SPECULAR=mix(0.3,0.5,gloss);
	float blink=step(1.5,cu.a)*step(0.5,fract(g_time*1.3))*lamp;
	EMISSION=env*F*gloss*(1.0-sn)*(0.35+0.65*ao)*1.35+blink*vec3(1.0,0.35,0.03)*1.3;
	if (g_flash.w>0.01){ vec3 fp_=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz; vec3 fl_=g_flash.xyz-fp_; float fd_=length(fl_); float fn_=dot(normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz),fl_/max(fd_,0.1)); EMISSION+=ALBEDO*vec3(1.0,0.60,0.27)*g_flash.w*max(fn_*0.8+0.2,0.0)/(1.0+fd_*fd_*0.0011); }
}
