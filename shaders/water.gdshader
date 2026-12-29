shader_type spatial;
// river: opaque, sky mirrored by fresnel, two layers of drifting ripples. UV.x across in metres from the bank, UV.y along
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
global uniform vec3 g_amb; global uniform vec3 g_sun_dir; global uniform vec3 g_sun_col; global uniform float g_time; global uniform vec4 g_blast0; global uniform vec4 g_blast1; global uniform vec4 g_blastp;
varying vec3 wp;
float ring(vec4 b,float pw){ float t=g_time-b.w; if (pw<=0.0||t<0.0||t>9.0) return 0.0; float r=distance(wp.xz,b.xz); float f=r-t*11.0; return exp(-f*f*0.02)*sin(f*1.1+3.0*texture(noise_t,wp.xz*0.05).r)*(0.4+1.2*texture(noise_t,wp.xz*0.021).g)*clamp(pw*0.22/(r+6.0),0.0,0.8)*(1.0-t/9.0); }
global uniform vec4 g_flash;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
	vec2 p=wp.xz; float far=smoothstep(30.0,500.0,distance(wp,CAMERA_POSITION_WORLD));
	vec4 a=texture(noise_t,p*vec2(0.018,0.034)+vec2(g_time*0.010,g_time*0.004)), b=texture(noise_t,p*vec2(0.075,0.12)+vec2(g_time*0.030,-g_time*0.017)), c=texture(noise_t,p*0.41+vec2(-g_time*0.05,g_time*0.06));
	vec2 g=(a.rg-0.5)*0.10+(b.gb-0.5)*0.13*(1.0-far*0.75)+(c.rb-0.5)*0.12*(1.0-smoothstep(10.0,160.0,distance(wp,CAMERA_POSITION_WORLD))); float rg=ring(g_blast0,g_blastp.x)+ring(g_blast1,g_blastp.y); g+=vec2(rg*0.35);
	float calm=smoothstep(0.35,0.65,a.b); g*=mix(0.45,1.25,calm);
	vec3 N=normalize(vec3(g.x,1.0,g.y)); vec3 V=normalize(wp-CAMERA_POSITION_WORLD); vec3 r=reflect(V,N); r.y=abs(r.y);
	float F=0.025+0.975*pow(1.0-clamp(-dot(V,N),0.0,1.0),5.0);
	vec3 sky=mix(g_amb*1.75,g_amb*vec3(0.62,0.86,1.22),smoothstep(0.02,0.6,r.y));
	float bank=smoothstep(0.0,mix(0.16,0.34,far),r.y+(b.r-0.5)*0.05); sky=mix(g_amb*vec3(0.20,0.24,0.17),sky,mix(bank,1.0,far*0.5));
	float edge=UV.x; vec3 deep=vec3(0.030,0.045,0.034)*(0.8+0.5*a.r), sh=vec3(0.115,0.105,0.065); vec3 body=mix(sh,deep,smoothstep(0.0,7.0,edge+(b.r-0.5)*2.0)); body=mix(body,vec3(0.072,0.118,0.130)*(0.85+0.4*a.r),smoothstep(120.0,500.0,distance(wp,CAMERA_POSITION_WORLD))*smoothstep(0.02,0.25,-V.y)); body=mix(body,vec3(0.105,0.165,0.180),smoothstep(700.0,3000.0,distance(wp,CAMERA_POSITION_WORLD))*0.9);
	float foam=smoothstep(0.9,0.0,edge-0.2+(c.r-0.5)*1.2)*0.35*step(0.5,c.g+0.1)+smoothstep(0.35,0.8,abs(rg)*(0.4+1.2*b.g))*0.28; 
	foam*=1.0-smoothstep(120.0,420.0,distance(wp,CAMERA_POSITION_WORLD));
	float sp=pow(max(dot(r,g_sun_dir),0.0),mix(420.0,140.0,far)); sp*=1.0-0.85*smoothstep(500.0,1200.0,distance(wp,CAMERA_POSITION_WORLD))*smoothstep(0.6,0.9,-V.y);
	ALBEDO=mix(body,vec3(0.55),foam); ROUGHNESS=0.6; SPECULAR=0.0; EMISSION=sky*F+g_sun_col*sp*mix(3.0,1.1,far)*step(0.02,g_sun_dir.y);
	if (g_flash.w>0.01){ vec3 fp_=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz; vec3 fl_=g_flash.xyz-fp_; float fd_=length(fl_); float fn_=dot(normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz),fl_/max(fd_,0.1)); EMISSION+=ALBEDO*vec3(1.0,0.60,0.27)*g_flash.w*max(fn_*0.8+0.2,0.0)/(1.0+fd_*fd_*0.0011); }
}
