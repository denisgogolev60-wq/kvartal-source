shader_type spatial;
uniform sampler2DArray tex_a : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2DArray tex_n : filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform sampler2D sdf_t : filter_linear, repeat_disable;
uniform sampler2D scorch_t : filter_linear, repeat_disable;
uniform float city_size = 1536.0;
global uniform float g_wet;
global uniform float g_snow;
varying vec3 wp;
global uniform vec4 g_flash;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
	vec2 p=wp.xz; vec2 u=p/city_size+0.5;
	vec4 s = (texture(sdf_t,u)-0.5)*4.0; // metres-ish
	vec4 n1=texture(noise_t,p*0.013), n2=texture(noise_t,p*0.11), n3=texture(noise_t,p*0.6);
	float px = length(fwidth(p))*0.7+0.01;
	float wob=(n2.r-0.5)*0.35;
	float as = smoothstep(-px,px,s.r), pv = smoothstep(-px,px,s.g+wob*0.15), di = smoothstep(-0.7,0.9,s.b+wob*2.2);
	float outc=smoothstep(752.0,820.0,max(abs(p.x),abs(p.y)));
	// trampled soil in lawns
	float worn = smoothstep(0.62,0.78,n1.g+n2.g*0.22-0.08);
	di = max(di, worn*0.85);
	vec3 g = texture(tex_a,vec3(p*0.34,0.0)).rgb*(0.72+0.55*n1.r);
	g = mix(g, g*vec3(1.25,1.08,0.72), smoothstep(0.45,0.8,n1.b)*0.7); g*=(0.55+0.5*n2.g)*(0.8+0.4*n3.g);
	vec3 gn = texture(tex_n,vec3(p*0.34,0.0)).xyz;
	if (outc>0.0){ // fields and shelter belts around the city
		vec2 q=mat2(vec2(0.94,0.34),vec2(-0.34,0.94))*p/vec2(330.0,190.0)+(n1.rg-0.5)*0.05; vec2 id=floor(q); vec2 f=abs(fract(q)-0.5); float h=fract(sin(dot(id,vec2(12.9898,78.233)))*43758.5453);
		vec3 fc=h<0.35?vec3(0.105,0.115,0.045):(h<0.6?vec3(0.20,0.165,0.085):(h<0.8?vec3(0.115,0.085,0.058):vec3(0.075,0.10,0.04)));
		fc*=0.8+0.4*texture(noise_t,p*0.004).g; fc*=0.93+0.07*sin((q.y)*620.0)*smoothstep(1.2,0.1,px); float belt=smoothstep(0.462,0.475,f.x+(n2.r-0.5)*0.02); fc=mix(fc,vec3(0.035,0.05,0.022)*(0.6+0.8*n2.g),belt);
		g=mix(g,fc*(0.75+0.5*n2.g),outc*0.92); di*=1.0-outc; }
	vec3 dc = texture(tex_a,vec3(p*0.30,3.0)).rgb; { float yard=smoothstep(1.2,2.0,s.b); dc=mix(dc,vec3(dot(dc,vec3(0.4,0.45,0.15)))*vec3(0.86,0.82,0.75)*(0.55+0.5*n2.b)*(0.75+0.5*n1.r),yard*0.85); } vec3 dn=texture(tex_n,vec3(p*0.30,3.0)).xyz;
	g = mix(g,dc*(0.8+0.3*n2.r),di); gn=mix(gn,dn,di); float r=0.95;
	vec3 pc = texture(tex_a,vec3(p*0.42,2.0)).rgb*(0.75+0.5*n2.r); 
	g = mix(g,pc,pv); gn=mix(gn,texture(tex_n,vec3(p*0.42,2.0)).xyz,pv); 
	vec3 ac = texture(tex_a,vec3(p*0.22,1.0)).rgb; 
	float patchA = smoothstep(0.60,0.63,texture(noise_t,floor(p*0.33+n1.rg)*0.137).r);
	ac *= (0.72+0.55*n1.r)*(0.88+0.25*n2.g)*mix(1.0,0.72,patchA*step(0.5,n1.a+n1.g*0.6));
	ac *= 1.0-0.35*smoothstep(0.55,0.95,n2.r)*n1.b; 
	float dusty=smoothstep(1.1,0.0,s.r); ac=mix(ac,vec3(0.27,0.25,0.22),dusty*0.35);
	g = mix(g,ac,as); gn=mix(gn,texture(tex_n,vec3(p*0.22,1.0)).xyz,as); r=mix(r,0.86,as);
	// kerb stone with contact shadow
	float kb = smoothstep(px*0.5,-px*0.5,abs(s.r+0.09)-0.09);
	float seam = step(0.02,abs(fract((p.x+p.y)*1.0)-0.5));
	g = mix(g,vec3(0.40,0.395,0.38)*(0.7+0.5*n3.r)*mix(0.7,1.0,seam),kb*clamp(0.25/px,0.0,1.0));
	g *= 1.0-0.35*smoothstep(0.35,0.0,s.r)*as*step(0.0,s.r);
	// building contact occlusion (alpha channel)
	float bd = texture(sdf_t,u).a; g *= 1.0-0.55*bd*bd;
	// scorch R, dust G
	vec4 sc = texture(scorch_t,u);
	float du = clamp(sc.g*(0.6+0.9*n2.r),0.0,1.0);
	g = mix(g, texture(tex_a,vec3(p*0.4,6.0)).rgb*0.9, du*0.88); r=mix(r,0.97,du);
	gn = mix(gn, texture(tex_n,vec3(p*0.4,6.0)).xyz, du*0.7);
	float bu = clamp(sc.r*(0.7+0.9*n2.g)-0.05,0.0,1.0);
	g = mix(g, texture(tex_a,vec3(p*0.35,4.0)).rgb*0.35, bu);
	// wet
	float pud = as*g_wet*smoothstep(0.50,0.62,n1.r*0.6+n2.b*0.3+0.12);
	g *= 1.0-0.45*g_wet*(1.0-0.4*di); r=mix(r,0.45,g_wet*0.8*max(as,pv)); r=mix(r,0.04,pud); gn=mix(gn,vec3(0.5,0.5,1.0),max(pud,g_wet*0.3));
	float sn = g_snow*(1.0-as*0.55*smoothstep(0.3,0.6,n1.g+n2.r*0.3))*(1.0-bu*0.8)*(1.0-du*0.6);
	g = mix(g, texture(tex_a,vec3(p*0.25,5.0)).rgb*vec3(0.92,0.95,1.0), sn); r=mix(r,0.8,sn);
	ALBEDO=g; ROUGHNESS=r; SPECULAR=mix(0.25,0.6,g_wet);
	vec3 nt=gn*2.0-1.0;
	float bk=smoothstep(-0.25,-1.2,wp.y); if (bk>0.0){ float mud=smoothstep(-3.6,-4.9,wp.y+(n2.r-0.5)*1.4); vec3 mg=texture(tex_a,vec3(p*0.30,3.0)).rgb*(0.62+0.3*n2.g)*mix(1.0,0.45,smoothstep(-4.7,-5.2,wp.y)); ALBEDO=mix(ALBEDO,mix(ALBEDO,mg,mud),bk*(1.0-bu)); }
	NORMAL=normalize((VIEW_MATRIX*vec4(normalize(vec3(nt.x,max(nt.z,0.3)*1.1,-nt.y)),0.0)).xyz);
	if (g_flash.w>0.01){ vec3 fp_=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz; vec3 fl_=g_flash.xyz-fp_; float fd_=length(fl_); float fn_=dot(normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz),fl_/max(fd_,0.1)); EMISSION+=ALBEDO*vec3(1.0,0.60,0.27)*g_flash.w*max(fn_*0.8+0.2,0.0)/(1.0+fd_*fd_*0.0011); }
}
