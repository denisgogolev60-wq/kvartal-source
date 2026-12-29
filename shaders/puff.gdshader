shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, skip_vertex_transform, shadows_disabled;
uniform sampler2D boom_t : filter_linear_mipmap, repeat_disable;
uniform sampler2D puff_t : filter_linear_mipmap, repeat_disable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform sampler2D burst_t : filter_linear_mipmap, repeat_disable;
uniform sampler2D fire_t : filter_linear_mipmap, repeat_disable;
#ifdef SOFT
uniform sampler2D depth_t : hint_depth_texture, filter_nearest, repeat_disable;
#endif
global uniform float g_time; global uniform vec3 g_sun_dir; global uniform vec3 g_sun_col; global uniform vec3 g_amb; global uniform vec4 g_fog; global uniform vec3 g_wind;
varying flat vec4 tint; varying flat vec4 cust; varying flat vec4 fr; varying vec2 uv_; varying float vz; varying flat float alpha; varying flat vec3 lsun; varying flat float fogk; varying flat float gy; varying float wy;
global uniform vec4 g_flash; varying flat vec3 glow_;
void vertex(){
	vec2 uv; glow_=vec3(0.0);
	vec3 vel=MODEL_MATRIX[0].xyz, sz=MODEL_MATRIX[1].xyz, pr=MODEL_MATRIX[2].xyz; vec3 p=MODEL_MATRIX[3].xyz;
	tint=COLOR; cust=INSTANCE_CUSTOM;
	float age=g_time-pr.x; cust.z*=1.0+1.9*exp(-max(age,0.0)*9.0); float life=sz.z; float t=age/max(life,0.01);
	int type=int(COLOR.a*4.0+0.5);
	if (age<0.0||t>=1.0){ VERTEX=vec3(0.0,0.0,1000.0); alpha=0.0; uv=vec2(0.5); fr=vec4(0.0); vz=0.0; fogk=0.0; wy=0.0; gy=0.0; lsun=vec3(0.0,1.0,0.0); uv_=uv; }
	else {
		float k=pr.y; float s=(1.0-exp(-k*age))/k;
		p+=vel*s + g_wind*max(age-0.4,0.0)*min(age*0.15,1.0)*(type==2?0.0:1.0); 
		p.y+=pr.z*age*(1.0-0.35*t);
		float g=1.0-pow(1.0-t,2.4); float size=mix(sz.x,sz.y,g);
		if (type==4) size=sz.y*(1.0+0.12*t);
		if (type==3) size=mix(sz.x,sz.y,sqrt(t));
		if (type==0) size=mix(sz.x,sz.y,1.0-pow(1.0-t,5.0));
		vec2 c=VERTEX.xy; float rot=(cust.x-0.5)*(type==2?0.0:(type==0?0.9:(type>=3?0.0:5.0)))+(type==1?t*(cust.x-0.5)*1.6:0.0);
		vec2 q=vec2(c.x*cos(rot)-c.y*sin(rot),c.x*sin(rot)+c.y*cos(rot))*size;
		vec3 vc=(VIEW_MATRIX*vec4(p,1.0)).xyz;
		if (type==2){ vec3 up=(VIEW_MATRIX*vec4(0.0,1.0,0.0,0.0)).xyz; vec3 rt=vec3(1.0,0.0,0.0); VERTEX=vc+rt*c.x*size*1.75+up*(c.y+0.46)*size*1.1; }
		else if (type==4){ vec3 up=normalize((VIEW_MATRIX*vec4(cust.w,1.0,0.0,0.0)).xyz); vec3 rt=normalize(cross(up,-normalize(vc))); VERTEX=vc+(-rt)*c.x*size*(cust.x>0.5?1.0:-1.0)+up*(c.y+0.47)*size; }
		else VERTEX=vc+vec3(q,0.0);
		vec3 ls=(VIEW_MATRIX*vec4(g_sun_dir,0.0)).xyz; lsun=ls;
		uv=c+0.5; uv.y=1.0-uv.y;
		uv_=uv;
		// sun side relight: bake is lit from the left
		float cr=cos(-rot)*ls.x-sin(-rot)*ls.y; if (cr>0.0) uv.x=1.0-uv.x; uv_=uv;
		float f = type==2 ? mod(g_time*22.0+cust.x*32.0,32.0) : (type==0||type==4 ? 63.0*pow(t,type==4?0.72:0.62) : 6.0+56.0*pow(t,0.8));
		fr=vec4(floor(f),mod(floor(f)+1.0,type==2?32.0:64.0),fract(f),float(type));
		alpha=cust.y; if (type!=2) alpha*=smoothstep(0.0,(type==0||type==4)?0.004:0.05,t)*pow(1.0-t,type==0?0.8:0.9);
		else alpha*=min(age*1.5,1.0)*min((life-age)*0.7,1.0);
		vz=VERTEX.z; float dist=length(vc); fogk=1.0-exp(-dist*g_fog.a);
		alpha*=smoothstep(0.3,2.5+size*0.35,-vc.z);
		if (type==1||type==4){ float gd=length(g_flash.xyz-p); glow_=vec3(1.0,0.46,0.13)*g_flash.w*0.75/(1.0+gd*gd*0.0016); } // smoke is lit from inside by the fire
		gy=type==4?p.y-sz.x*0.25:cust.w; wy=((INV_VIEW_MATRIX*vec4(VERTEX,1.0)).y-gy)/(1.0+size*0.10);
	}
}
vec4 fb(sampler2D t,vec2 u,float f,vec2 g){ vec2 c=vec2(mod(f,g.x),floor(f/g.x)); return texture(t,(c+clamp(u,0.004,0.996))/g); }
void fragment(){
	vec2 uv=uv_; vec4 a; float heat=cust.z;
	if (fr.w<0.5){ a=mix(fb(boom_t,uv,fr.x,vec2(8.0)),fb(boom_t,uv,fr.y,vec2(8.0)),fr.z); vec2 bc=(vec2(mod(fr.x,8.0),floor(fr.x/8.0))+clamp(uv,0.02,0.98))/8.0; a.b=mix(a.b,texture(boom_t,bc,2.6).b,0.75); }
	else if (fr.w<1.5) a=mix(fb(puff_t,uv,fr.x,vec2(8.0)),fb(puff_t,uv,fr.y,vec2(8.0)),fr.z);
	else if (fr.w>3.5) a=mix(fb(burst_t,uv,fr.x,vec2(8.0)),fb(burst_t,uv,fr.y,vec2(8.0)),fr.z);
	else if (fr.w>2.5) a=vec4(0.0);
	else { uv+=vec2(sin(uv.y*9.0+cust.x*40.0-g_time*5.0),0.0)*0.035*(1.0-uv.y); a=mix(fb(fire_t,uv,fr.x,vec2(8.0,4.0)),fb(fire_t,uv,fr.y,vec2(8.0,4.0)),fr.z); }
	if (fr.w<1.5){ vec2 q=abs(uv-0.5); float e=1.0-smoothstep(0.30,0.485,max(max(q.x,q.y),length(q)*0.93)); a.a*=e; a.b*=e; }
	if (fr.w<1.5||fr.w>3.5){ float dn=texture(noise_t,uv*1.9+cust.x*5.0).g*0.6+texture(noise_t,uv*4.7-cust.x*3.0).b*0.4-0.5; a.a=clamp(a.a+dn*1.1*a.a*(1.0-a.a)*2.0,0.0,1.0); a.rg*=1.0+dn*0.55; }
	if (fr.w>3.5) a.rg=a.rg*1.25+0.22;
	float al=a.a*alpha; if (al<0.004&&fr.w<2.5) discard;
	float back=clamp(-lsun.z*0.5+0.5,0.0,1.0);
	vec3 col=tint.rgb*(g_sun_col*(a.r*mix(1.0,0.55,back)+0.05)*0.62+g_amb*(a.g*0.62+0.26));
	col+=tint.rgb*glow_*(1.15-a.r*0.6);
	float tm_=smoothstep(0.02,0.42,alpha); float T=a.b*heat*(fr.w<0.5?mix(0.35,1.0,tm_):1.0);
	vec3 em=vec3(min(T*6.5,3.6),min(T*T*8.0+T*0.9,3.0),min(T*T*T*7.0,2.6));
	if (fr.w>2.5&&fr.w<3.5){ float d=length(uv-0.5)*2.0; float gl=pow(max(1.0-d,0.0),2.2); em=tint.rgb*gl*heat; al=0.0; }
	else if (fr.w>1.5&&fr.w<2.5){ // flames: advected noise eroding a soft bed
		float yy=1.0-uv.y; float x=uv.x-0.5+sin(yy*7.0-g_time*4.0+cust.x*30.0)*0.03*yy; float n1=texture(noise_t,vec2(x*0.55+cust.x*3.7,yy*0.34-g_time*0.62)).r, n2=texture(noise_t,vec2(x*1.5-cust.x*2.1,yy*0.8-g_time*1.15)).g;
		float bed=1.0-smoothstep(0.12,0.5,abs(x)*(1.0+yy*0.7)); float v=bed*1.05+(n1-0.5)*1.5+(n2-0.5)*0.75-yy*1.05-0.30; v*=smoothstep(0.0,0.10,yy); v=clamp(v,0.0,1.0);
		em=vec3(1.65,0.46,0.07)*smoothstep(0.02,0.40,v)+vec3(0.55,0.62,0.22)*smoothstep(0.42,1.0,v); al=smoothstep(0.0,0.4,v)*0.35*alpha; col=vec3(0.02); }
	if (false){ em=vec3(1.0,0.50,0.15)*pow(clamp(a.b*2.0,0.0,1.6),1.35)*2.1*heat; em.g+=pow(a.b,3.0)*1.5; al*=0.6; float up_=smoothstep(0.02,0.25,uv.y); em*=up_; al*=up_; }
	float sf=1.0;
#ifdef SOFT
	float dz=textureLod(depth_t,SCREEN_UV,0.0).r; vec4 vp=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.0-1.0,dz*2.0-1.0,1.0); float ld=vp.z/vp.w; sf=clamp((vz-ld)/(1.2),0.0,1.0);
#else
	sf=fr.w>1.5&&fr.w<3.5?1.0:clamp(wy*0.5+0.04,0.0,1.0); sf=sf*sf*(3.0-2.0*sf);
#endif
	al*=sf; 
	col=mix(col,g_fog.rgb,fogk);
	if (fr.w>3.5) em*=smoothstep(0.80,0.97,alpha)*smoothstep(0.10,0.6,a.a);
	if (fr.w<0.5) em*=tm_*smoothstep(0.02,0.30,a.a);
	ALBEDO=col*al+em*sf*min(alpha*1.3,1.0)*(1.0-fogk*0.8);
	ALPHA=clamp(al,0.0,1.0);
}
