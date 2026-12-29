shader_type spatial;
// сетка-рабица: вблизи видна проволока, вдали лёгкая дымка
render_mode cull_disabled, depth_draw_never, shadows_disabled;
global uniform vec3 g_amb;
void fragment(){ vec2 d=vec2(UV.x+UV.y,UV.x-UV.y)*11.0; vec2 e=0.5-abs(fract(d)-0.5); vec2 w=fwidth(d); vec2 l=(1.0-smoothstep(vec2(0.05),vec2(0.05)+w,e))*min(vec2(1.0),0.16/max(w,vec2(0.16))); float a=max(l.x,l.y); a=mix(a,0.17,smoothstep(0.5,1.2,max(w.x,w.y))); ALBEDO=vec3(0.30,0.31,0.31); ROUGHNESS=0.5; ALPHA=a; }
