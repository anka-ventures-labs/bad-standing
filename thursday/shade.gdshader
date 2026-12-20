shader_type canvas_item;
void fragment(){
 vec2 xy=(UV-.5)*vec2(1.1,1.);
 float a=smoothstep(.05,.58,dot(xy,xy))*.48;
 COLOR=vec4(.044,.012,.039,a+.23*smoothstep(.81,1.,UV.y)+.11*(1.-smoothstep(.0,.19,UV.y)));
}
