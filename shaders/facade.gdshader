shader_type spatial;
render_mode cull_back;
uniform sampler2DArray tex_a : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2DArray tex_n : filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform sampler2D state_t : filter_nearest, repeat_disable;
uniform sampler2D hide_t : filter_nearest, repeat_disable;
uniform sampler2D state_l : filter_linear, repeat_disable;
global uniform float g_wet;
global uniform float g_snow;
global uniform float g_time;
varying flat vec4 st;
varying flat float layer;
varying flat vec2 cellp;
varying vec3 wp;
varying vec3 wn;
const float SC[16] = float[](3.2,1.6,3.2,0.95,1.9,2.5,1.6,1.6,2.0,1.2,4.0,2.0,2.0,3.0,1.2,3.0);
global uniform vec4 g_flash;
void vertex(){ int hid=int(floor(UV2.x/1024.0+0.0001))-1; vec2 uv2=vec2(UV2.x-1024.0*float(hid+1),UV2.y);
	cellp = uv2;
	st = texelFetch(state_t, ivec2(uv2), 0);
	layer = floor(COLOR.a*31.0+0.5);
	wp = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	wn = normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz);
	if (hid>=0&&texelFetch(hide_t,ivec2(hid%64,hid/64),0).r>0.5) VERTEX=vec3(0.0,-90.0,0.0);
}
void fragment(){
	int L = int(layer);
	vec2 uv = vec2(UV.x,-UV.y)/SC[L];
	vec4 a = texture(tex_a, vec3(uv, layer));
	if (L==2) a.rgb = mix(a.rgb, textureLod(tex_a, vec3(uv, layer), 9.0).rgb, 0.62);
	vec3 nt = texture(tex_n, vec3(uv, layer)).xyz*2.0-1.0;
	vec3 n = normalize(wn);
	vec3 T = abs(n.y)>0.8 ? vec3(1.0,0.0,0.0) : normalize(cross(vec3(0.0,1.0,0.0), n));
	vec3 Bt = cross(n,T);
	vec3 nn = normalize(T*nt.x*0.8 + Bt*nt.y*0.8 + n*max(nt.z,0.2));
	vec2 wuv = abs(n.y)>0.8 ? wp.xz : vec2(dot(wp,T), wp.y);
	vec4 m1 = texture(noise_t, wuv*0.021);
	vec4 m2 = texture(noise_t, wuv*0.17);
	vec3 c = a.rgb*COLOR.rgb;
	float rough = a.a;
	float out_wall = (L<=4) ? 1.0 : 0.0;
	float ch=fract(sin(dot(floor(cellp),vec2(12.99,78.23)))*43758.5);
	c *= 0.89+0.20*ch;
	bool real=cellp.x<509.0&&L<=2&&UV.x<900.0; vec2 cf=vec2(fract(abs(UV.x)/3.2),fract(UV.y/2.8));
	if (L==1){ // small ceramic tiles that fell off in patches, never the same twice
		vec2 tq=(floor(wuv/0.05)+0.5)*0.05; float ms=textureLod(noise_t,tq*0.083,0.0).g*0.62+textureLod(noise_t,tq*0.31+0.37,0.0).r*0.38; float w0=fwidth(wuv.x)*6.0;
		float mo=smoothstep(0.665-w0*0.1,0.68+w0*0.1,ms); c=mix(c,vec3(0.29,0.275,0.25)*(0.75+0.5*m2.r),mo*0.9); rough=mix(rough,0.95,mo); }
	float insul=0.0;
	if (real){ // flats insulated and repainted by their owners
		vec2 gc=vec2(floor(cellp.x/2.0),floor(cellp.y)); float gh=fract(sin(dot(gc,vec2(41.3,17.7)))*9137.3);
		if (gh<0.085){ insul=1.0; float gk=fract(gh*131.0); vec3 pc=gk<0.3?vec3(0.62,0.55,0.38):(gk<0.5?vec3(0.44,0.52,0.42):(gk<0.7?vec3(0.62,0.61,0.57):(gk<0.85?vec3(0.58,0.44,0.36):vec3(0.42,0.48,0.55)))); c=pc*(0.92+0.12*m2.g); rough=0.92; nn=n; } }
	// large-scale tone variation, rain streaks
	c *= 1.0 + (m1.r-0.5)*0.30 + (m2.g-0.5)*0.12;
	float vert = 1.0-abs(n.y);
	float stk = texture(noise_t, vec2(wuv.x*0.11, wuv.y*0.018)).a;
	c *= 1.0 - out_wall*vert*smoothstep(0.35,1.0,stk*(0.35+m2.b)+m1.g*0.35)*0.36;
	if (real){ // dirt washed down from the window sills
		float sx=smoothstep(0.20,0.27,cf.x)*(1.0-smoothstep(0.73,0.80,cf.x)); float edg=0.45+0.55*smoothstep(0.10,0.24,abs(cf.x-0.5)); float sy=(1.0-smoothstep(0.0,0.33,cf.y))*0.0+smoothstep(0.02,0.32,cf.y)*(1.0-smoothstep(0.32,0.345,cf.y));
		float s1=texture(noise_t,vec2(wuv.x*0.45,wuv.y*0.02)).a; c*=1.0-0.42*sx*sy*edg*smoothstep(0.12,0.7,s1+ch*0.25); }
	if (L<=1&&insul<0.5){ // panel joints with patchy sealant
		vec2 q = vec2(UV.x/3.2, UV.y/2.8);
		vec2 d = abs(fract(q+0.5)-0.5)*vec2(3.2,2.8);
		float e = min(d.x,d.y);
		float w = fwidth(UV.x)+fwidth(UV.y);
		float band = smoothstep(0.10+0.03*m2.r+w,0.05+w*0.2,e);
		float patchy = smoothstep(0.42,0.6,m1.b+m2.r*0.3-0.1);
		c = mix(c, c*mix(vec3(0.62),vec3(1.22,1.2,1.16),step(0.5,m1.g)), band*patchy*0.75);
		c *= 1.0-0.55*smoothstep(0.022+w*0.6,0.004,e)*clamp(0.06/(w+0.01),0.0,1.0);
	}
	// splash dirt near ground
	c *= mix(1.0, 0.68+0.32*smoothstep(0.0,1.6,wp.y+m2.r*0.8), out_wall*vert);
	// soot, dust (smoothed between rooms on the facade)
	vec4 s2 = st;
	if (L<=4 && vert>0.5 && cellp.x<509.0) s2 = texture(state_l, (floor(cellp)+vec2(UV.x>900.0?0.5:fract(abs(UV.x)/3.2), clamp(fract(UV.y/2.8),0.02,0.98)))/512.0);
	float so = clamp(s2.g*1.35*(0.45+m2.r*0.9)-0.05,0.0,1.0);
	c = mix(c, vec3(0.018,0.016,0.015)+c*0.05, so*0.93);
	if (L<=4){ float dmg=smoothstep(0.10,0.42,s2.a)*vert; if (dmg>0.01){ float pl=smoothstep(0.70,0.72,m1.r*0.42+m2.r*0.40+dmg*0.24); c=mix(c,vec3(0.33,0.315,0.29)*(0.7+0.6*m2.r),pl*dmg*0.85); float cr=min(abs(m2.r-0.5),abs(m2.g-0.52)*1.4); c*=1.0-0.75*dmg*smoothstep(0.016+fwidth(cr),0.004,cr); } }
	float du = clamp(s2.a*(0.55+0.75*max(n.y,0.0)+0.4*(m2.g-0.5)),0.0,1.0);
	c = mix(c, vec3(0.40,0.375,0.34)*(0.8+0.4*m2.r), du*0.62);
	rough = mix(rough,0.97,max(so,du));
	float wet = g_wet*(0.55+0.45*max(n.y,0.0));
	c *= 1.0-0.38*wet; rough = mix(rough,0.35,wet*0.7);
	float sn = g_snow*smoothstep(0.45,0.75,n.y+(m2.r-0.5)*0.5);
	c = mix(c, vec3(0.80,0.83,0.88), sn);
	// burning room: glow on everything inside
	float fire = step(0.12,st.b)*step(st.b,0.4);
	if (fire>0.5 && L>4){ float fl=0.75+0.25*sin(g_time*11.0+wp.x*1.7)*sin(g_time*7.3+wp.z*2.1+wp.y*3.0); EMISSION = (a.rgb*0.6+0.12)*vec3(1.0,0.36,0.08)*fl*1.15*(0.4+0.9*m2.r); }
	ALBEDO = c;
	ROUGHNESS = rough;
	SPECULAR = 0.3;
	NORMAL = normalize((VIEW_MATRIX*vec4(nn,0.0)).xyz);
	if (g_flash.w>0.01){ vec3 fp_=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz; vec3 fl_=g_flash.xyz-fp_; float fd_=length(fl_); float fn_=dot(normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz),fl_/max(fd_,0.1)); EMISSION+=ALBEDO*vec3(1.0,0.60,0.27)*g_flash.w*max(fn_*0.8+0.2,0.0)/(1.0+fd_*fd_*0.0011); }
}
