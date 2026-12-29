shader_type spatial;
// загруженная карта: цвет вершин (корень из линейного), COLOR.a — номер слоя текстуры
render_mode cull_disabled;
uniform sampler2DArray tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform sampler2D scorch_t : filter_linear, repeat_disable;
uniform vec4 rc[64];
uniform float has_tex = 0.0; uniform float dim = 1.0;
global uniform vec4 g_flash; global uniform float g_wet;
varying vec3 wp; varying vec3 wn; varying flat float la;
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz);
	la=floor(COLOR.a*255.0+0.5);
	if (la>0.5){ vec4 r=rc[int(la)-1]; UV=vec2(UV.x,1.0-UV.y)*r.xy+r.zw; }
}
void fragment(){
	vec3 c=COLOR.rgb*COLOR.rgb;
	if (la>0.5&&has_tex>0.5){ vec4 t=texture(tex,vec3(UV,la-1.0)); c*=t.rgb;
		//CUT if (t.a<0.45) discard;
	}
	vec4 n=texture(noise_t,(wp.xz+wp.yy*vec2(0.7,0.4))*0.045);
	c*=(0.86+0.26*n.r)*dim;
	if (wn.y>0.5){ vec2 s=texture(scorch_t,(wp.xz+768.0)/1536.0).rg; c=mix(c,vec3(0.33,0.31,0.28),s.g*0.6); c=mix(c,vec3(0.022,0.019,0.017),s.r*0.92); }
	if (!FRONT_FACING) c*=0.55;
	ALBEDO=c; ROUGHNESS=mix(0.88,0.35,g_wet*0.6*max(wn.y,0.0)); SPECULAR=0.3;
	if (g_flash.w>0.01){ vec3 fl=g_flash.xyz-wp; float fd=length(fl); EMISSION=c*vec3(1.0,0.60,0.27)*g_flash.w*max(dot(NORMAL,(VIEW_MATRIX*vec4(fl/max(fd,0.1),0.0)).xyz)*0.8+0.2,0.0)/(1.0+fd*fd*0.0011); }
}
