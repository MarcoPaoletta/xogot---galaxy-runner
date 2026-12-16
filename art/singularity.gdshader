shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform bool sun=false;
uniform vec4 tint : source_color = vec4(1.,.36,.12,1.);
void vertex(){
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz*length(MODEL_MATRIX[0].xyz),0.),vec4(INV_VIEW_MATRIX[1].xyz*length(MODEL_MATRIX[1].xyz),0.),vec4(INV_VIEW_MATRIX[2].xyz*length(MODEL_MATRIX[2].xyz),0.),MODEL_MATRIX[3]);
}
void fragment(){
 vec2 p=(UV-.5)*2.;
 p=mat2(vec2(.96,.28),vec2(-.28,.96))*p;
 float r=length(p);
 float angle=atan(p.y,p.x);
 float halo=exp(-abs(r-.28)*7.);
 float edge=exp(-abs(r-.28)*65.);
 float band=length(vec2(p.x,p.y*6.));
 float disk=(1.-smoothstep(.72,.99,band))*smoothstep(.24,.32,band);
 float streak=.7+.3*sin(band*128.+angle*4.-TIME*2.);
 if(sun){
  float heat=.5+.5*sin(angle*23.+TIME)*cos(angle*15.-TIME*.7);
  float rays=exp(-max(0.,r-.28)*(9.-heat*4.));
  ALBEDO=tint.rgb*(1.+2.*rays)+vec3(1.,.8,.36)*(1.-smoothstep(.1,.29,r));
  ALPHA=rays*(1.-smoothstep(.68,1.,r));
 }else{
  float swirl=.77+.23*sin(110.*r-3.*angle+TIME*3.);
  float light=halo*swirl+edge*3.+disk*streak*1.6;
  ALBEDO=tint.rgb*light+vec3(.74,.43,.27)*edge;
  ALPHA=clamp(halo+disk*.8+edge,0.,1.)*(1.-smoothstep(.84,1.,r));
  if(r<.27){ALBEDO=vec3(.001,0.,.008);ALPHA=1.;}
 }
}
