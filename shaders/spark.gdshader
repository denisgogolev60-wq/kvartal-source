shader_type spatial;
// раскалённые искры и угольки: полёт считается в вершинном шейдере, штрих вытянут по скорости
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, fog_disabled, skip_vertex_transform, shadows_disabled;
global uniform float g_time; global uniform vec3 g_wind; global uniform vec4 g_fog;
varying flat vec3 hot; varying flat float glow; varying vec2 q;
vec3 at(vec3 p, vec3 v, float t, float k, float gy, float kind, float ph){
	float s=(1.0-exp(-k*t))/k; vec3 w=p+v*s;
	if (kind>0.5&&kind<1.5){ w+=g_wind*max(t-0.3,0.0)*0.9+vec3(sin(t*2.1+ph),0.0,cos(t*1.7+ph*1.7))*min(t,1.5)*0.7; w.y+=1.7*t+sin(t*3.0+ph)*0.35; return w; }
	w.y-=9.8/k*(t-s); float d=w.y-gy; if (d<0.0) w.y=gy+min(-d*0.22,1.1)*abs(sin(d*0.9+ph)); return w;
}
void vertex(){
	vec3 v=MODEL_MATRIX[0].xyz, a=MODEL_MATRIX[1].xyz, b=MODEL_MATRIX[2].xyz, p=MODEL_MATRIX[3].xyz; float t=g_time-a.x, f=t/max(a.z,0.01);
	q=UV*2.0-1.0; hot=vec3(0.0); glow=0.0;
	if (t<0.0||f>=1.0) VERTEX=vec3(0.0,0.0,1000.0);
	else {
		float ph=INSTANCE_CUSTOM.x*40.0; vec3 c=(VIEW_MATRIX*vec4(at(p,v,t,b.z,a.y,b.y,ph),1.0)).xyz; vec3 o=(VIEW_MATRIX*vec4(at(p,v,max(t-(b.y>0.5&&b.y<1.5?0.02:0.038),0.0),b.z,a.y,b.y,ph),1.0)).xyz;
		float px=max(-c.z,0.5)*0.0011; float w=max(b.x,px); glow=min(b.x/px,1.0); glow=mix(0.45,1.0,glow); vec3 d=c-o; float L=length(d); vec3 u=L>1e-4?d/L:vec3(0.0,1.0,0.0); vec3 r=cross(u,normalize(-c)); float rl=length(r); r=rl>0.05?r/rl:vec3(1.0,0.0,0.0); u=normalize(cross(normalize(-c),r));
		VERTEX=mix(o,c,UV.y)+u*q.y*w+r*q.x*w;
		float T=(1.0-f)*(0.75+0.5*INSTANCE_CUSTOM.y); if (b.y>0.5&&b.y<1.5) T*=0.62+0.38*sin(t*(7.0+ph*0.3)+ph);
		hot=b.y>1.5?vec3(0.55,0.75,1.0)*2.2*T:vec3(min(T*3.4,2.4),min(T*T*2.3,2.0),min(T*T*T*1.3,1.5)); glow*=exp(-length(c)*g_fog.a)*smoothstep(0.0,0.12,1.0-f)*step(0.4,-c.z);
	}
}
void fragment(){ float x=1.0-abs(q.x), y=1.0-pow(abs(q.y),4.0); ALBEDO=hot*(x*x*0.55+smoothstep(0.55,1.0,x))*y*glow; }
