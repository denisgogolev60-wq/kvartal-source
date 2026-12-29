shader_type spatial;
// пятно света под фонарём, только ночью
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
global uniform float g_night; varying flat float bu;
void vertex(){ bu=INSTANCE_CUSTOM.a; vec4 v=MODELVIEW_MATRIX*vec4(VERTEX,1.0); v.xyz*=0.994; POSITION=PROJECTION_MATRIX*v; }
void fragment(){ float d=length(UV-0.5)*2.0; float a=pow(max(1.0-d,0.0),1.7); float f=1.0-smoothstep(300.0,700.0,-VERTEX.z); ALBEDO=vec3(1.0,0.66,0.34)*a*0.30*step(0.02,g_night)*step(bu,0.05)*f; }
