shader_type spatial;
// факел двигателя: короткое прохождение луча сквозь объём. Ось факела +Z, z 0..1, радиус оболочки 1, радиус сопла RN
render_mode unshaded, cull_front, depth_draw_never, depth_test_disabled, blend_premul_alpha, fog_disabled, shadows_disabled;
#define STEPS 9
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_t : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 hot=vec3(3.2,2.7,2.0); uniform vec3 mid=vec3(3.0,1.25,0.28); uniform vec3 cold=vec3(0.75,0.17,0.03);
uniform float kind=0.0; // 0 твёрдое топливо, 1 реактивный двигатель с дисками Маха, 2 плазма вокруг носа
uniform float asp=6.0; uniform float power=1.0; uniform float seed=0.0; uniform float flow=3.0; uniform float dens=1.0;
global uniform float g_time;
varying vec3 lp; varying flat vec3 ro; varying vec3 vw;
void vertex(){ lp=VERTEX; ro=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.0)).xyz; vw=(MODELVIEW_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
	vec3 rd=lp-ro; float a=dot(rd.xy,rd.xy)+1e-7, b=dot(ro.xy,rd.xy), c=dot(ro.xy,ro.xy)-1.0; float D=b*b-a*c; if (D<=0.0) discard;
	D=sqrt(D); float t0=(-b-D)/a, t1=(-b+D)/a; float iz=1.0/(abs(rd.z)<1e-5?1e-5:rd.z); float z0=-ro.z*iz, z1=(1.0-ro.z)*iz; t0=max(max(t0,min(z0,z1)),0.0); t1=min(t1,max(z0,z1));
	float dz=textureLod(depth_t,SCREEN_UV,0.0).r; vec4 vp=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.0-1.0,dz*2.0-1.0,1.0); t1=min(t1,(vp.z/vp.w)/vw.z); // лицо закрывает корпус и дома
	if (t1<=t0) discard;
	float st=(t1-t0)/float(STEPS); float seg=length(vec3(rd.xy,rd.z*asp*0.30))*st; float j=fract(sin(dot(FRAGCOORD.xy,vec2(12.9898,78.233)))*43758.5453); vec3 em=vec3(0.0); float al=0.0; float T=g_time*flow+seed;
	for (int i=0;i<STEPS;i++){
		vec3 p=ro+rd*(t0+st*(float(i)+j)); float z=clamp(p.z,0.0,1.0); vec2 q=p.xy; float zz=z*asp*0.16; float e; float h;
		vec2 w=vec2(textureLod(noise_t,vec2(zz*0.7-T*0.55,q.x*0.16+seed),0.0).r,textureLod(noise_t,vec2(zz*0.7-T*0.55+0.37,q.y*0.16-seed),0.0).g)-0.5;
		if (kind<0.5){ // плотный факел с рваным хвостом
			q+=w*(0.10+1.05*z)*min(z*5.0,1.0); float r=length(q); float R=0.27+0.42*sqrt(z)-0.22*z*z; float n=textureLod(noise_t,vec2(zz*1.9-T*1.25,q.x*0.42+q.y*0.31),0.0).b;
			float x=r/R; e=exp(-x*x*2.1)*pow(1.0-z,0.9)*(1.0-0.75*z*smoothstep(0.35,0.75,n)); h=exp(-x*x*3.4)*(1.0-z*0.95)*(0.72+0.56*n); h+=0.35*exp(-r*r*46.0)*pow(0.5+0.5*cos(z*asp*2.3-0.6),4.0)*(1.0-z);
		} else if (kind<1.5){ q+=w*0.22*z; float r=length(q); float R=0.30-0.10*z; float x=r/R; float cell=0.5+0.5*cos(z*asp*2.05); float dk=exp(-pow(r/(0.06+0.17*(1.0-cell)),2.0))*pow(cell,3.0)*smoothstep(0.04,0.12,z)*(1.0-z);
			e=exp(-x*x*2.6)*pow(1.0-z,1.6)*0.42+dk*1.25; h=0.36*(1.0-z)+dk*1.1;
		} else { q+=w*0.35*z; float r=length(q); float R=0.085+0.62*sqrt(z); float sh=exp(-pow((r-R)/(0.05+0.24*z),2.0)); float n=textureLod(noise_t,vec2(zz*1.6-T*1.4,atan(q.y,q.x)*0.32),0.0).b; e=sh*pow(1.0-z,1.7)*(0.55+0.9*n)+exp(-r*r*9.0)*pow(1.0-z,2.0)*smoothstep(0.25,0.6,z)*0.6; h=0.85*pow(1.0-z,2.2)*sh+0.15; }
		e*=smoothstep(1.0,0.86,length(p.xy)); vec3 cl=mix(cold,mid,smoothstep(0.06,0.42,h)); cl=mix(cl,hot,smoothstep(0.42,0.95,h)); float k=1.0-exp(-e*seg*3.6*dens); em+=cl*k*(1.0-al*0.6); al+=k*(1.0-al);
	}
	em*=power; ALBEDO=em; ALPHA=clamp(al*0.42*min(power,1.0),0.0,0.9);
}
