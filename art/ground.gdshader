shader_type spatial;
uniform vec4 soil : source_color = vec4(0.55,0.28,0.85,1.);
varying vec3 point;
void vertex(){point=VERTEX;}
float hash(vec3 v){v=fract(v*0.1031);v+=dot(v,v.yzx+33.33);return fract((v.x+v.y)*v.z);}
float noise(vec3 p){
 vec3 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(mix(hash(i),hash(i+vec3(1,0,0)),f.x),mix(hash(i+vec3(0,1,0)),hash(i+vec3(1,1,0)),f.x),f.y),
 mix(mix(hash(i+vec3(0,0,1)),hash(i+vec3(1,0,1)),f.x),mix(hash(i+vec3(0,1,1)),hash(i+1.),f.x),f.y),f.z);
}
void fragment(){
 float h=noise(point*.57)+.38*noise(point*2.4)+.14*noise(point*12.);
 float rim=pow(1.-max(0.,dot(NORMAL,VIEW)),3.);
 ALBEDO=soil.rgb*(.54+.6*h+.14*step(.8,h));
 EMISSION=soil.rgb*.14+rim*(soil.rgb*.65+vec3(.09,.12,.28));
 ROUGHNESS=.85;
}
