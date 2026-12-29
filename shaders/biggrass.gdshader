shader_type spatial;
// real grass clumps kept in a square that travels with the camera
render_mode cull_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable; uniform sampler2DArray soil : source_color, filter_linear_mipmap, repeat_disable; uniform sampler2D hm : filter_nearest, repeat_disable; uniform vec2 win; uniform sampler2D scorch_t : filter_linear, repeat_disable;
uniform float span=48.0; uniform float city_size=1536.0; uniform vec3 eye;
global uniform vec3 g_amb; global uniform float g_time; global uniform vec4 g_blast0; global uniform vec4 g_blast1; global uniform vec4 g_blastp; global uniform float g_snow; global uniform float g_wet;
varying flat float kind; varying float hh; varying flat vec3 tn; varying vec3 up_v;
vec3 blast(vec3 w, vec4 b, float pw){ vec3 d=w-b.xyz; float r=length(d)+4.0; float t=g_time-b.w-r/300.0; if (t<0.0||t>6.0||pw<=0.0) return vec3(0.0); return normalize(vec3(d.x,0.0,d.z)+1e-4)*min(pw*1.6/r,1.0)*(exp(-t*1.2)*(0.6+0.4*cos(t*7.0))+0.4*exp(-t*6.0)); }
global uniform vec4 g_flash;
float gh(vec2 p){ vec2 f=clamp((p+vec2(9216.0,6912.0))/18.0,vec2(0.0),vec2(1023.99,767.99)); ivec2 i=ivec2(floor(f)); f-=vec2(i); float a=texelFetch(hm,i,0).r,b=texelFetch(hm,i+ivec2(1,0),0).r,c=texelFetch(hm,i+ivec2(0,1),0).r,e=texelFetch(hm,i+ivec2(1,1),0).r; return f.x+f.y<=1.0?a+(b-a)*f.x+(c-a)*f.y:e+(c-e)*(1.0-f.x)+(b-e)*(1.0-f.y); }
void vertex(){
	vec4 cu=INSTANCE_CUSTOM; vec2 b=MODEL_MATRIX[3].xz; vec2 p=mod(b-eye.xz,span)-span*0.5+eye.xz; vec2 u=(p-win)/city_size+0.5; vec2 su=(p+vec2(9216.0,6912.0))/4608.0; vec2 so=clamp(floor(su),vec2(0.0),vec2(3.0,2.0)); vec3 sm=textureLod(soil,vec3(su-so,so.x+so.y*4.0),1.0).rgb; float gy_=gh(p);
	float bd=0.0; vec4 s=vec4(-1.0); vec4 sc=textureLod(scorch_t,u,0.0); vec4 n1=textureLod(noise_t,p*0.013,0.0), n2=textureLod(noise_t,p*0.11,0.0);
	float worn=smoothstep(0.62,0.78,n1.g+n2.g*0.22-0.08);
	float ok=smoothstep(0.004,0.014,sm.g-max(sm.r,sm.b)*1.04+(n2.r-0.5)*0.008)*step(worn,0.6)*step(max(sc.r,sc.g),0.22);
	float d=distance(p,eye.xz); float far=1.0-smoothstep(span*0.34,span*0.5,d+cu.y*span*0.08); far*=1.0-smoothstep(0.46,0.70,max(eye.y-gh(eye.xz),0.0)/length(vec2(d,max(eye.y-gh(eye.xz),0.0))+1e-3)); // from straight above flat cards read as crosses
	float wild=smoothstep(0.52,0.66,n1.b*0.7+n2.b*0.3)+smoothstep(0.45,0.85,bd)*0.8+smoothstep(-0.9,-0.35,s.r)*0.35; // uncut patches, by walls and kerbs
	kind=cu.z<0.16*wild?(cu.w<0.55?1.0:3.0):(cu.w>0.80&&n2.r>0.52?2.0:0.0);
	float h=ok*far*(kind==1.0||kind==3.0?0.62+0.5*cu.y:0.42+0.34*cu.y+0.25*wild)*(0.80+0.5*n2.b);
	vec3 v=mat3(MODEL_MATRIX)*VERTEX; v.xz*=0.75+0.5*h; v.y*=h; hh=UV.y;
	vec3 w=vec3(p.x,gy_-0.02,p.y); float k=(1.0-UV.y)*h; vec3 bl=blast(w,g_blast0,g_blastp.x)+blast(w,g_blast1,g_blastp.y);
	v.xz+=vec2(sin(g_time*1.7+p.x*0.5+p.y*0.3)+0.5*sin(g_time*4.1+p.x*2.0),cos(g_time*1.3+p.y*0.4))*0.035*k+bl.xz*k*0.55; v.y*=1.0-0.6*min(length(bl),1.0);
	w=h<0.02?vec3(p.x,gy_-2.0,p.y):w+v; VERTEX=(inverse(MODEL_MATRIX)*vec4(w,1.0)).xyz; UV.x=(UV.x*0.992+0.004+kind)*0.25;
	tn=vec3(1.0)*(0.80+0.45*n1.r)*(0.9+0.25*cu.y); tn=mix(tn,tn*vec3(1.30,1.08,0.70),smoothstep(0.45,0.8,n1.b)*0.15); up_v=(VIEW_MATRIX*vec4(normalize(vec3((cu.x-0.5)*0.5,1.0,(cu.y-0.5)*0.5)),0.0)).xyz;
}
void fragment(){
	vec4 t=texture(tex,UV,-0.5); ALPHA=t.a; ALPHA_SCISSOR_THRESHOLD=0.32;
	vec3 c=t.rgb*tn; float g=dot(c,vec3(0.3,0.6,0.1)); c=mix(c,vec3(g)*vec3(1.0,1.16,0.62),0.45); c=mix(c,vec3(0.75,0.78,0.82),g_snow*0.7);
	c=mix(c,vec3(0.085,0.100,0.042)*tn*1.1,0.62); ALBEDO=c*vec3(0.62,0.70,0.60)*mix(1.0,0.78,smoothstep(0.6,1.0,hh))*(1.0-0.3*g_wet); NORMAL=normalize(up_v); ROUGHNESS=0.9; SPECULAR=0.06; BACKLIGHT=c*vec3(0.9,1.0,0.4)*0.18*(1.0-hh);
	if (g_flash.w>0.01){ vec3 fp_=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz; vec3 fl_=g_flash.xyz-fp_; float fd_=length(fl_); float fn_=dot(normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz),fl_/max(fd_,0.1)); EMISSION+=ALBEDO*vec3(1.0,0.60,0.27)*g_flash.w*max(fn_*0.8+0.2,0.0)/(1.0+fd_*fd_*0.0011); }
}
