// Sunlit headlands and translucent silk ribbons above the lagoon.
// @still
fn leaf(p: vec2f, axis: vec2f) -> vec4f {
  let u = dot(p,axis)/dot(axis,axis);
  if (u <= 0.0 || u >= 1.0) { return vec4f(0.0); }
  let arch = sin(3.14159*u);
  let v = dot(p,vec2f(-axis.y,axis.x))/dot(axis,axis)-0.065*arch;
  let edge = 0.179*pow(arch,0.83)-abs(v);
  if (edge < 0.0) { return vec4f(0.0); }
  let ribs = abs(fract((u-abs(v)*0.91)*10.0)-0.5);
  var c = mix(vec3f(0.045,0.46,0.04),vec3f(0.77,1.0,0.035),0.28+0.45*u+0.23*sin(19.0*v));
  c += 0.36*exp(-abs(v)*170.0)+0.12*exp(-ribs*14.0)+0.35*exp(-edge*180.0);
  let drop = (vec2f(u,v)-vec2f(0.62,-0.068))*18.0;
  let r = length(drop);
  if (r < 1.0) {
    c *= 0.71+0.45*drop.y;
    c += 0.55*pow(r,6.0)+1.2*exp(-12.0*dot(drop+0.33,drop+0.33));
  }
  return vec4f(c,smoothstep(0.0,0.008,edge));
}
fn paint(uv: vec2f) -> vec4f {
  let x = uv.x;
  let y = uv.y;
  let sun = (uv - vec2f(0.185,0.215)) * vec2f(scene.aspect,1.0);
  let d = length(sun);
  var c = vec3f(1.0,1.0,0.87);
  var a = 0.46*exp(-4.6*d)+0.98*exp(-24.0*d)+0.85*exp(-550.0*d*d);
  let arc = 0.17 + 0.42*sin(2.95*x+0.32);
  let width = 0.012 + 0.125*abs(x-0.46);
  let f = (y-arc)/width;
  a += 0.23*smoothstep(-1.0,0.0,f)*(1.0-smoothstep(0.0,0.025,f));
  a += 0.58*exp(-abs(f)*36.0)+0.3*exp(-abs(f+0.48)*42.0);
  // A pastel spectrum fades into the mist behind the towers.
  let band = (length((uv-vec2f(0.474,0.745))*vec2f(scene.aspect,1.0))-0.49)*21.0;
  let spectrum = 0.64+0.36*cos(vec3f(0.0,2.1,4.2)+band*3.0-2.2);
  let glow = 0.43*(1.0-smoothstep(0.36,1.0,abs(band)))*smoothstep(0.25,0.54,x);
  c = mix(c,spectrum,glow/max(0.001,a+glow));
  a += glow;
  let city = (x-0.662)*scene.aspect;
  if (abs(city)<0.25 && y>0.31 && y<0.68) {
    for (var i=0; i<2; i++) {
      let row = f32(i);
      let col = city/(0.024+0.011*row)+0.5+0.39*row;
      let seed = hash(vec2f(floor(col),row+3.0));
      let side = fract(col)-0.5;
      let peak = exp(-64.0*city*city);
      let roof = 0.606-peak*(0.096+0.155*seed-0.05*row)+0.032*side*side+0.024*side*(seed-0.5);
      if (y>roof && abs(side)<0.42 && peak>0.04) {
        let pane = 0.16*cos(8.0*side)+0.31*exp(-110.0*(side+0.23)*(side+0.23));
        let floorLine = 0.15*smoothstep(0.72,1.0,fract((y-roof)*116.0));
        c = mix(vec3f(0.21,0.68,0.87),vec3f(0.94,1.0,1.0),0.36+pane+floorLine+0.19*seed);
        c += 0.4*exp(-380.0*(y-roof))+0.32*smoothstep(0.34,0.42,abs(side));
        a = 0.67+0.25*row;
      }
    }
  }
  let farHill = 0.625-0.043*sin(x*8.0+2.2)-0.021*cos(15.0*x);
  let hill = 0.73-0.215*exp(-19.0*x*x)-0.256*exp(-23.0*(x-1.02)*(x-1.02));
  if (y > farHill) {
    c = mix(vec3f(0.74,0.98,0.42),vec3f(0.07,0.69,0.49),smoothstep(0.0,0.096,y-farHill));
    a = 0.88;
  }
  if (y > hill) {
    let h = y-hill;
    let grass = noise(uv*vec2f(940.0,350.0))*0.035 + fbm(uv*vec2f(25.0,52.0),4)*0.05;
    c = mix(vec3f(0.83,1.0,0.12),vec3f(0.29,0.81,0.024),smoothstep(0.0,0.075,h));
    c = mix(c,vec3f(0.008,0.49,0.22),smoothstep(0.06,0.21,h))+grass;
    c += 0.31*exp(-h*315.0);
    a = 1.0;
  }
  var color = vec4f(c,clamp(a,0.0,1.0));
  if (x*scene.aspect<0.36 && y<0.32) {
    let corner = vec2f(x*scene.aspect,y)+vec2f(0.024,0.022);
    color = over(color,leaf(corner,vec2f(0.105,0.292)));
    color = over(color,leaf(corner,vec2f(0.348,0.066)));
    color = over(color,leaf(corner,vec2f(0.239,0.179)));
  }
  return color;
}
