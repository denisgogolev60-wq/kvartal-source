shader_type spatial;
render_mode cull_disabled;
// UV: 0..1 in window; COLOR.r=width/4, g=height/4, b=frame brightness, a=sashes/8 (>=0.8: balcony glazing)
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform sampler2D state_t : filter_nearest, repeat_disable;
global uniform float g_night;
global uniform vec3 g_amb;
global uniform float g_time;
varying flat vec4 st;
varying flat vec4 cc;
varying flat vec2 cell;
varying vec3 wp;
varying vec3 wn;
float h1(vec2 p){ return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453); }
global uniform vec4 g_flash;
void vertex(){
	st = texelFetch(state_t, ivec2(UV2), 0);
	cc = COLOR; cell = UV2;
	wp = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	wn = normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz);
}
void fragment(){
	vec2 sz = cc.rg*4.0;
	vec2 p = UV*sz;
	float ns = max(floor(cc.a*8.0+0.5),1.0);
	float h = h1(cell); float h2 = h1(cell+17.3); float h3=h1(cell*1.7+3.1);
	vec2 fw = fwidth(p)+1e-4;
	// frame
	float sw = sz.x/ns;
	float dx = min(min(p.x,sz.x-p.x), abs(fract(p.x/sw+0.5)-0.5)*sw+0.015);
	float dy = min(p.y,sz.y-p.y);
	float dv = (ns>2.5 && ns<5.5 && sz.y<2.0) ? abs(p.y-sz.y*0.72)+0.02+step(sw,p.x)*9.0 : 9.0;
	float e = min(min(dx,dy),dv);
	float fr = 1.0-smoothstep(0.055-max(fw.x,fw.y)*0.5,0.055+max(fw.x,fw.y)*0.5+0.004,e);
	float lod = clamp(max(fw.x,fw.y)*9.0,0.0,1.0);
	fr = mix(fr, clamp(0.07/sw*2.0+0.04,0.0,0.35), lod);
	float edge = smoothstep(0.03,0.055,e)*(1.0-smoothstep(0.055,0.075,e));
	// interior parallax room
	vec3 n = normalize(wn);
	vec3 V = normalize(wp-CAMERA_POSITION_WORLD);
	bool inside = !FRONT_FACING;
	vec3 T = normalize(cross(vec3(0.0,1.0,0.0),n));
	vec3 d = vec3(dot(V,T), V.y, -dot(V,n)); d.z=max(d.z,0.03);
	float RW=3.1; float RH=2.6; float RD=4.6;
	vec3 o = vec3(p.x+(RW-sz.x)*0.5, p.y+(sz.y>1.8?0.1:0.85), 0.0);
	vec3 tt = vec3(d.x>0.0?(RW-o.x)/max(d.x,1e-4):-o.x/min(d.x,-1e-4), d.y>0.0?(RH-o.y)/max(d.y,1e-4):-o.y/min(d.y,-1e-4), RD/d.z);
	float t = min(tt.x,min(tt.y,tt.z));
	vec3 q = o+d*t;
	vec3 wall = mix(vec3(0.52,0.45,0.34),vec3(0.40,0.45,0.42),step(0.5,h2)); wall=mix(wall,vec3(0.55,0.42,0.38),step(0.8,h2));
	vec3 rc = wall*(0.85+0.15*sin(q.x*40.0+q.z*40.0));
	if (t==tt.y) rc = d.y>0.0?vec3(0.62,0.60,0.56):vec3(0.26,0.17,0.10);
	else if (t==tt.z){ // furniture on back wall
		float cab = step(abs(q.x-0.7-h*1.7),0.65)*step(q.y,1.95+0.2*h2); rc = mix(rc,vec3(0.20,0.12,0.07)*(0.8+0.5*h3),cab);
		float dr = step(abs(q.x-2.4+h*1.3),0.42)*step(q.y,2.0); rc=mix(rc,vec3(0.45,0.38,0.30),dr*(1.0-cab)*step(0.4,h3));
	}
	float sofa = step(q.y,0.85)*step(0.5,h3); if (t==tt.x) rc=mix(rc,vec3(0.18,0.13,0.12),sofa);
	float depth = q.z/RD;
	vec2 lp = vec2(q.x-RW*0.5,q.z-2.0); 
	float lampl = 1.0/(0.55+0.35*dot(lp,lp)+0.5*(RH-q.y));
	float lit = g_night*step(h1(cell*0.77+9.0),0.40)*step(0.5,st.b);
	vec3 lc = mix(vec3(1.0,0.62,0.30),vec3(0.95,0.88,0.75),step(0.62,h2)); lc=mix(lc,vec3(0.45,0.55,0.85),step(0.93,h2));
	vec3 room = rc*(g_amb*mix(0.52,0.13,sqrt(depth)) + lit*lc*lampl*0.75);
	float fire = step(0.12,st.b)*step(st.b,0.4);
	if (fire>0.5){ float ny=texture(noise_t,vec2(q.x*0.16+h,q.y*0.10-g_time*0.55)).r; float fl=0.8+0.2*sin(g_time*9.0+h*30.0)*sin(g_time*13.7+h2*9.0);
		float tongue=smoothstep(0.25,0.75,ny+0.55-q.y*0.27); room=rc*vec3(1.0,0.38,0.09)*fl*0.55+vec3(1.5,0.55,0.12)*tongue*tongue*fl; }
	// curtains
	float tulle = step(0.35,h)*step(h,0.80); float side = step(0.55,h3)*step(0.2,h); float closed = step(0.86,h);
	float fold = 0.5+0.5*sin((p.x+sin(p.y*2.0)*0.02)*38.0+h*20.0); fold = mix(fold,0.5,lod);
	tulle*=1.0-fire; float cu = (1.0-fire)*max(closed, side*smoothstep(0.04,0.0,min(p.x,sz.x-p.x)-sz.x*(0.10+0.17*h2)));
	vec3 ccol = mix(vec3(0.50,0.42,0.33),mix(vec3(0.30,0.36,0.30),vec3(0.42,0.20,0.17),step(0.6,h3)),step(0.4,h2));
	room = mix(room, vec3(0.75,0.74,0.70)*(0.75+0.35*fold)*(g_amb*0.78+lit*lc*0.85), tulle*0.66);
	room = mix(room, ccol*(0.6+0.5*fold)*(g_amb*0.70+lit*lc*0.55), cu);
	// broken
	float brk = st.r;
	vec4 nz = texture(noise_t,p*0.55+cell*0.137);
	float ang = atan(p.y-sz.y*0.5,p.x-sz.x*0.5);
	float shard = 0.10+0.45*abs(fract(ang*2.3+h*5.0)-0.5)+0.35*(nz.r-0.5);
	float hole = brk>0.02 ? smoothstep(-0.01,0.01, dx*1.0+dy*0.35-shard*(1.35-brk)) : 0.0;
	if (brk>0.02) hole = mix(hole, brk, lod);
	float so = clamp(st.g*1.3,0.0,1.0);
	vec3 frame = mix(vec3(0.27,0.19,0.12),vec3(0.68,0.68,0.65),cc.b)*(0.85+0.2*nz.g);
	frame = mix(frame, vec3(0.02), so*0.9);
	if (inside){ if (hole>0.5 && fr<0.5) discard; }
	float gl = (1.0-fr)*(1.0-hole);
	// the street and the sky mirrored in the pane, every sash slightly out of plane
	vec3 bd2 = T*(h-0.5+(floor(p.x/sw)-1.0)*0.35)*0.035+vec3(0.0,1.0,0.0)*(h2-0.5)*0.03+(nz.rgb-0.5)*0.022;
	vec3 rn=normalize(n+bd2); vec3 rv=reflect(V,rn); float ndv=clamp(-dot(V,rn),0.0,1.0); float F=0.10+0.90*pow(1.0-ndv,4.0);
	vec2 rq=vec2(atan(rv.x,rv.z)*1.3,rv.y); float cl=textureLod(noise_t,rq*vec2(0.35,0.55)+wp.xz*0.0006,1.0).r;
	vec3 skyc=mix(g_amb*vec3(1.75,1.75,1.72),g_amb*vec3(0.85,1.02,1.30),smoothstep(0.02,0.55,rv.y)); skyc=mix(skyc,g_amb*2.0,smoothstep(0.48,0.68,cl)*0.75);
	float rfl=floor(rq.x*9.0+wp.x*0.02); float hz=0.03+0.16*h1(vec2(rfl,3.0)); vec3 cityc=g_amb*(0.26+0.30*h1(vec2(rfl,7.0)))*(0.8+0.4*step(0.5,fract(rv.y*60.0))); 
	vec3 refl=mix(cityc,skyc,smoothstep(hz-0.012,hz+0.012,rv.y)); refl=mix(refl,g_amb*vec3(0.24,0.28,0.17),smoothstep(0.0,-0.06,rv.y));
	ALBEDO = frame*fr*(0.75+0.25*smoothstep(0.02,0.05,e));
	vec3 dirt = vec3(0.30,0.29,0.27)*g_amb*(0.03+0.07*nz.b);
	float expo = 1.0-hole*0.35;
	EMISSION = (1.0-fr)*(room*mix(1.0,0.25,so*(1.0-fire))*expo + dirt*(1.0-hole) + refl*F*(1.0-hole)*(1.0-so*0.7));
	ROUGHNESS = mix(0.75, 0.06+0.10*nz.b, gl);
	METALLIC = 0.0;
	SPECULAR = mix(0.25, 0.45, gl)*(1.0-hole*0.98*(1.0-fr));
	vec3 bend = T*(h-0.5+ (floor(p.x/sw)-1.0)*0.35)*0.02 + vec3(0.0,1.0,0.0)*(h2-0.5)*0.018 + (nz.rgb-0.5)*0.012;
	NORMAL = normalize((VIEW_MATRIX*vec4(n+bend*gl,0.0)).xyz)*(FRONT_FACING?1.0:-1.0);
	if (g_flash.w>0.01){ vec3 fp_=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz; vec3 fl_=g_flash.xyz-fp_; float fd_=length(fl_); float fn_=dot(normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz),fl_/max(fd_,0.1)); EMISSION+=ALBEDO*vec3(1.0,0.60,0.27)*g_flash.w*max(fn_*0.8+0.2,0.0)/(1.0+fd_*fd_*0.0011); }
}
