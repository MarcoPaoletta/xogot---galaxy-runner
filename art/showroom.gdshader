shader_type spatial;
render_mode cull_disabled;
uniform vec4 neon:source_color=vec4(.2,.8,1.,1.);
uniform float spacing=3.7;
uniform float choice=-30.;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 vec2 q=p.xz;
 vec2 uv=abs(fract(q/1.55)-.5);
 float seam=smoothstep(.479,.499,max(uv.x,uv.y));
 float edge=abs(q.x)+max(0.,-q.y-2.);
 vec3 base=mix(vec3(.095,.117,.21),vec3(.225,.251,.36),.44+.27*cos(q.x*2.03));
 base=mix(base,vec3(.02,.026,.067),seam*.8);
 float stripe=step(6.38,edge)*step(edge,6.47)+step(3.15,q.y)*step(q.y,3.23);
 float line=abs(q.y-.62);
 float bar=step(line,.035)*step(abs(q.x),5.75);
 vec2 pad=vec2(q.x-round(q.x/spacing)*spacing,q.y+1.45);
 float r=length(pad);
 float valid=step(abs(q.x-pad.x),5.1);
 float select=step(abs(choice-q.x+pad.x),.01);
 float ring=(1.-smoothstep(.92,1.,r))*valid;
 base=mix(base,vec3(.036,.03,.095),ring);
 vec3 accent=mix(neon.rgb,vec3(1.,.53,.045),select);
 float halo=valid*(smoothstep(.75,.8,r)-smoothstep(.84,.89,r));
 ALBEDO=base;
 ROUGHNESS=.55;
 EMISSION=neon.rgb*(stripe+bar*.5)+accent*(halo+ring*(.12+select*.26));
}
