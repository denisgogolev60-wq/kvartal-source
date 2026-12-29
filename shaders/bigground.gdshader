shader_type spatial;
// земля большого города: издалека общий план с дорогами, вблизи трава, грунт, лес, поле и мощение по маскам
uniform sampler2DArray soil : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2DArray splat : filter_linear_mipmap, repeat_disable;
uniform sampler2DArray surf : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray nor : filter_linear_mipmap, repeat_enable;
uniform sampler2DArray tex_a : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform sampler2D scorch_t : filter_linear, repeat_disable;
uniform vec2 win; uniform float flat_=0.0;
global uniform vec4 g_flash; global uniform float g_wet; global uniform float g_snow;
varying vec3 wp; varying vec3 wn; varying flat float ly;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=NORMAL; ly=floor(COLOR.r*16.0+0.5); }
vec3 rel(vec2 u,float l){ vec3 t=texture(surf,vec3(u,l),-0.6).rgb*4.0; return max(mix(vec3(1.0),t,1.25),vec3(0.08)); }
vec3 nrm(vec2 u,float l){ return texture(nor,vec3(u,l)).xyz; }
void fragment(){
	vec2 p=wp.xz; vec3 V=wp-CAMERA_POSITION_WORLD; float dist=length(V); vec4 n1=texture(noise_t,p*0.013), n2=texture(noise_t,p*0.11);
	vec3 c; float fw=0.0; float rough=0.93; vec3 gn=vec3(0.5,0.5,1.0);
	if (ly>15.0){ // поля за городом
		vec2 q=mat2(vec2(0.94,0.34),vec2(-0.34,0.94))*p/vec2(430.0,260.0)+(texture(noise_t,p*0.0007).rg-0.5)*0.6; vec2 id=floor(q); vec2 f=abs(fract(q)-0.5); float h=fract(sin(dot(id,vec2(12.9898,78.233)))*43758.5453);
		c=h<0.35?vec3(0.085,0.105,0.040):(h<0.55?vec3(0.15,0.135,0.070):(h<0.75?vec3(0.095,0.080,0.050):vec3(0.055,0.080,0.030))); c*=0.75+0.5*texture(noise_t,p*0.004).g; c=mix(c,vec3(0.025,0.040,0.017),smoothstep(0.458,0.475,max(f.x,f.y)));
	} else {
		vec2 u=(p+vec2(9216.0,6912.0))/4608.0; vec2 o=vec2(mod(ly,4.0),floor(ly/4.0)); u=clamp(u-o,0.0004,0.9996); vec3 s=texture(soil,vec3(u,ly)).rgb; c=s; float w=(1.0-smoothstep(220.0,620.0,dist))*(1.0-flat_);
		if (w>0.005){
			vec3 sp=texture(splat,vec3(u,ly)).rgb; float fld=smoothstep(0.62,0.9,min(sp.r,min(sp.g,sp.b))); sp*=1.0-fld; fw=fld*w; float nz=(n2.r*0.6+texture(noise_t,p*0.43).g*0.4-0.5)*1.5;
			float di=smoothstep(0.38,0.62,sp.r+nz)*(1.0-fld), pv=smoothstep(0.38,0.62,sp.g+nz)*(1.0-fld), fo=smoothstep(0.38,0.62,sp.b+nz)*(1.0-fld); float m1=smoothstep(0.42,0.6,n1.r), m2=smoothstep(0.35,0.7,n2.g);
			mat2 R=mat2(vec2(0.765,0.644),vec2(-0.644,0.765)); vec3 rg=mix(rel(p*0.323,10.0),rel(R*p*0.385,11.0),m1);
			vec3 k=rg*mix(vec3(0.105,0.135,0.038),vec3(0.15,0.155,0.058),m2); gn=mix(nrm(p*0.323,10.0),nrm(R*p*0.385,11.0),m1);
			if (pv>0.01){ float m3=smoothstep(0.45,0.6,n1.g); k=mix(k,mix(rel(p*0.455,16.0)*vec3(0.27,0.262,0.245),rel(p*0.25,17.0)*vec3(0.17,0.166,0.162),m3),pv); gn=mix(gn,mix(nrm(p*0.455,16.0),nrm(p*0.25,17.0),m3),pv); }
			if (di>0.01){ k=mix(k,mix(rel(p*0.417,12.0)*vec3(0.125,0.085,0.049),rel(p*0.312,13.0)*vec3(0.19,0.14,0.075),m1),di); gn=mix(gn,nrm(p*0.417,12.0),di); }
			if (fo>0.01){ k=mix(k,mix(rel(p*0.37,14.0)*vec3(0.095,0.088,0.046),rg*vec3(0.075,0.105,0.032),smoothstep(0.4,0.56,n1.b)),fo); gn=mix(gn,nrm(p*0.37,14.0),fo); }
			if (fld>0.01){ k=mix(k,s*mix(rel(p*0.435,15.0),rg,0.55),fld); }
			vec3 mt_=textureLod(soil,vec3(u,ly),3.0).rgb; k=k*0.75+mt_*0.25*clamp(dot(k,vec3(5.0)),0.4,1.6); k*=0.82+0.36*n1.g;
			c=mix(c,k,w); gn=mix(vec3(0.5,0.5,1.0),gn,w); rough=mix(rough,0.86,pv*w);
			float pud=pv*g_wet*smoothstep(0.50,0.62,n1.r*0.6+n2.b*0.3+0.12); rough=mix(rough,0.06,pud*w); c*=1.0-0.4*g_wet;
		}
		float lg=dot(c,vec3(0.3,0.6,0.1)); c=mix(vec3(lg),c,0.88)*mix(vec3(0.74,0.72,0.74),vec3(0.50,0.51,0.54),smoothstep(0.10,0.26,lg)); c*=1.0-0.45*fw*smoothstep(0.20,0.42,lg);
	}
	vec2 su=(p-win+768.0)/1536.0; if (all(greaterThan(su,vec2(0.0)))&&all(lessThan(su,vec2(1.0)))){ vec2 sc=texture(scorch_t,su).rg; float du=clamp(sc.g*(0.6+0.9*n2.r),0.0,1.0), bu=clamp(sc.r*(0.7+0.9*n2.g)-0.05,0.0,1.0); c=mix(c,texture(tex_a,vec3(p*0.4,6.0)).rgb*0.55,du*0.7); c=mix(c,texture(tex_a,vec3(p*0.35,4.0)).rgb*0.35,bu); }
	ALBEDO=c; ROUGHNESS=rough; SPECULAR=mix(0.2,0.55,g_wet); vec3 nt=gn*2.0-1.0; vec3 N=normalize(normalize(wn)+vec3(nt.x,0.0,-nt.y)*0.8); NORMAL=normalize((VIEW_MATRIX*vec4(N,0.0)).xyz);
	if (g_flash.w>0.01){ vec3 fl=g_flash.xyz-wp; float fd=length(fl); EMISSION=c*vec3(1.0,0.60,0.27)*g_flash.w*max(dot(N,fl/max(fd,0.1))*0.8+0.2,0.0)/(1.0+fd*fd*0.0011); }
}
