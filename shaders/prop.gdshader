shader_type spatial;
// vertex colour objects; COLOR.a gloss; 0.75 = tintable car paint; INSTANCE_CUSTOM rgb tint, a = soot/damage (0..1), >1.5 alarm blink
render_mode cull_back;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform float dirt = 0.5;
uniform vec4 tint = vec4(0.6,0.6,0.6,0.0);
uniform bool use_custom = true;
uniform float craft=0.0; uniform float span=3.0; // craft: airframes and launchers get seams, rivets, soot, sky sheen
global uniform vec3 g_amb; global uniform float g_time; global uniform float g_wet; global uniform float g_snow; global uniform float g_night;
varying flat vec4 cu; varying vec3 lp; varying vec3 wn; varying vec3 wp; varying vec3 ln;
uniform vec2 lod=vec2(-1.0,1e6);
global uniform vec4 g_flash;
void vertex(){
	float ld_=distance(MODEL_MATRIX[3].xyz,CAMERA_POSITION_WORLD); if (lod.y<1e5&&(ld_<lod.x||ld_>=lod.y)) VERTEX=vec3(0.0,-3.0,0.0);
	cu = use_custom ? INSTANCE_CUSTOM : tint; lp=VERTEX; 
	float crush = clamp(cu.a,0.0,1.0);
	if (use_custom && crush>0.05){ VERTEX.y *= 1.0-0.35*crush*(0.6+0.4*sin(VERTEX.z*3.0+VERTEX.x*5.0)); VERTEX.x += 0.10*crush*sin(VERTEX.z*7.0+VERTEX.y*4.0); }
	wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; ln=NORMAL;
	wn = normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz);
}
void fragment(){
	vec3 c = COLOR.rgb; float gl=COLOR.a;
	float paint = step(0.70,gl)*step(gl,0.80);
	c = mix(c,c*cu.rgb,paint);
	vec4 n=texture(noise_t,(lp.xz+lp.y)*0.35); 
	float d = dirt*clamp(1.0-lp.y*0.9+n.r*0.6-0.2,0.0,1.0)*step(0.2,gl);
	c = mix(c,vec3(0.20,0.18,0.15),d*0.55);
	float dmg=clamp(cu.a,0.0,1.0);
	c = mix(c,vec3(0.025,0.02,0.018)+vec3(0.10,0.045,0.02)*n.g,dmg*0.93);
	float win = step(0.95,gl);
	c = mix(c,vec3(0.25,0.24,0.22),0.35*step(0.3,dmg)*n.b);
	c = mix(c,vec3(0.8,0.83,0.88),g_snow*smoothstep(0.5,0.8,wn.y+(n.r-0.5)*0.4));
	float sheen=0.0;
	if (craft>0.5){
		vec4 a1=texture(noise_t,vec2(lp.z,atan(lp.x,lp.y+0.001)*0.25)*vec2(0.55,0.9)), a2=texture(noise_t,vec2(lp.z*0.14,lp.x*2.4+lp.y*1.7));
		float st=span/7.0; float zq=lp.z/st+0.31; float sd=abs(fract(zq)-0.5)*st; float px=fwidth(lp.z)+0.0005; float w0=clamp(span*0.0011,0.0015,0.006); float keep=clamp(w0*1.6/px,0.0,1.0);
		float seam=(1.0-smoothstep(w0,w0+px,sd))*step(0.12,length(lp.xy)); float ang=atan(lp.x,lp.y+0.0001); float rv=(1.0-smoothstep(w0*0.8,w0*1.6+px,length(vec2(sd-w0*5.0,abs(fract(ang*9.0)-0.5)*length(lp.xy)*0.11))))*keep;
		c*=1.0-0.62*seam*keep; c*=1.0-0.35*rv*step(span,7.8); c*=0.84+0.30*a1.r; c=mix(c,c*vec3(0.86,0.90,0.80),a1.b*0.5);
		float soot=smoothstep(0.10*span,0.5*span,lp.z)*smoothstep(0.35,0.75,a2.g); c=mix(c,vec3(0.030,0.028,0.026),soot*0.42);
		float wear=smoothstep(0.68,0.74,a1.g*0.75+a2.r*0.25+0.05); c=mix(c,vec3(0.34,0.33,0.31),wear*0.35*step(0.1,gl));
		vec3 V=normalize(wp-CAMERA_POSITION_WORLD); vec3 r=reflect(V,normalize(wn)); float F=0.05+0.95*pow(1.0-clamp(-dot(V,normalize(wn)),0.0,1.0),5.0);
		vec3 env=mix(g_amb*vec3(0.24,0.24,0.20),mix(g_amb*1.6,g_amb*vec3(0.8,0.98,1.28),smoothstep(0.1,0.7,r.y)),smoothstep(-0.06,0.06,r.y)); sheen=F*(0.35+0.65*gl)*(1.0-soot*0.6); EMISSION=env*sheen; }
	ALBEDO=c; 
	ROUGHNESS=mix(mix(0.9,0.22,gl),0.95,max(dmg,d*0.7)); ROUGHNESS=mix(ROUGHNESS,0.25,g_wet*0.6*max(wn.y,0.0));
	METALLIC=paint*0.25*(1.0-dmg); SPECULAR=mix(0.3,0.6,gl);
	float blink = step(1.5,cu.a)*step(0.5,fract(g_time*1.3));
	float light = step(0.78,gl)*step(gl,0.93);
	EMISSION += blink*light*vec3(1.0,0.35,0.03)*1.2;
	if (g_flash.w>0.01){ vec3 fp_=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz; vec3 fl_=g_flash.xyz-fp_; float fd_=length(fl_); float fn_=dot(normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz),fl_/max(fd_,0.1)); EMISSION+=ALBEDO*vec3(1.0,0.60,0.27)*g_flash.w*max(fn_*0.8+0.2,0.0)/(1.0+fd_*fd_*0.0011); }
}
