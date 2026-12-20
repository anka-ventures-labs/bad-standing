shader_type spatial;
render_mode unshaded, cull_disabled,depth_draw_never;
void fragment(){
 vec2 v=UV-.5;
 ALBEDO=vec3(.016,.006,.018);
 ALPHA=.58*exp(-dot(v,v)*19.)+.23*exp(-dot(v,v)*86.);
}
