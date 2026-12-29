shader_type spatial;
// дороги, тротуары, площадки и разметка большого города. COLOR.a — вид покрытия/31
render_mode cull_back;
uniform sampler2DArray surf : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray nor : filter_linear_mipmap, repeat_enable;
uniform sampler2DArray tex_a : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform sampler2D scorch_t : filter_linear, repeat_disable;
uniform vec2 win;
global uniform vec4 g_flash; global uniform float g_wet; global uniform float g_snow; global uniform float g_night;
varying vec3 wp; varying vec3 wn; varying flat float kd;
const float LY[20]={18.0,19.0,20.0,21.0,22.0,12.0,16.0,24.0,17.0,11.0,25.0,17.0,23.0,20.0,20.0,20.0,20.0,15.0,15.0,20.0};
const float SC[20]={0.333,0.333,0.5,0.5,0.455,0.417,0.556,0.5,0.5,0.455,0.714,0.625,0.417,0.5,0.5,0.5,0.5,0.5,0.556,0.5};
const vec3 CL[20]={vec3(0.098,0.098,0.101),vec3(0.118,0.115,0.111),vec3(0.20,0.196,0.19),vec3(0.175,0.170,0.163),vec3(0.158,0.150,0.142),vec3(0.19,0.15,0.10),vec3(0.17,0.155,0.14),vec3(0.32,0.26,0.175),vec3(0.05,0.13,0.17),vec3(0.07,0.13,0.034),vec3(0.05,0.105,0.035),vec3(0.32,0.075,0.04),vec3(0.165,0.155,0.146),vec3(0.55,0.55,0.53),vec3(0.55,0.55,0.53),vec3(0.155,0.152,0.145),vec3(0.17,0.165,0.16),vec3(0.06,0.04,0.026),vec3(0.075,0.05,0.032),vec3(0.42,0.38,0.35)};
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=NORMAL; kd=floor(COLOR.a*31.0+0.5);
	vec4 v=MODELVIEW_MATRIX*vec4(VERTEX,1.0); float b=(kd==13.0||kd==14.0)?0.0034:(kd==2.0||kd==19.0||kd==3.0?0.0026:(kd==1.0||kd==5.0||kd==15.0?0.0016:0.0021)); v.xyz*=1.0-b; POSITION=PROJECTION_MATRIX*v;
}
void fragment(){
	int k=int(kd); vec2 p=wp.xz; float dist=length(wp-CAMERA_POSITION_WORLD); vec4 n1=texture(noise_t,p*0.013), n2=texture(noise_t,p*0.11), n3=texture(noise_t,p*0.9); vec3 N=normalize(wn); vec2 q=N.y<0.6?vec2(p.x+p.y,wp.y):p;
	float l=LY[k]; float sc=SC[k]; vec3 t=texture(surf,vec3(q*sc,l),-0.5).rgb*4.0; vec3 nt=texture(nor,vec3(q*sc,l)).xyz*2.0-1.0; float rough=0.88; vec3 c=CL[k];
	if (k<2){ // асфальт: трещины не повторяются, заплатки, масло
		mat2 R=mat2(vec2(0.8776,0.4794),vec2(-0.4794,0.8776)); vec3 t2=texture(surf,vec3(R*p*0.256,k==0?17.0:18.0)).rgb*4.0; float m=smoothstep(0.38,0.62,n1.g*0.7+n2.r*0.3); t=mix(mix(vec3(1.0),t,0.85),t2,m*0.8); t=mix(vec3(dot(t,vec3(0.33))),t,0.5);
		vec2 g=p*0.09+(n1.rg-0.5)*0.4; vec2 id=floor(g); vec2 f=abs(fract(g)-0.5); float h=fract(sin(dot(id,vec2(12.99,78.23)))*43758.5); float pt=step(0.90,h)*step(max(f.x*(1.0+h),f.y*1.4),0.40); c=mix(c,vec3(0.032),pt*0.6); c*=0.74+0.55*smoothstep(0.3,0.7,n1.r); c=mix(c,vec3(0.02),smoothstep(0.66,0.78,n2.b)*0.35); rough=0.84;
	} else if (k==13||k==14){ float wr=smoothstep(0.50,0.66,n3.r*0.6+n2.g*0.4)*(k==13?0.85:0.35)*(1.0-smoothstep(40.0,160.0,dist)*0.5); c=mix(c,k==13?vec3(0.075):vec3(0.08,0.12,0.04),wr); t=mix(vec3(1.0),t,0.25); rough=0.65; }
	else if (k==2){ c*=0.75+0.5*n3.g; t=mix(vec3(1.0),t,0.5); }
	else if (k==9){ float st=step(0.5,fract(dot(p,vec2(0.0,1.0))/11.0)); c*=0.86+0.28*st; }
	else if (k==18||k==17){ c*=0.6+0.8*n3.g; }
	else if (k==19){ t=vec3(1.0); rough=0.35; if (N.y<0.6) c=vec3(0.16,0.09,0.055); }
	else { c*=0.72+0.46*smoothstep(0.3,0.7,n1.r)+0.14*(n2.g-0.5); if (k==12) t=mix(vec3(dot(t,vec3(0.33))),t,0.5); }
	c*=clamp(t,0.15,2.6);
	float flat_=step(0.7,N.y); float pud=(k<5||k==12||k==15?1.0:0.0)*g_wet*flat_*smoothstep(0.50,0.62,n1.r*0.6+n2.b*0.3+0.12); rough=mix(rough,0.05,pud); rough=mix(rough,rough*0.6,g_wet); c*=1.0-0.45*g_wet; nt=mix(nt,vec3(0.0,0.0,1.0),pud);
	c*=0.86;
	vec2 su=(p-win+768.0)/1536.0; if (all(greaterThan(su,vec2(0.0)))&&all(lessThan(su,vec2(1.0)))){ vec2 s=texture(scorch_t,su).rg; float du=clamp(s.g*(0.6+0.9*n2.r),0.0,1.0), bu=clamp(s.r*(0.7+0.9*n2.g)-0.05,0.0,1.0); c=mix(c,texture(tex_a,vec3(p*0.4,6.0)).rgb*0.55,du*0.7); c=mix(c,texture(tex_a,vec3(p*0.35,4.0)).rgb*0.35,bu); }
	c=mix(c,vec3(0.75,0.78,0.82),g_snow*0.6*flat_); ALBEDO=c; ROUGHNESS=rough; SPECULAR=mix(0.25,0.55,g_wet); METALLIC=0.0; N=normalize(N+vec3(nt.x,0.0,-nt.y)*0.75*(1.0-smoothstep(60.0,200.0,dist))); NORMAL=normalize((VIEW_MATRIX*vec4(N,0.0)).xyz);
	if (g_flash.w>0.01){ vec3 fl=g_flash.xyz-wp; float fd=length(fl); EMISSION=c*vec3(1.0,0.60,0.27)*g_flash.w*max(dot(N,fl/max(fd,0.1))*0.8+0.2,0.0)/(1.0+fd*fd*0.0011); }
}
