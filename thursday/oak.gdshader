shader_type spatial;
render_mode cull_disabled;
uniform sampler2D oak:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D marble:source_color,filter_linear_mipmap,repeat_enable;
varying vec3 p;
varying vec3 n;
varying vec3 tint;
void vertex(){
 p=VERTEX;
 n=abs(NORMAL);
 tint=COLOR.rgb;
}
void fragment(){
 vec2 st=(n.y>.65)?p.xz:vec2(p.y,n.x>.65?p.z:p.x);
 vec3 c=tint;
 #if CURRENT_RENDERER != RENDERER_COMPATIBILITY
 c=pow(c,vec3(2.2));
 #endif
 float metal=step(.77,tint.r)*step(.43,tint.g)*(1.0-step(.44,tint.b));
 float stone=step(.8,tint.r)*step(.6,tint.g)*step(.45,tint.b);
 vec3 grain=texture(oak,st*.54).rgb;
 vec3 rock=texture(marble,st*.46).rgb;
 float cavity=smoothstep(0.,.53,p.y)*.45+.55;
 ALBEDO=c*mix(mix(vec3(.53)+grain*1.6,vec3(1.12),metal),.25+rock,stone)*cavity;
 METALLIC=.52*metal;
 ROUGHNESS=mix(.54,.29,metal)+grain.r*.15;
}
