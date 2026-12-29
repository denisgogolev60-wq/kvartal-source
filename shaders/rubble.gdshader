shader_type spatial;
// груды обломков: крупные и мелкие куски бетона, кирпич, пыль между ними. Рисунок считается сам, без текстур, поэтому резок вблизи
render_mode cull_back;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
global uniform vec3 g_amb; global uniform float g_wet; global uniform float g_snow; global uniform vec4 g_flash;
uniform float earth=0.0; varying float dep; varying vec3 wp; varying vec3 wn;
vec2 h22(vec2 p){ vec3 a=fract(p.xyx*vec3(0.1031,0.1030,0.0973)); a+=dot(a,a.yzx+33.33); return fract((a.xx+a.yz)*a.zy); }
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize(transpose(inverse(mat3(MODEL_MATRIX)))*NORMAL); dep=COLOR.r; }
// куски: xy — наклон грани, z — расстояние до щели, w — номер
vec4 frag_(vec2 p){ vec2 c=floor(p), f=p-c; float a=9.0, b=9.0; vec2 id=vec2(0.0), r0=vec2(0.0); for (int j=-1;j<=1;j++) for (int i=-1;i<=1;i++){ vec2 o=vec2(float(i),float(j)); vec2 h=h22(c+o); vec2 r=o+0.15+h*0.7-f; float d=max(abs(r.x*0.86+r.y*0.5),abs(r.y*0.86-r.x*0.5))+0.25*dot(r,r); if (d<a){ b=a; a=d; id=c+o; r0=r; } else if (d<b) b=d; } vec2 h=h22(id+7.7); return vec4((h-0.5)*1.5,b-a,h.x*0.61+h.y*0.39); }
void fragment(){
	vec3 N=normalize(wn); float dist=length(wp-CAMERA_POSITION_WORLD); vec2 p=wp.xz+wp.y*vec2(0.55,0.35); vec4 n=texture(noise_t,p*0.05), n2=texture(noise_t,p*0.7); p+=(n2.rg-0.5)*0.10;
	vec4 A=frag_(p*1.15), B=frag_(p*3.7+9.0), D=frag_(p*11.0+3.0); float big_=step(0.42,A.w); float k1=1.0-smoothstep(60.0,190.0,dist), k2=1.0-smoothstep(18.0,60.0,dist);
	vec4 S=big_>0.5?A:B; float gap=smoothstep(0.0,big_>0.5?0.10:0.16,S.z); float t=fract(S.w*7.31);
	vec3 con=mix(vec3(0.21,0.205,0.195),vec3(0.36,0.35,0.33),fract(S.w*13.7)); vec3 c=con; c=mix(c,vec3(0.27,0.125,0.085)*(0.7+0.6*fract(S.w*3.1)),step(0.74,t)*(1.0-big_)); c=mix(c,vec3(0.10,0.095,0.09),step(0.93,t)); c=mix(c,vec3(0.44,0.41,0.34),step(0.60,t)*step(t,0.66));
	c*=0.80+0.4*n2.b; c=mix(c,c*(0.75+0.5*D.w),0.6*k2);
	vec3 dust=vec3(0.27,0.255,0.23)*(0.75+0.5*n2.g); c=mix(dust*0.45,c,mix(1.0,gap,k1)); c=mix(c,dust,smoothstep(0.48,0.75,n.g*0.7+n2.r*0.3)*0.75); c=mix(c,vec3(0.24,0.23,0.21),(1.0-k1)*0.35);
	if (earth>0.5){ vec3 e=mix(vec3(0.075,0.062,0.050),vec3(0.17,0.145,0.115),n2.r*0.6+D.w*0.4)*mix(0.45,1.15,smoothstep(0.03,0.16,dep)); e*=mix(1.0,0.55+0.6*smoothstep(0.0,0.2,D.z),k2); c=mix(e,c*0.7,step(0.80,fract(S.w*5.7))*gap*smoothstep(0.06,0.13,dep)); }
	vec2 tl=S.xy*k1*0.75*gap+D.xy*0.30*k2; vec3 nn=normalize(N+vec3(tl.x,0.0,tl.y));
	c=mix(c,vec3(0.78,0.80,0.84),g_snow*0.7*smoothstep(0.5,0.9,nn.y)); ALBEDO=c*(1.0-0.3*g_wet); ROUGHNESS=mix(0.95,0.6,g_wet); SPECULAR=0.2; AO=mix(1.0,0.45+0.55*gap,k1); NORMAL=normalize((VIEW_MATRIX*vec4(nn,0.0)).xyz);
	if (g_flash.w>0.01){ vec3 fl_=g_flash.xyz-wp; float fd_=length(fl_); EMISSION+=ALBEDO*vec3(1.0,0.60,0.27)*g_flash.w*max(dot(nn,fl_/max(fd_,0.1))*0.8+0.2,0.0)/(1.0+fd_*fd_*0.0011); }
}
