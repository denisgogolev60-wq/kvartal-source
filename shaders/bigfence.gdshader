shader_type spatial;
// заборы: бетон, доски, профлист, сетка, ворота. COLOR.r — оттенок, a — вид/31, UV в метрах
render_mode cull_disabled;
uniform sampler2DArray surf : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray nor : filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
global uniform vec4 g_flash; global uniform float g_wet;
varying vec3 wp; varying vec3 wn; varying flat float kd; varying flat float tn;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=NORMAL; kd=floor(COLOR.a*31.0+0.5); tn=COLOR.r; }
void fragment(){
	float dist=length(wp-CAMERA_POSITION_WORLD); vec3 N=normalize(wn); if (dot(N,wp-CAMERA_POSITION_WORLD)>0.0) N=-N; vec2 q=UV; float n=texture(noise_t,vec2(wp.x+wp.z,wp.y)*0.17).r; float l=1.0; float sc=0.4; vec3 c; float rough=0.85;
	if (kd<27.5){ c=vec3(0.30,0.29,0.27); q*=0.4; vec2 g=abs(fract(UV*vec2(0.8,1.6))-0.5); c*=1.0-0.22*smoothstep(0.42,0.49,max(g.x,g.y)); }
	else if (kd<28.5){ l=5.0; q=UV.yx*0.5; c=tn<0.3?vec3(0.13,0.085,0.055):(tn<0.55?vec3(0.20,0.18,0.16):(tn<0.75?vec3(0.06,0.13,0.075):vec3(0.16,0.055,0.035))); float e=fract(UV.x/0.13); float w=fwidth(UV.x/0.13); c*=mix(1.0,0.45,smoothstep(0.90-w,0.92,e)*(1.0-smoothstep(0.3,1.2,w))); }
	else{ l=4.0; q=UV*0.5; c=tn<0.25?vec3(0.22,0.045,0.03):(tn<0.5?vec3(0.04,0.115,0.06):(tn<0.7?vec3(0.32,0.33,0.34):(tn<0.85?vec3(0.045,0.08,0.16):vec3(0.13,0.07,0.045)))); rough=0.45; float s=sin(UV.x*31.4); float w=fwidth(UV.x*5.0); c*=1.0+0.16*s*(1.0-smoothstep(0.2,0.8,w)); }
	if (kd<29.5||kd>30.5) c*=mix(vec3(1.0),clamp(texture(surf,vec3(q,l)).rgb*4.0,0.3,2.0),0.7*(1.0-smoothstep(60.0,200.0,dist)));
	c*=0.72+0.5*n; c*=0.80; ALBEDO=c*(1.0-0.3*g_wet); ROUGHNESS=rough; SPECULAR=0.25; NORMAL=normalize((VIEW_MATRIX*vec4(N,0.0)).xyz);
	if (g_flash.w>0.01){ vec3 fl=g_flash.xyz-wp; float fd=length(fl); EMISSION=c*vec3(1.0,0.60,0.27)*g_flash.w*max(dot(N,fl/max(fd,0.1))*0.8+0.2,0.0)/(1.0+fd*fd*0.0011); }
}
