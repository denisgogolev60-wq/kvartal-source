shader_type spatial;
render_mode unshaded, cull_front, fog_disabled, shadows_disabled;
// distant skyline: tree belts and housing blocks fading into haze
uniform float haze=0.6; uniform float seed=1.0; uniform float hh=60.0;
global uniform vec4 g_fog; global uniform float g_night;
varying vec3 op;
float h1(float p){ return fract(sin(p*127.1+seed*31.7)*43758.5453); }
float vn(float x){ float i=floor(x); float f=fract(x); f=f*f*(3.0-2.0*f); return mix(h1(i),h1(i+1.0),f); }
void vertex(){ op=VERTEX; }
void fragment(){
	float x=atan(op.z,op.x)*900.0; float y=op.y+hh*0.5;
	float tr=5.0+vn(x*0.02)*9.0+vn(x*0.13)*4.0+vn(x*0.6)*1.8;
	float b=0.0; float tone=0.0;
	for(int i=0;i<2;i++){ float sc=i==0?46.0:29.0; float id=floor(x/sc)+float(i)*500.0; float f=fract(x/sc); float r=h1(id);
		float dens=smoothstep(0.35,0.75,vn(x*0.0035+float(i)*9.0)); float ht=(r<0.45?15.0:(r<0.8?27.0:58.0))*step(h1(id+7.0),dens*0.85); float wd=r<0.45?0.95:(r<0.8?0.75:0.35);
		float a=step(f,wd)*step(y,ht); if(a>0.5){ b=1.0; tone=0.32+0.25*h1(id+3.0); vec2 w=fract(vec2(x/3.4,y/2.9)); tone*=1.0-0.22*step(0.3,w.x)*step(0.35,w.y); } }
	float t=step(y,tr); if (t<0.5&&b<0.5) discard;
	vec3 c=t>0.5?vec3(0.10,0.125,0.075)*(0.7+0.6*vn(x*0.5+y*0.3)):vec3(tone)*vec3(1.0,0.98,0.94);
	c*=dot(g_fog.rgb,vec3(1.2)); 
	ALBEDO=mix(c,g_fog.rgb,haze);
}
