shader_type spatial;
// distant facade: UV in cells, UV2 = state texel origin, COLOR.rgb tint, a=layer
uniform sampler2DArray tex_a : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform sampler2D state_t : filter_nearest, repeat_disable;
uniform sampler2D hide_t : filter_nearest, repeat_disable;
uniform sampler2D state_l : filter_linear, repeat_disable;
global uniform float g_night;
global uniform vec3 g_amb;
global uniform float g_time;
global uniform float g_wet;
varying flat vec2 org; varying flat float layer; varying vec3 wp;
float h1(vec2 p){ return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453); }
global uniform vec4 g_flash;
void vertex(){ int hid=int(floor(UV2.x/1024.0+0.0001))-1; vec2 uv2=vec2(UV2.x-1024.0*float(hid+1),UV2.y); org=uv2; layer=floor(COLOR.a*31.0+0.5); wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; 	if (hid>=0&&texelFetch(hide_t,ivec2(hid%64,hid/64),0).r>0.5) VERTEX=vec3(0.0,-90.0,0.0);
}
void fragment(){
	vec2 c = floor(UV); vec2 f = UV-c; vec2 tx = org+c;
	vec4 st = texelFetch(state_t, ivec2(tx), 0);
	vec3 a = texture(tex_a, vec3(UV*0.5,layer)).rgb*COLOR.rgb;
	vec4 m = texture(noise_t, vec2(wp.x+wp.z,wp.y)*0.021);
	float stk = texture(noise_t, vec2((wp.x+wp.z)*0.11, wp.y*0.018)).a;
	a *= (1.0+(m.r-0.5)*0.3)*(1.0-0.3*smoothstep(0.3,0.9,stk+m.g*0.3));
	vec2 fw = fwidth(UV)*0.7+0.001;
	float h=h1(tx), h2=h1(tx+17.3);
	float col = mod(c.x,6.0);
	float bal = (col==0.0||col==4.0)?1.0:0.0;
	vec2 lo = mix(vec2(0.27,0.32),vec2(0.08,0.40),bal), hi = mix(vec2(0.73,0.83),vec2(0.92,0.90),bal);
	vec2 s = smoothstep(lo-fw,lo+fw,f)*(1.0-smoothstep(hi-fw,hi+fw,f));
	float w = s.x*s.y;
	float par = bal*smoothstep(0.02,0.05,f.y)*(1.0-smoothstep(0.38,0.42,f.y));
	float gh=fract(sin(dot(vec2(floor(tx.x/2.0),tx.y),vec2(41.3,17.7)))*9137.3); if (gh<0.085&&layer<2.5){ float gk=fract(gh*131.0); a=gk<0.3?vec3(0.62,0.55,0.38):(gk<0.5?vec3(0.44,0.52,0.42):(gk<0.7?vec3(0.62,0.61,0.57):(gk<0.85?vec3(0.58,0.44,0.36):vec3(0.42,0.48,0.55)))); a*=0.95; }
	a*=0.90+0.18*h1(tx+3.0); { vec2 jd=abs(fract(UV+0.5)-0.5); float jl=1.0-smoothstep(0.008,0.02+fw.x,min(jd.x,jd.y)); a*=1.0-0.42*jl*clamp(0.03/fw.x,0.0,1.0)*step(layer,1.5); }
	a*=1.0-0.30*smoothstep(0.06,0.31,f.y)*(1.0-smoothstep(0.31,0.34,f.y))*smoothstep(0.20,0.27,f.x)*(1.0-smoothstep(0.73,0.80,f.x))*smoothstep(0.2,0.7,stk+h*0.3)*(1.0-bal);
	a = mix(a, mix(a*0.8, mix(vec3(0.30,0.36,0.40),vec3(0.42,0.36,0.28),h2), 0.55), par*0.8);
	a *= 1.0-0.35*bal*smoothstep(0.86,1.0,f.y);
	float lit = g_night*step(h1(tx*0.77+9.0),0.40)*step(0.5,st.b);
	vec3 lc = mix(vec3(1.0,0.62,0.30),vec3(0.95,0.88,0.75),step(0.62,h2));
	float curtain = step(0.45,h)*0.12;
	a = mix(a, vec3(0.02)+a*0.08, clamp(texture(state_l,(floor(org)+UV)/512.0).g*(0.8+0.8*m.g),0.0,1.0)*0.9);
	// frames, curtains, mirrored sky
	vec2 wf=(f-lo)/(hi-lo); float mull=1.0-smoothstep(0.03,0.05+fw.x*2.0,min(min(wf.x,1.0-wf.x),min(abs(wf.x-0.45),min(wf.y,1.0-wf.y)))); mull*=clamp(0.10/fw.x,0.0,1.0)*w; vec3 frc=mix(vec3(0.27,0.19,0.12),vec3(0.68,0.68,0.65),step(0.35,h2));
	vec3 V=normalize(wp-CAMERA_POSITION_WORLD); vec3 N0=normalize(cross(dFdy(wp),dFdx(wp))); if (dot(N0,V)>0.0) N0=-N0; vec3 rv=reflect(V,normalize(N0+vec3(h-0.5,(h2-0.5)*0.8,h-0.5)*0.05)); float F=0.10+0.90*pow(1.0-clamp(-dot(V,N0),0.0,1.0),4.0);
	vec3 refl=mix(g_amb*0.34,mix(g_amb*1.75,g_amb*vec3(0.85,1.02,1.30),smoothstep(0.05,0.55,rv.y)),smoothstep(0.05,0.13,rv.y));
	ALBEDO = mix(a*(1.0-w),frc,mull);
	EMISSION = w*(1.0-mull)*(refl*F*(1.0-st.r)+g_amb*(0.05+curtain*2.6*(1.0-st.r)*(0.6+0.8*h2)+0.05*h)*(1.0-0.6*st.r)+lit*lc*0.65);
	float fire = step(0.12,st.b)*step(st.b,0.4); EMISSION += w*fire*vec3(1.6,0.62,0.15)*(0.8+0.2*sin(g_time*11.0+h*40.0));
	ROUGHNESS = mix(0.9,0.22,w*(1.0-st.r));
	SPECULAR = mix(0.3,0.4,w*(1.0-st.r));
	if (g_flash.w>0.01){ vec3 fp_=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz; vec3 fl_=g_flash.xyz-fp_; float fd_=length(fl_); float fn_=dot(normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz),fl_/max(fd_,0.1)); EMISSION+=ALBEDO*vec3(1.0,0.60,0.27)*g_flash.w*max(fn_*0.8+0.2,0.0)/(1.0+fd_*fd_*0.0011); }
}
