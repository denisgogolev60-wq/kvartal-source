shader_type spatial;
// ореол вокруг факела: виден издалека яркой точкой
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, fog_disabled, skip_vertex_transform, shadows_disabled;
uniform vec3 col=vec3(1.0,0.62,0.28); uniform float size=2.0; uniform float power=1.0; global uniform float g_time; global uniform vec4 g_fog; varying float k;
void vertex(){ vec3 c=(MODELVIEW_MATRIX*vec4(0.0,0.0,0.0,1.0)).xyz; float d=length(c); float s=max(size,d*0.011); k=power*(0.85+0.15*sin(g_time*71.0)*sin(g_time*43.0))*min(1.0,0.35+size/s)*exp(-d*g_fog.a*0.6)*smoothstep(0.5,4.0,d); VERTEX=c+vec3(VERTEX.xy*s*2.0,0.0)-normalize(c)*min(size*0.35,d*0.3); }
void fragment(){ vec2 q=(UV-0.5)*2.0; float r=length(q); float g=pow(max(1.0-r,0.0),3.2)*0.75+0.10*exp(-r*r*60.0)*6.0*0.25; float st=exp(-abs(q.y)*26.0)*pow(max(1.0-abs(q.x),0.0),4.0)*0.35; ALBEDO=col*(g+st)*k+vec3(0.5,0.45,0.4)*exp(-r*r*90.0)*k; }
