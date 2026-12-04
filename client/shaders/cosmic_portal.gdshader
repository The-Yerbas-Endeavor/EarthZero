shader_type spatial;
render_mode unshaded, cull_disabled;
uniform bool active = true;
float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise(vec2 p) {
 vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void fragment() {
 vec2 p=UV*2.0-1.0; float r=length(p);
 if(r>1.0) discard;
 if(!active) { ALBEDO=vec3(0.012,0.019,0.025); }
 else {
  float a=atan(p.y,p.x), t=TIME*0.24;
  vec2 swirl=vec2(cos(a+r*5.0-t),sin(a+r*5.0-t))*r;
  float dust=noise(swirl*13.0)+0.5*noise(swirl*31.0)+0.25*noise(swirl*67.0);
  float arms=pow(0.5+0.5*sin(a*3.0+sqrt(r)*15.0-t*3.0+dust*1.3),5.0);
  float core=exp(-r*13.0);
  float haze=arms*(0.25+0.55*dust)*(1.0-smoothstep(0.65,1.0,r));
  vec3 color=mix(vec3(0.008,0.015,0.055),vec3(0.16,0.035,0.31),dust*0.45);
  color+=mix(vec3(0.12,0.28,0.65),vec3(0.50,0.20,0.68),sin(a+r*7.0)*0.5+0.5)*haze*1.5;
  vec2 grid=swirl*85.0, cell=floor(grid), f=fract(grid)-0.5;
  float star=step(0.985,hash(cell))*exp(-dot(f,f)*110.0);
  color+=vec3(0.65,0.80,1.0)*star*(0.6+0.4*sin(TIME+hash(cell)*25.0));
  color+=vec3(0.65,0.82,1.0)*core*1.8;
  color+=vec3(0.05,0.36,0.58)*pow(r,18.0)*0.35;
  ALBEDO=color;
 }
}
