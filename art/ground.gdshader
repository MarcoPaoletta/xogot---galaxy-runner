shader_type spatial;
uniform vec4 soil : source_color = vec4(.53,.27,.74,1.);
varying vec3 p;
void vertex(){
 vec3 n=normalize(VERTEX);
 p=n*9.;
 VERTEX=p;
 NORMAL=n;
}
float hash(vec2 v){return fract(sin(dot(v,vec2(41.3,289.1)))*43758.5453);}
float noise(vec2 p0){
 vec2 i=floor(p0),f=fract(p0);f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void fragment(){
 vec2 uv=p.xz+p.y*.29;
 float h=noise(uv*.8)*.68+.22*noise(uv*4.)+.15*noise(uv*13.);
 float grain=noise(uv*38.);
 float rim=pow(1.-max(0.,dot(NORMAL,VIEW)),3.);
 vec3 col=soil.rgb*(.43+.69*h+.13*grain);
 vec2 c=fract(uv*.39)-.5;
 float r=length(c);
 float cr=hash(floor(uv*.39));
 if(cr>.56){
  float s=.095+.18*cr;
  col*=.48+.52*smoothstep(s-.065,s,r)+.31*(1.-smoothstep(0.,.037,abs(r-s)));
 }
 float trail=abs(p.x+.47*sin(p.z*.87));
 col*=1.+.21*(1.-smoothstep(1.7,2.7,trail))-.22*smoothstep(3.,5.,trail);
 float arrow=abs(p.z+4.75-abs(p.x)*.63);
 float guide=(1.-smoothstep(.09,.15,arrow))*(1.-step(1.22,abs(p.x)))*step(0.,p.y);
 ALBEDO=col;
 EMISSION=vec3(.04,.69,.96)*guide+rim*(soil.rgb*.38+vec3(.035,.05,.16));
 ROUGHNESS=.88;
}
