shader_type spatial;
render_mode blend_add,unshaded,cull_disabled,depth_draw_never;
float rand(vec2 p){return fract(sin(dot(p,vec2(21.17,51.1)))*4437.1);}
float noise(vec2 p){
 vec2 q=floor(p),f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(rand(q),rand(q+vec2(1,0)),f.x),mix(rand(q+vec2(0,1)),rand(q+vec2(1,1)),f.x),f.y);
}
void fragment(){
 vec2 uv=vec2(UV.x,1.-UV.y);
 vec2 v=uv*vec2(13.,5.)-vec2(0,TIME*3.5);
 float d=noise(v)+.47*noise(2.71*v+5.)+.24*noise(6.*v);
 float s=d*.82-uv.y*1.12-abs(uv.x-.5)*.68-.11;
 ALBEDO=vec3(1.6,.22,.014)+smoothstep(.18,.68,s)*vec3(1.5,1.,.27);
 ALPHA=smoothstep(-.11,.16,s)*smoothstep(0.,.06,uv.y)*smoothstep(.5,.36,abs(uv.x-.5));
}
