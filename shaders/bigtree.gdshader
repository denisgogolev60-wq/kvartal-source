shader_type spatial;
// distant trees: photographs of the high-poly tree from 8 sides x 2 elevations, relit through their normals
render_mode cull_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D tex_n : filter_linear_mipmap, repeat_disable;
global uniform vec3 g_amb; global uniform float g_time; global uniform vec4 g_blast0; global uniform vec4 g_blast1; global uniform vec4 g_blastp; global uniform float g_snow;
uniform vec2 lod=vec2(-1.0,1e6); uniform vec4 sp[5];
varying flat vec4 vv; varying flat float burn; varying flat float wph; varying vec3 bx; varying vec3 by; varying vec3 bz; varying vec2 q; 
float bl(vec3 w, vec4 b, float pw, vec3 r){ vec3 d=w-b.xyz; float l=length(d)+4.0; float t=g_time-b.w-l/300.0; if (t<0.0||t>6.0||pw<=0.0) return 0.0; return dot(normalize(vec3(d.x,0.0,d.z)+1e-4),r)*min(pw/l,1.0)*(exp(-t*1.3)*cos(t*5.5)+0.35*exp(-t*6.0)); }
global uniform vec4 g_flash;
void vertex(){
	vec3 o=MODEL_MATRIX[3].xyz; float sc=length(MODEL_MATRIX[1].xyz); vec3 up=MODEL_MATRIX[1].xyz/sc; vec3 fx=normalize(MODEL_MATRIX[0].xyz), fz=normalize(MODEL_MATRIX[2].xyz);
	vec4 S_=sp[int(clamp(floor(COLOR.r*8.0+0.5),0.0,4.0))]; float top=S_.g*32.0, size=S_.b*32.0; VERTEX.xy*=size; vec3 mid=o+up*top*0.5*sc; vec3 d=CAMERA_POSITION_WORLD-mid; float ld=distance(o,CAMERA_POSITION_WORLD); d=normalize(d);
	float el=dot(d,up); float a=atan(dot(d,fx),dot(d,fz))/6.28318*8.0+8.0;
	vec3 r=normalize(cross(up,d)+vec3(1e-5)); float hi=step(0.46,el); vec3 u=hi>0.5?normalize(cross(d,r)):up;
	vec2 p=vec2(VERTEX.x,VERTEX.y);
	vec3 w=hi>0.5?mid+(r*p.x+u*(p.y-size*0.5))*sc:o+(r*p.x+up*p.y)*sc;
	float k=clamp(p.y/size,0.0,1.0); w+=r*(bl(o,g_blast0,g_blastp.x,r)+bl(o,g_blast1,g_blastp.y,r))*k*k*size*0.32; w+=r*sin(g_time*1.1+o.x)*0.05*k;
	if (ld<lod.x||ld>=lod.y) w=o+vec3(0.0,-3.0,0.0);
	VERTEX=(inverse(MODEL_MATRIX)*vec4(w,1.0)).xyz;
	vv=vec4(floor(a),smoothstep(0.3,0.7,fract(a)),floor(S_.r*8.0+0.5)*2.0+hi,0.0); q=clamp(UV,0.004,0.996);
	mat3 vm=mat3(VIEW_MATRIX); bx=vm*r; by=vm*u; bz=normalize(cross(bx,by)); burn=COLOR.a; wph=fract((o.x*0.37+o.z*0.21)*0.31);
}
void fragment(){
	vec2 a=(vec2(mod(vv.x,8.0),vv.z)+q)/vec2(8.0,10.0), b=(vec2(mod(vv.x+1.0,8.0),vv.z)+q)/vec2(8.0,10.0);
	vec4 t=mix(texture(tex,a,-0.7),texture(tex,b,-0.7),vv.y); vec3 n=mix(texture(tex_n,a).xyz,texture(tex_n,b).xyz,vv.y)*2.0-1.0;
	float mip=clamp(length(fwidth(q))*320.0*0.5-0.5,0.0,3.0);
	ALPHA=t.a*(1.0+0.25*mip); ALPHA_SCISSOR_THRESHOLD=0.42;
	vec2 s=(q-vec2(0.5,0.45))*2.0; vec3 N=normalize(vec3(n.xy*0.8+vec2(s.x,-s.y)*0.55+vec2(0.0,0.25),max(n.z,0.15)));
	NORMAL=normalize(bx*N.x+by*N.y+bz*N.z);
	vec3 c=t.rgb*(0.82+0.36*fract(wph*7.13)); c=mix(c,c*vec3(1.16,1.02,0.78),fract(wph*3.7)*0.7); c=mix(c,vec3(0.02),burn); c=mix(c,vec3(0.75,0.78,0.82),g_snow*0.4);
	c=mix(c,vec3(dot(c,vec3(0.3,0.6,0.1))),0.22); c*=vec3(0.66,0.76,0.70); ALBEDO=c; ROUGHNESS=0.9; SPECULAR=0.05; BACKLIGHT=c*vec3(0.95,1.0,0.5)*0.34; EMISSION=c*g_amb*0.10;
	if (g_flash.w>0.01){ vec3 fp_=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz; vec3 fl_=g_flash.xyz-fp_; float fd_=length(fl_); float fn_=dot(normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz),fl_/max(fd_,0.1)); EMISSION+=ALBEDO*vec3(1.0,0.60,0.27)*g_flash.w*max(fn_*0.8+0.2,0.0)/(1.0+fd_*fd_*0.0011); }
}
