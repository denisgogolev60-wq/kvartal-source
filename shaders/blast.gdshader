shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, skip_vertex_transform, shadows_disabled;
// blast front in the world: UV2.x=0 rolling wall of dust along the ground, 1 = condensation shell
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
global uniform float g_time; global uniform vec4 g_flash; global uniform vec3 g_sun_dir; global uniform vec3 g_sun_col; global uniform vec3 g_amb; global uniform vec4 g_fog; global uniform vec3 g_wind;
varying vec2 q; varying float ka; varying float fk; varying float kind; varying float rr; varying vec3 vn; varying float seed; varying vec3 vp; varying float wet_;
void vertex(){
	vec3 c=MODEL_MATRIX[3].xyz; float t0=MODEL_MATRIX[0].x, r0=MODEL_MATRIX[0].y, gy=MODEL_MATRIX[0].z, ks=MODEL_MATRIX[1].x; float t=max(g_time-t0,0.0); kind=UV2.x; q=UV; wet_=step(gy,-3.0); ks*=1.0-0.45*wet_*step(kind,0.5); seed=fract(t0*7.31);
	vec3 p; vec3 n=NORMAL;
	if (kind<0.5){
		float R=r0*1.5+r0*13.0*ks*(1.0-exp(-t*2.1)); float g=1.0-exp(-t*2.4); float H=r0*(0.45+2.1*g)*ks; float a=UV.x*6.2831853; vec2 d=vec2(cos(a),sin(a)); float v=UV.y;
		float nz=texture(noise_t,vec2(UV.x*5.0+seed,t*0.10)).r-0.5; float nz2=texture(noise_t,vec2(UV.x*13.0-seed,v*0.3-t*0.16)).g-0.5;
		R*=1.0+nz*0.30; H*=1.0+nz*1.5+nz2*0.6;
		float bulge=sin(v*3.1416)*r0*(0.35+0.9*g); // rolls over at the top
		p=vec3(c.x,gy+0.05,c.z)+vec3(d.x,0.0,d.y)*(R+bulge+nz2*r0*0.9*v)+vec3(0.0,v*H,0.0)+g_wind*t*0.5; n=normalize(vec3(d.x,0.45+v*0.8,d.y)); rr=R;
		ka=smoothstep(0.0,0.06,t)*pow(max(1.0-t/5.2,0.0),1.5)*ks; if (t>5.2) p=vec3(0.0);
	} else {
		float R=r0*1.4+343.0*t; p=c+VERTEX*R; p.y=max(p.y,gy); rr=R; float lim=r0*15.0; ka=smoothstep(lim,r0*2.0,R)*smoothstep(0.0,0.012,t); if (R>lim) p=vec3(0.0);
	}
	VERTEX=(VIEW_MATRIX*vec4(p,1.0)).xyz; vn=(VIEW_MATRIX*vec4(n,0.0)).xyz; vp=VERTEX; fk=1.0-exp(-length(VERTEX)*g_fog.a); if (ka<=0.0) VERTEX=vec3(0.0,0.0,1000.0);
}
void fragment(){
	vec3 V=normalize(-vp); float nv=abs(dot(normalize(vn),V)); vec3 c; float a;
	if (kind<0.5){
		vec2 m=vec2(q.x*rr*0.085,q.y*0.42); float n=texture(noise_t,m+vec2(seed,-g_time*0.05)).r*0.5+texture(noise_t,m*2.7+vec2(0.0,-g_time*0.13)).g*0.32+texture(noise_t,m*7.0).b*0.18;
		float top=1.0-q.y; a=clamp((top*1.25+(n-0.5)*2.6-0.22)*1.7,0.0,1.0)*smoothstep(0.0,0.30,q.y+0.03)*smoothstep(0.0,0.55,top)*0.85*ka*(0.6+0.4*nv);
		float li=dot(normalize(vn),normalize((VIEW_MATRIX*vec4(g_sun_dir,0.0)).xyz))*0.5+0.5; c=mix(vec3(0.60,0.545,0.47),vec3(0.80,0.83,0.85),wet_)*(g_sun_col*(li*0.62+0.08)*0.75+g_amb*0.62)*(0.55+0.95*n); c+=vec3(0.60,0.27,0.08)*g_flash.w*0.35*(0.4+n)/(1.0+rr*rr*0.0016);
	} else {
		float n=texture(noise_t,q*vec2(3.0,1.5)+seed).r; float n2=texture(noise_t,q*vec2(9.0,4.0)-seed).g; float rim=pow(1.0-nv,2.2)*smoothstep(0.0,0.22,nv); a=rim*ka*1.05*smoothstep(0.30,0.75,n*0.65+n2*0.35)*smoothstep(0.24,0.40,q.y); c=vec3(0.92,0.94,0.97)*(g_sun_col*0.55+g_amb*0.65);
	}
	a=min(a,0.94); c=mix(c,g_fog.rgb,fk); a*=smoothstep(0.5,6.0,-vp.z); ALBEDO=c*a; ALPHA=a;
}
