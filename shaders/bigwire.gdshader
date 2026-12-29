shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
global uniform vec3 g_amb;
void fragment(){ float d=length(VERTEX); ALBEDO=g_amb*0.05; ALPHA=0.85*clamp(26.0/d,0.0,1.0)*(1.0-smoothstep(300.0,420.0,d)); }
