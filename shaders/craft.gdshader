shader_type spatial;
// техника и боеприпасы. COLOR.rgb краска, COLOR.a материал (0 краска 1 металл 2 резина 3 стекло 4 лампа 5 сопло 6 пластик 7 полированный), UV метры вдоль/вокруг, UV2.x затенение, UV2.y 1 = обшивка 2 = кузов
render_mode cull_back;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform float span=3.0; uniform float heat=0.0; uniform float nose=0.0; uniform float soot=0.0; uniform vec3 soot_p=vec3(0.0); uniform float dust=0.0; uniform float lamp_on=0.0; uniform float seedv=0.0;
global uniform vec3 g_amb; global uniform float g_wet; global uniform float g_snow; global uniform vec4 g_flash; global uniform vec3 g_sun_dir;
varying vec3 lp; varying vec3 wn; varying vec3 wp; varying flat float mt;
void vertex(){ lp=VERTEX; wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz); mt=floor(COLOR.a*8.0); }
float ln(float x,float per,float w,float px){ float d=abs(fract(x/per+0.5)-0.5)*per; return (1.0-smoothstep(w,w+px,d))*clamp(w*2.2/px,0.0,1.0); }
void fragment(){
	vec3 c=COLOR.rgb*COLOR.rgb; float ao=UV2.x; float s=clamp(span/7.0,0.12,1.6); vec3 N=normalize(NORMAL);
	vec2 p=UV/s+seedv; vec4 a=texture(noise_t,p*0.31), b=texture(noise_t,p*1.27), f=texture(noise_t,p*5.3); vec4 st=texture(noise_t,vec2(UV.x*0.10,UV.y*1.7)/s);
	float metal=0.0, rough=0.55, spec=0.5; float sheen=1.0; float line=0.0; float wear=0.0; vec3 em=vec3(0.0); float fw=max(fwidth(UV.x),fwidth(UV.y))+1e-5;
	bool skin=UV2.y>0.5&&UV2.y<1.5; bool hull=UV2.y>1.5;
	if (mt<0.5){ // краска: пятна выгорания, потёки, сколы до металла
		c*=0.86+0.30*a.r; c=mix(c,c*vec3(1.08,1.04,0.94),a.g*0.5); c*=1.0-0.20*smoothstep(0.45,0.8,st.g);
		float edge=1.0-ao; wear=smoothstep(0.70,0.80,b.g*0.55+f.b*0.35+a.b*0.18); c=mix(c,vec3(0.30,0.30,0.29),wear*0.55); metal=wear*0.6; rough=mix(0.44,0.34,wear)+0.20*a.b; c*=0.90+0.20*f.r;
	} else if (mt<1.5){ metal=0.75; rough=0.42+0.2*b.r; c*=0.75+0.5*b.g; c=mix(c,vec3(0.16,0.075,0.035),smoothstep(0.66,0.8,a.g*0.6+b.b*0.4)*0.45); }
	else if (mt<2.5){ rough=0.92; spec=0.25; sheen=0.25; c*=0.7+0.6*b.r; c=mix(c,vec3(0.17,0.15,0.12),0.25+0.35*a.g*dust); }
	else if (mt<3.5){ rough=0.06; spec=0.8; sheen=2.4; c*=0.6; }
	else if (mt<4.5){ rough=0.15; spec=0.7; sheen=1.6; em=c*lamp_on*3.0; }
	else if (mt<5.5){ metal=0.7; rough=0.55; float hn=b.r*0.5+0.5; c=mix(c,vec3(0.20,0.11,0.07),a.b*0.5); c=mix(c,vec3(0.10,0.10,0.18),smoothstep(0.5,0.8,st.g)*0.4); em=vec3(2.6,0.62,0.10)*heat*hn*(0.03+0.97*pow(1.0-ao,1.5))+vec3(1.2,0.9,0.5)*heat*heat*(1.0-ao); sheen=0.5; }
	else if (mt<6.5){ rough=0.62+0.2*b.r; spec=0.35; c*=0.88+0.24*b.g; sheen=0.5; }
	else { metal=0.95; rough=0.18+0.18*b.r; sheen=1.4; }
	if (skin){ float pz=s*0.82; float w=clamp(s*0.0032,0.0006,0.004); line=ln(UV.x+0.17*s,pz,w,fw); float cell=floor((UV.x+0.17*s)/pz+0.5); float l2=ln(UV.y+cell*0.37*s,s*0.95,w,fw); line=max(line,l2*step(0.4,fract(cell*0.618)));
		vec2 rq=vec2(abs(abs(fract((UV.x+0.17*s)/pz+0.5)-0.5)*pz-w*6.0),(fract(UV.y/(s*0.075))-0.5)*s*0.075); float rv=(1.0-smoothstep(w*1.1,w*1.1+fw,length(rq)))*clamp(w*2.0/fw,0.0,1.0); c*=1.0-0.62*line; c=mix(c,c*0.55,rv*0.6); rough+=line*0.3;
		float grime=line==0.0?0.0:0.0; c*=1.0-0.16*smoothstep(w*22.0,0.0,abs(fract((UV.x+0.17*s)/pz+0.5)-0.5)*pz)*(0.4+a.r); }
	// грязь снизу, пыль сверху, копоть от старта
	if (dust>0.0){ sheen*=0.30; c=mix(vec3(dot(c,vec3(0.33))),c,1.45)*1.15; float low=clamp(1.15-lp.y*0.75+a.r*0.8-0.5,0.0,1.0); vec3 mud=vec3(0.17,0.145,0.11)*(0.8+0.4*b.r); c=mix(c,mud,low*0.80*dust*step(mt,2.5)*(0.55+0.45*f.g)); c=mix(c,mud*1.35,smoothstep(0.55,1.0,wn.y)*0.28*dust*(0.4+a.g)); c=mix(c,c*vec3(0.72,0.66,0.55),smoothstep(0.5,0.75,st.r)*0.35*dust); rough=mix(rough,0.92,low*0.8*dust); sheen*=1.0-low*0.85*dust; }
	float tail=skin?smoothstep(0.12*span,0.5*span,lp.z)*smoothstep(0.35,0.75,st.r)*0.40:0.0; c=mix(c,vec3(0.03,0.028,0.026),tail);
	if (soot>0.0){ float k=soot*smoothstep(3.4,0.5,distance(wp,soot_p)*(0.8+0.5*a.r)); c=mix(c,vec3(0.02,0.018,0.016)*(0.6+b.r),clamp(k,0.0,0.94)); rough=mix(rough,0.95,k); sheen*=1.0-k; }
	c*=mix(1.0,ao,0.72); 
	float sn=g_snow*smoothstep(0.5,0.8,wn.y+(a.r-0.5)*0.4)*step(0.5,dust); c=mix(c,vec3(0.8,0.83,0.88),sn);
	// мелкие вмятины обшивки
	float hh=(b.r*0.6+f.g*0.12)*s*0.010*(mt<1.5?1.0:0.35)-line*s*0.006; vec3 dpx=dFdx(VERTEX), dpy=dFdy(VERTEX); vec3 r1=cross(dpy,N), r2=cross(N,dpx); float det=dot(dpx,r1); if (abs(det)>1e-9){ vec3 g=sign(det)*(dFdx(hh)*r1+dFdy(hh)*r2); vec3 n2=normalize(abs(det)*N-g); N=normalize(mix(N,n2,clamp(1.0-fw/(s*0.02),0.0,1.0)*0.75)); }
	NORMAL=N; vec3 wN=normalize((INV_VIEW_MATRIX*vec4(N,0.0)).xyz);
	vec3 V=normalize(wp-CAMERA_POSITION_WORLD); float nv=clamp(-dot(V,wN),0.0,1.0); vec3 r=reflect(V,wN); float bl=rough*rough;
	vec3 sky=mix(g_amb*1.75,g_amb*vec3(0.74,0.96,1.34),smoothstep(0.05,0.75,r.y)); float cl=textureLod(noise_t,vec2(atan(r.x,r.z)*0.32,r.y*0.7)+0.3,1.0+rough*5.0).r; sky=mix(sky,g_amb*2.3,smoothstep(0.45,0.72,cl)*0.6*(1.0-bl)); vec3 gnd=g_amb*vec3(0.30,0.29,0.23);
	vec3 env=mix(gnd,sky,smoothstep(-0.10-bl*0.6,0.06+bl*0.6,r.y)); float F=pow(1.0-nv,5.0); vec3 F0=mix(vec3(0.04),c,metal); vec3 Fr=F0+(max(vec3(1.0-rough),F0)-F0)*F;
	em+=env*Fr*sheen*(0.30+0.70*ao)*(1.0-sn)*mix(1.0,0.8,rough);
	if (nose>0.0){ float k=smoothstep(0.05*span,-0.5*span,lp.z); em+=vec3(3.2,0.75,0.12)*nose*k*k*(0.6+0.6*b.r); }
	ALBEDO=c*(1.0-metal*0.65); ROUGHNESS=mix(clamp(rough,0.05,1.0),0.2,g_wet*0.6*max(wn.y,0.0)); METALLIC=0.0; SPECULAR=spec*(1.0-tail); EMISSION=em;
	if (g_flash.w>0.01){ vec3 fl=g_flash.xyz-wp; float fd=length(fl); EMISSION+=(c+0.03)*vec3(1.0,0.60,0.27)*g_flash.w*max(dot(wN,fl/max(fd,0.1))*0.85+0.15,0.0)/(1.0+fd*fd*0.0011); }
}
