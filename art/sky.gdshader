shader_type sky;
uniform sampler2D stars : source_color, filter_linear, repeat_enable;
void sky(){
 vec2 p=SKY_COORDS*vec2(4.,2.25)+vec2(.42,.14);
 vec2 uv=1.-abs(mod(p,2.)-1.);
 vec3 cloud=texture(stars,uv).rgb;
 COLOR=cloud*.83+vec3(.004,.001,.014);
}
