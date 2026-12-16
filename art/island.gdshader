shader_type spatial;
varying vec3 p;
void vertex(){
 vec3 v=VERTEX;
 v.xz*=6.1;
 v.y=min(0.,v.y*4.5);
 VERTEX=v;
 p=v;
 if(v.y>=-.01){NORMAL=vec3(0.,1.,0.);}
}
float lane(vec2 a,vec2 b){
 vec2 s=b-a;
 return length(a+s*clamp(dot(p.xz-a,s)/dot(s,s),0.,1.)-p.xz);
}
void fragment(){
 vec2 q=p.xz;
 float m=sin(q.x*4.)*sin(q.y*3.)+.6*sin(q.x*7.3+q.y*9.);
 vec3 land=mix(vec3(.12,.075,.31),vec3(.49,.28,.63),smoothstep(-1.,1.,m));
 float d=min(lane(vec2(-7.,.45),vec2(7.,.45)),min(lane(vec2(0.,5.),vec2(0.,-3.)),abs(length(q)-6.3)));
 d=min(d,min(lane(vec2(-6.,-3.),vec2(-6.,.5)),lane(vec2(6.,-3.),vec2(6.,.5))));
 float seam=step(.95,max(fract(q.x*.8),fract(q.y*.8)));
 vec3 road=mix(vec3(.24,.27,.38),vec3(.13,.16,.24),seam);
 road=mix(road,vec3(.93,.55,.1),step(.89,d));
 road=mix(road,vec3(.89,.87,.8),step(1.01,d));
 vec3 col=mix(road,land,smoothstep(1.12,1.16,d));
 for(int i=-1;i<=1;i++){
  float r=distance(q,vec2(float(i)*6.,-3.));
  col=mix(col,vec3(.26,.32,.48),1.-smoothstep(2.72,2.85,r));
  col*=.46+.54*smoothstep(1.95,3.34,r);
 }
 if(p.y<-.08){col=mix(vec3(.08,.045,.16),vec3(.17,.09,.23),step(.4,fract(p.y*.45+m*.03)));}
 ALBEDO=col;
 ROUGHNESS=.76;
}
