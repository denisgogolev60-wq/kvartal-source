shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, skip_vertex_transform, shadows_disabled;
// one continuous ribbon of rocket smoke per instance: widens, breaks up and drifts with age
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
global uniform float g_time; global uniform vec3 g_sun_dir; global uniform vec3 g_sun_col; global uniform vec3 g_amb; global uniform vec4 g_fog; global uniform vec3 g_wind;
varying flat vec4 tint; varying flat float seed; varying vec2 q; varying float ag; varying float along; varying float fk; varying float wd; varying vec3 sd;
void vertex(){
	vec3 a=MODEL_MATRIX[0].xyz, b=MODEL_MATRIX[1].xyz, tm=MODEL_MATRIX[2].xyz; // t0, t1, life
	float d0=MODEL_MATRIX[3].x, w0=MODEL_MATRIX[3].y; tint=COLOR; seed=INSTANCE_CUSTOM.x;
	float u=UV.x; float age=max(g_time-mix(tm.x,tm.y,u),0.0); ag=age/max(tm.z,0.1); vec3 p=mix(a,b,u); float L=length(b-a); along=d0+u*L;
	float gr=1.0-exp(-age*0.55); wd=w0*(0.35+3.4*gr+0.55*sqrt(age));
	float n1=texture(noise_t,vec2(along*0.0021+seed,age*0.004)).r-0.5, n2=texture(noise_t,vec2(along*0.0021-seed,0.37+age*0.004)).g-0.5;
	p+=(vec3(n1,n2*0.6,n2-n1)*wd*0.9)*min(age*0.35,1.6)+g_wind*max(age-0.4,0.0)*min(age*0.15,1.0)+vec3(0.0,0.25*age,0.0);
	vec3 pv=(VIEW_MATRIX*vec4(p,1.0)).xyz; vec3 dv=(VIEW_MATRIX*vec4(normalize(b-a+vec3(1e-4)),0.0)).xyz;
	vec3 sdv=cross(dv,normalize(pv)); float sl=length(sdv); sdv/=max(sl,1e-3); sd=sdv; q=vec2(u,UV.y*2.0-1.0);
	VERTEX=pv+sdv*q.y*wd; fk=1.0-exp(-length(pv)*g_fog.a);
	if (L<0.01||ag>=1.0) VERTEX=vec3(0.0,0.0,1000.0);
}
void fragment(){
	float s=q.y; vec2 m=vec2(along,s*wd)*0.030+vec2(seed*7.0,seed*3.0);
	float n=texture(noise_t,m*0.42+vec2(0.0,ag*0.10)).r*0.50+texture(noise_t,m*1.3-vec2(0.0,ag*0.25)).g*0.30+texture(noise_t,m*3.6).b*0.20;
	float bd=1.0-s*s; float a=clamp((bd*1.35+(n-0.5)*2.4*mix(0.55,1.25,min(ag*2.2,1.0))-0.28)*1.5,0.0,1.0)*smoothstep(0.0,0.22,bd);
	a*=smoothstep(0.0,wd*1.6+0.5,along);
	a*=tint.a*pow(max(1.0-ag,0.0),1.15)*(1.0-0.45*min(ag*2.0,1.0));
	vec3 nm=normalize(sd*s+vec3(0.0,0.0,sqrt(max(bd,0.0)))+vec3((n-0.5)*0.9)); float li=dot(nm,normalize((VIEW_MATRIX*vec4(g_sun_dir,0.0)).xyz))*0.5+0.5;
	vec3 c=tint.rgb*(g_sun_col*(li*li*0.75+0.10)*0.62+g_amb*0.75)*(0.75+0.5*n); c=mix(c,g_fog.rgb,fk*0.9);
	ALBEDO=c*a; ALPHA=a;
}
