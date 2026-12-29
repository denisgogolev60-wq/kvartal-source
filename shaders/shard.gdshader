shader_type spatial;
// ballistic fragments solved in the vertex shader, stay on the ground forever
render_mode cull_disabled, skip_vertex_transform;
global uniform float g_time; global uniform vec3 g_wind;
varying flat vec4 cu; varying flat float ht;
void vertex(){
	vec3 v=MODEL_MATRIX[0].xyz, a=MODEL_MATRIX[1].xyz, ax=MODEL_MATRIX[2].xyz, p=MODEL_MATRIX[3].xyz;
	cu=INSTANCE_CUSTOM; float t=max(g_time-a.x,0.0); ht=t; float gy=a.y; float sz=a.z;
	float g=9.8; float h=max(p.y-gy,0.0); float tl=(v.y+sqrt(max(v.y*v.y+2.0*g*h,0.0)))/g;
	float ta=min(t,tl); vec3 w=p+vec3(v.x,0.0,v.z)*(1.0-exp(-0.25*ta))/0.25; w.y=p.y+v.y*ta-0.5*g*ta*ta;
	float vy=(g*tl-v.y)*0.22; float t2=2.0*vy/g; float tb=clamp(t-tl,0.0,t2); 
	w.xz+=v.xz*0.18*tb; w.y+=vy*tb-0.5*g*tb*tb; w.y=max(w.y,gy+0.01);
	float an=length(ax)*(ta+tb*0.5); vec3 k=normalize(ax+1e-4); float c=cos(an),s=sin(an);
	if (cu.a>1.02&&cu.a<1.6){ // paper, insulation, leaves: thrown out, then flutter down with the wind
		float dr=(1.0-exp(-2.0*t))/2.0; float ph=ax.x*3.0; float fy=p.y+v.y*dr-1.15*t; float land=step(fy,gy+0.02); float tf=min(t,(p.y+v.y*0.5-gy)/1.15);
		w=p+vec3(v.x,0.0,v.z)*dr+g_wind*max(tf-0.5,0.0)*0.8+vec3(sin(tf*1.9+ph),0.0,cos(tf*1.5+ph*1.7))*min(tf,1.0)*0.9; w.y=max(fy+sin(tf*3.1+ph)*0.25*(1.0-land),gy+0.02); an=tf*length(ax)*0.35; }
	float vis=step(a.x,g_time);
	vec3 q=VERTEX*sz*vis; q=q*c+cross(k,q)*s+k*dot(k,q)*(1.0-c); vec3 n=NORMAL; n=n*c+cross(k,n)*s+k*dot(k,n)*(1.0-c);
	VERTEX=(VIEW_MATRIX*vec4(w+q,1.0)).xyz; NORMAL=normalize((VIEW_MATRIX*vec4(n,0.0)).xyz);
}
void fragment(){
	if (cu.a>1.6){ float q=exp(-ht*(3.4-cu.a)*0.9)*cu.a; ALBEDO=vec3(0.03); ROUGHNESS=0.9; EMISSION=vec3(1.0,0.42*min(q,1.4)*0.75,0.12*min(q,1.2)*q*0.4)*q*2.2; }
	else { float gl=cu.a>1.02?0.0:cu.a; ALBEDO=cu.rgb; ROUGHNESS=mix(0.95,0.08,gl); SPECULAR=mix(0.2,0.9,gl); }
}
