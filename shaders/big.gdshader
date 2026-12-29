shader_type spatial;
// дома большого города: окна отражают небо и светятся вечером, стены с фактурой, подтёками и швами. COLOR.rgb — корень цвета, a — материал/31: 0 тон, 1 стекло, 2 вывеска, 5 вода, 6-10 кровли, 11 плита, 12 стена внутри, 13-25 фасады
render_mode cull_disabled;
uniform sampler2DArray win_a : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2DArray surf : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray nor : filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform sampler2D scorch_t : filter_linear, repeat_disable;
uniform vec2 win;
global uniform vec4 g_flash; global uniform float g_wet; global uniform float g_night; global uniform vec3 g_amb; global uniform vec3 g_sun_dir; global uniform vec3 g_sun_col;
varying vec3 wp; varying vec3 wn; varying flat float mt; varying flat vec3 tint;
const int AT[13]={0,0,0,0,1,1,1,2,2,2,3,3,4}; const int SF[13]={5,3,3,0,2,3,0,1,3,0,1,4,0}; const float SX[13]={19.7,8.53,8.53,12.8,16.0,8.53,12.8,12.8,8.53,12.8,12.8,12.8,12.8};
float h2(vec2 p){ return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453); }
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize(transpose(inverse(mat3(MODEL_MATRIX)))*NORMAL+vec3(1e-6));
	mt=floor(COLOR.a*31.0+0.5); tint=COLOR.rgb*COLOR.rgb; tint=mix(vec3(dot(tint,vec3(0.3,0.6,0.1))),tint,0.72); 
}
void fragment(){
	vec3 N=normalize(wn); vec3 V=wp-CAMERA_POSITION_WORLD; float dist=length(V); V/=dist; if (dot(N,V)>0.0) N=-N;
	float nearw=1.0-smoothstep(90.0,320.0,dist);
	bool roof=abs(N.y)>0.35; vec3 T=normalize(roof?vec3(1.0,0.0,0.0):cross(vec3(0.0,1.0,0.0),N)+vec3(1e-5)); vec2 w=roof?wp.xz:vec2(dot(wp,T),wp.y);
	vec4 n=texture(noise_t,w*0.021), n2=texture(noise_t,w*0.17); float seed=h2(floor(tint.rg*97.0)+floor(tint.bb*53.0));
	vec3 c=tint; float rough=0.88; float spec=0.25; vec3 em=vec3(0.0); float glass=0.0; float lay=1.0; float ds=0.33; float dk=0.55; vec2 dx=dFdx(UV), dy=dFdy(UV); bool wall=mt>12.5&&mt<25.5; vec3 fr=vec3(0.0); float frm=0.0;
	vec2 tv=w*ds;
	if (wall){
		int k=int(mt-12.5); vec2 q=UV*8.0; vec2 cell=floor(q); vec2 f=q-cell; float hh=h2(cell*0.731+1.7), h3=h2(cell*1.37+7.0);
		vec2 u=(floor(vec2(hh,h2(cell*0.913+3.1))*7.999)+clamp(f,0.004,0.996))/8.0; vec4 t=textureGrad(win_a,vec3(u.x,1.0-u.y,float(AT[k])),vec2(dx.x,-dx.y),vec2(dy.x,-dy.y)); float on=step(0.0,UV.y);
		t.a*=on; glass=smoothstep(0.62,0.92,t.a); frm=smoothstep(0.12,0.42,t.a)*(1.0-glass); fr=t.rgb*0.86; vec3 room=t.rgb*vec3(0.42,0.44,0.46);
		float lit=step(1.0-0.5*clamp(g_night*2.6,0.0,1.0),h3)*step(0.02,g_night); em+=glass*lit*mix(vec3(1.0,0.62,0.28),vec3(0.95,0.86,0.70),step(0.7,hh))*(0.25+1.5*t.rgb)*(0.7+0.9*h3)*1.5;
		c=mix(c,room,glass); lay=float(SF[k]); tv=UV*vec2(SX[k],SX[k]*1.055); dk=lay==2.0?0.12:0.8;
		if (lay==3.0){ if (k==1||k==8) c=mix(vec3(0.36,0.15,0.085)*(0.75+0.5*seed),room,glass); dk=0.95; }
		// швы панелей и цоколь
		if (k==4){ vec2 e=min(f,1.0-f); float jw=max(0.010,length(fwidth(q))*0.7); float jn=(1.0-smoothstep(jw*0.4,jw,min(e.x,e.y)))*min(1.0,0.012/jw); c=mix(c,vec3(0.09,0.085,0.08),jn*0.6*(1.0-t.a)); }
		c=mix(c,vec3(0.17,0.165,0.155),(1.0-smoothstep(0.0,0.05,UV.y))*0.8*(1.0-glass)*(1.0-frm));
	} else if (mt>0.5&&mt<1.5){ vec2 g=floor(w*vec2(0.33,0.25)); c=tint*0.35; glass=1.0; em+=vec3(1.0,0.78,0.48)*step(0.02,g_night)*0.5*step(0.45,h2(g)); }
	else if (mt>1.5&&mt<2.5){ c=tint; em=tint*(0.05+1.2*g_night); rough=0.5; dk=0.0; }
	else if (mt>4.5&&mt<5.5){ c=vec3(0.05,0.13,0.15); rough=0.15; dk=0.0; }
	else if (mt>5.5&&mt<10.5){ // кровли
		int k=int(mt-5.5); lay=float(6+k); if (k==2) lay=4.0; else if (k>2) lay=float(5+k); vec3 bn=normalize(cross(vec3(0.0,1.0,0.0),N)+vec3(1e-5)); vec2 sl=abs(N.y)>0.985?wp.xz:vec2(dot(wp,bn),dot(wp,normalize(cross(N,bn))));
		if (k==0){ tv=sl*0.071; c=vec3(0.135,0.132,0.128)*mix(vec3(1.0),tint*2.2,0.25); } else if (k==1){ tv=sl*0.417; c=vec3(0.20,0.19,0.175); } else if (k==2) tv=sl*0.5; else if (k==3){ tv=sl*0.4; c=vec3(0.30,0.095,0.040)*(0.8+0.4*seed); } else { tv=sl*0.333; c=vec3(0.235,0.235,0.23); }
		dk=0.95;
	}
	else if (mt>10.5&&mt<11.5){ lay=20.0; tv=w*0.4; }
	else if (mt>11.5&&mt<12.5){ lay=0.0; tv=w*0.5; c*=0.85; }
	// фактура вблизи
	vec3 nn=N; float k_=nearw*(1.0-glass)*(1.0-frm); if (k_>0.01&&dk>0.0){
		vec3 rl=clamp(texture(surf,vec3(tv,lay)).rgb*4.0,0.25,2.2); if (lay==3.0||mt<0.5) rl=mix(vec3(dot(rl,vec3(0.33))),rl,0.25); c*=mix(vec3(1.0),rl,k_*dk);
		vec2 dn=texture(nor,vec3(tv,lay)).xy*2.0-1.0; vec3 B=roof?vec3(0.0,0.0,1.0):vec3(0.0,1.0,0.0); nn=normalize(N+(T*dn.x+B*dn.y)*k_*dk);
	}
	// грязь: пятна, дождевые подтёки, выгоревшие и тёмные участки
	float far=1.0-smoothstep(500.0,1500.0,dist);
	if (!roof){ float st=texture(noise_t,vec2(w.x*0.33,w.y*0.018)).r*0.6+texture(noise_t,vec2(w.x*0.09,w.y*0.03)).g*0.4; c*=mix(1.0,0.80+0.34*st,(1.0-glass)*far); c*=mix(1.0,0.90+0.2*n.r,1.0-glass); }
	else { c*=0.78+0.42*n.r; c=mix(c,c*vec3(0.62,0.60,0.56),smoothstep(0.50,0.72,n.g*0.6+n2.r*0.4)*0.6); }
	c=mix(c,fr,frm);
	vec3 r=reflect(V,N); float F=0.05+0.95*pow(1.0-clamp(-dot(V,N),0.0,1.0),5.0);
	if (glass>0.02){
		r.xz+=(n2.rg-0.5)*0.05; vec3 sky=mix(g_amb*1.7,g_amb*vec3(0.62,0.84,1.18),smoothstep(0.0,0.6,r.y)); sky=mix(sky,g_amb*2.1,smoothstep(0.5,0.72,textureLod(noise_t,vec2(atan(r.x,r.z)*0.5,r.y*0.7),1.0).r)*0.5);
		float hz=0.07+0.12*textureLod(noise_t,vec2(atan(r.x,r.z)*1.3+wp.x*0.002,0.4),0.0).b; vec3 ev=mix(g_amb*vec3(0.17,0.18,0.15),sky,smoothstep(hz-0.03,hz+0.03,r.y)); float sp=pow(max(dot(r,g_sun_dir),0.0),380.0)*step(0.02,g_sun_dir.y);
		em+=glass*(ev*(F*1.1+0.10)+g_sun_col*sp*2.2); rough=mix(rough,0.35,glass); spec=mix(spec,0.05,glass);
	}
	vec2 su=(wp.xz-win+768.0)/1536.0; if (N.y>0.4&&all(greaterThan(su,vec2(0.0)))&&all(lessThan(su,vec2(1.0)))){ vec2 s=texture(scorch_t,su).rg; c=mix(c,vec3(0.33,0.31,0.28),s.g*0.55); c=mix(c,vec3(0.022,0.019,0.017),s.r*0.9); }
	if (N.y>0.4) rough=mix(rough,0.35,g_wet*0.6);
	c*=mix(0.74,0.58,smoothstep(0.35,0.75,dot(c,vec3(0.33)))); ALBEDO=clamp(c,0.0,0.7); ROUGHNESS=rough; SPECULAR=spec; NORMAL=normalize((VIEW_MATRIX*vec4(nn,0.0)).xyz);
	if (g_flash.w>0.01){ vec3 fl=g_flash.xyz-wp; float fd=length(fl); em+=c*vec3(1.0,0.60,0.27)*g_flash.w*max(dot(N,fl/max(fd,0.1))*0.8+0.2,0.0)/(1.0+fd*fd*0.0011); }
	EMISSION=em;
}
