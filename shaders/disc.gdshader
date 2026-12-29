shader_type spatial;
// размытый на оборотах винт
render_mode cull_disabled, depth_draw_never, blend_mix;
uniform float blades=2.0; uniform float spin=1.0; global uniform float g_time; global uniform vec3 g_amb; varying vec2 q;
void vertex(){ q=UV*2.0-1.0; }
void fragment(){ float r=length(q); float a=atan(q.y,q.x); float w=0.5+0.5*sin(a*blades+g_time*23.0); float w2=0.5+0.5*sin(a*blades*2.0-g_time*9.0); float m=smoothstep(1.0,0.965,r)*smoothstep(0.06,0.18,r); float tip=smoothstep(0.90,0.94,r)*smoothstep(0.99,0.96,r); ALBEDO=mix(vec3(0.045,0.042,0.04),vec3(0.42,0.36,0.16),tip*0.5); ROUGHNESS=0.45; ALPHA=m*spin*(0.10+0.20*pow(w,3.0)+0.08*pow(w2,4.0)+0.05*tip)*(1.15-r*0.5); }
