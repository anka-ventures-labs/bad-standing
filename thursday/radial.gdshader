shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,blend_add;
uniform vec4 tint:source_color;
void vertex(){
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
 float r=length(UV-.5)*2.;
 ALBEDO=tint.rgb;
 ALPHA=tint.a*(exp(-r*r*5.)*.4+exp(-r*r*42.)*.62)*clamp(1.-r,0.,1.);
}
