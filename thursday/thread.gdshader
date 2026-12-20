shader_type spatial;
uniform sampler2D base_tex:source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D norm_tex:hint_normal;
uniform int variant;
void fragment(){
 vec3 c=texture(base_tex,UV).rgb;
 #if CURRENT_RENDERER != RENDERER_COMPATIBILITY
 c=pow(c,vec3(.4545));
 #endif
 float l=dot(c,vec3(.3,.5,.2));
 if(variant==1){c=mix(c,vec3(.18,.64,.48)*l*1.45,smoothstep(.012,.12,c.b-c.g));}
 if(variant==2){c=mix(c,l*vec3(.64,.116,.18),smoothstep(.012,.11,c.r-c.g)*smoothstep(-.04,.015,c.b-c.g)*smoothstep(.07,.21,UV.x)*smoothstep(.07,.21,1.-UV.x));}
 if(variant==3){c=mix(c,vec3(1.02,.49,.45)*l,smoothstep(.02,.32,l)*smoothstep(.17,.28,min(UV.x,1.-UV.x)));}
 #if CURRENT_RENDERER != RENDERER_COMPATIBILITY
 c=pow(c,vec3(2.2));
 #endif
 ALBEDO=c;
 NORMAL_MAP=texture(norm_tex,UV).rgb;
 ROUGHNESS=.68;
}
