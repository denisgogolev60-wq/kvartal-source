shader_type canvas_item;
// camera simulation: mode 0 phone, 1 cctv, 2 fpv analog, 3 drone digital, 4 seeker (mono), 5 clean
uniform sampler2D scr : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D noise_t : filter_nearest, repeat_enable;
uniform int mode=0; uniform float expo=1.0; uniform float t=0.0; uniform float shake=0.0; uniform float signal=1.0; uniform vec2 res=vec2(1280.0,720.0); uniform float amount=1.0; uniform vec4 wave=vec4(0.0); uniform float aspect=1.78;
float h1(vec2 p){ return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453); }
void fragment(){
	vec2 u=SCREEN_UV; vec2 c=u-0.5; float r2=dot(c,c);
	float wl=0.0; float line=floor(u.y*240.0); float loss=0.0;
	if (mode==1) u=0.5+c*(1.0+0.16*r2)*0.965;
	if (mode==2){ u=0.5+c*(1.0+0.28*r2)*0.92; 
		float bad=1.0-signal; float tear=step(1.0-bad*0.55,h1(vec2(floor(u.y*18.0),floor(t*14.0)))); 
		u.x+=(h1(vec2(line,floor(t*50.0)))-0.5)*(0.0012+0.02*bad)+tear*(h1(vec2(floor(t*14.0),3.0))-0.5)*0.16; 
		u.y+=step(0.985,h1(vec2(floor(t*6.0),1.0)))*bad*0.12; loss=bad; }
	if (mode==0) u.x+=shake*0.004*sin(u.y*9.0+t*60.0);
	if (wave.w>0.0){ vec2 q=(u-wave.xy)*vec2(aspect,1.0); float dw=length(q); float x=(dw-wave.z)/(0.014+wave.z*0.075); float fr=exp(-x*x); u-=normalize(q+1e-5)/vec2(aspect,1.0)*(fr*x*1.3+fr*0.45)*wave.w*0.5; wl=fr*x*wave.w*9.0+smoothstep(0.0,-2.5,x)*exp(-x*x*0.03)*wave.w*0.8; }
	u=clamp(u,0.001,0.999); vec2 bl=vec2(1.0)/res; float am=amount*(mode==1?0.55:(mode==2?1.0:0.18)); 
	vec3 col;
	float ca=(mode==2?0.0022:0.0006)*amount; 
	col.r=texture(scr,u+c*ca).r; col.g=texture(scr,u).g; col.b=texture(scr,u-c*ca).b;
	// oversharpened phone ISP + block compression of chroma
	vec3 lo=textureLod(scr,(floor(u*res/8.0)+0.5)*8.0/res,3.0).rgb;
	vec3 soft=textureLod(scr,u,1.6).rgb;
	if (mode<=1||mode==3){ float y=dot(col,vec3(0.299,0.587,0.114)), ys=dot(soft,vec3(0.299,0.587,0.114)), yl=dot(lo,vec3(0.299,0.587,0.114));
		vec3 chroma=mix(col-y,mix(soft-ys,lo-yl,0.45),0.75*am); y+=(y-ys)*0.22*am+(y-ys)*0.16; 
		float flat_=1.0-smoothstep(0.0,0.05,abs(y-yl)); y=mix(y,yl+(ys-yl)*0.6,flat_*0.22*am*(mode==1?1.8:1.0)); col=chroma+y; }
	vec3 bloom=textureLod(scr,u,5.0).rgb; col+=max(bloom-0.62,0.0)*0.55;
	col*=expo*(1.0+wl);
	// soft shoulder, slightly lifted blacks, muted colour
	col=max(col,0.0); col=col/(1.0+max(col-0.78,0.0)*0.55);
	float g=dot(col,vec3(0.299,0.587,0.114));
	if (mode==0||mode==5||mode==3){ col=mix(vec3(g),col,0.90); col=mix(col,col*col*(3.0-2.0*col),0.22); }
	if (mode==1){ col=mix(vec3(g),col,0.45)*vec3(0.96,1.02,0.98); col=mix(vec3(0.05),vec3(0.93),col); }
	if (mode==2){ col=mix(vec3(g),col,0.62)*vec3(1.02,1.0,0.95); col=mix(vec3(0.06,0.06,0.07),vec3(0.95),col); col*=0.93+0.07*sin(u.y*480.0*3.1415); }
	if (mode==4){ g=smoothstep(0.05,0.85,g); col=vec3(g)*vec3(0.96,1.0,0.97); }
	float dark=1.0-smoothstep(0.0,0.55,g);
	vec2 np=floor(FRAGCOORD.xy/(mode==2?2.0:1.5))/512.0; vec2 jo=vec2(h1(vec2(floor(t*24.0),1.0)),h1(vec2(floor(t*24.0),2.0)));
	float n=texture(noise_t,np*3.7+jo).b-0.5+(h1(np*917.0+jo)-0.5)*0.6;
	float na=(mode==5?0.006:(mode==1?0.05:(mode==2?0.075+0.5*loss*loss:0.022)))*(0.5+dark)*(mode==2?amount:min(am*1.4,1.0)); 
	col+=n*na; 
	if (mode==2&&loss>0.0) col=mix(col,vec3(h1(vec2(line,t)+floor(u.x*320.0))),smoothstep(0.55,1.0,loss)*0.85);
	if (mode==2){ float rd=step(0.997-loss*0.05,h1(vec2(line,floor(t*24.0)))); col=mix(col,vec3(0.85),rd*step(h1(vec2(line,t)),u.x)*0.6); }
	col*=1.0-r2*(mode==2?0.75:(mode==5?0.12:0.26));
	if (mode==1) col=mix(col,vec3(0.0),step(0.5,abs(u.x-0.5))+step(0.5,abs(u.y-0.5)));
	COLOR=vec4(clamp(col,0.0,1.0),1.0);
}
