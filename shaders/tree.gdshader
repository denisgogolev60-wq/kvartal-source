shader_type spatial;
render_mode cull_disabled;
uniform sampler2D tex_n : filter_linear_mipmap, repeat_disable;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
global uniform vec3 g_amb; global uniform float g_time; global uniform vec4 g_blast0; global uniform vec4 g_blast1; global uniform vec4 g_blastp; global uniform float g_snow;
uniform vec2 lod=vec2(-1.0,1e6);
varying flat float burn; varying flat float wph; varying vec3 vn;
vec3 blast(vec3 w, vec4 b, float pw){
	vec3 d=w-b.xyz; float r=length(d)+4.0; float t=g_time-b.w-r/300.0;
	if (t<0.0||t>6.0||pw<=0.0) return vec3(0.0);
	float a=min(pw/r,1.0); return normalize(vec3(d.x,0.0,d.z)+1e-4)*a*(exp(-t*1.3)*cos(t*5.5)*1.0+0.35*exp(-t*6.0));
}
global uniform vec4 g_flash;
void vertex(){
	vec4 w=MODEL_MATRIX*vec4(VERTEX,1.0); vec3 o=MODEL_MATRIX[3].xyz; float s=COLOR.a;
	float ph=o.x*0.37+o.z*0.21;
	vec3 m=vec3(sin(g_time*1.1+ph)+0.5*sin(g_time*2.3+ph*1.7),0.0,cos(g_time*0.9+ph))*0.05*s;
	m+=vec3(sin(g_time*4.0+w.x*2.0+w.y),cos(g_time*3.3+w.z*2.0),sin(g_time*3.7+w.y*2.0))*0.02*s;
	vec3 bl=blast(o,g_blast0,g_blastp.x)+blast(o,g_blast1,g_blastp.y);
	m+=bl*s*VERTEX.y*0.42; m.y-=dot(bl,bl)*s*VERTEX.y*0.12;
	w.xyz+=m;
	VERTEX=(inverse(MODEL_MATRIX)*w).xyz; float ld=distance(o,CAMERA_POSITION_WORLD); if (lod.y<1e5&&(ld<lod.x||ld>=lod.y)) VERTEX=vec3(0.0,-3.0,0.0);
	vn=normalize((MODELVIEW_MATRIX*vec4(NORMAL,0.0)).xyz); burn=INSTANCE_CUSTOM.a; wph=fract(ph*0.31);
}
void fragment(){
	vec4 t=texture(tex,UV,-0.6); bool leaf=UV.x<0.752;
	vec3 dx=dFdx(VERTEX), dy=dFdy(VERTEX); vec2 ux=dFdx(UV), uy=dFdy(UV);
	vec3 gn=normalize(cross(dx,dy)); float face=abs(dot(gn,normalize(VERTEX)));
	float mip=clamp(length(ux)*512.0*4.0-1.0,0.0,3.0);
	ALPHA=leaf?t.a*(1.0+mip*0.22)*smoothstep(0.06,0.34,face):1.0; ALPHA_SCISSOR_THRESHOLD=0.40;
	vec3 nt=texture(tex_n,UV).xyz*2.0-1.0;
	vec3 T=normalize(dx*uy.y-dy*ux.y+vec3(1e-6)); vec3 B=normalize(dx*uy.x-dy*ux.x+vec3(1e-6)); float sg=sign(ux.x*uy.y-ux.y*uy.x); T*=sg; B*=sg;
	vec3 vN=normalize(vn);
	NORMAL=leaf?normalize(vN+(T*nt.x+B*nt.y)*0.75):normalize(vN+(T*nt.x+B*nt.y)*0.9);
	vec3 c=t.rgb*COLOR.rgb;
	c*=0.82+0.36*fract(wph*7.13); c=mix(c,c*vec3(1.16,1.02,0.78),fract(wph*3.7)*0.7);
	c=mix(c,vec3(0.02),burn);
	c=mix(c,vec3(0.75,0.78,0.82),g_snow*0.55*step(0.2,NORMAL.y));
	float lg=dot(c,vec3(0.3,0.6,0.1)); if (leaf) c=mix(c,vec3(lg),0.22)*vec3(0.62,0.72,0.66); ALBEDO=c; ROUGHNESS=leaf?0.85:0.95; SPECULAR=leaf?0.07:0.1;
	if (leaf){ BACKLIGHT=c*vec3(0.95,1.0,0.45)*0.55; EMISSION=c*g_amb*0.30; }
	if (g_flash.w>0.01){ vec3 fp_=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz; vec3 fl_=g_flash.xyz-fp_; float fd_=length(fl_); float fn_=dot(normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz),fl_/max(fd_,0.1)); EMISSION+=ALBEDO*vec3(1.0,0.60,0.27)*g_flash.w*max(fn_*0.8+0.2,0.0)/(1.0+fd_*fd_*0.0011); }
}
