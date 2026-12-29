// Floating glass with a curved sky reflection and pearlescent rim.
fn bead(uv: vec2f, center: vec2f, radius: f32, phase: f32) -> vec4f {
  let local = (uv-center)*vec2f(scene.aspect,1.0);
  let bounds = 1.65*radius+0.027;
  if (dot(local,local)>bounds*bounds) { return vec4f(0.0); }
  let t = scene.time*0.24 + phase;
  let metric = vec2f(scene.aspect,1.0);
  let drift = vec2f(0.012*sin(t),0.023*cos(0.74*t));
  let away = (center-0.5-0.5*scene.pointer)*metric+drift;
  let dist = length(away)/radius;
  let contact = 1.0-smoothstep(0.12,0.97,dist);
  let push = away*0.32*(1.0-smoothstep(0.9,2.2,dist));
  let p = (local-drift-push)/(radius*(1.0+0.31*contact));
  let r2 = dot(p,p);
  if (r2 > 1.04) { return vec4f(0.0); }
  let z = sqrt(max(0.0,1.0-r2));
  let rim = pow(1.0-z,2.0);
  let line = exp(-abs(r2-0.934)*47.0);
  let cap = (1.0-smoothstep(-0.42,-0.39,p.y+0.19*p.x+0.26*p.x*p.x))*smoothstep(0.16,0.41,z);
  let spot = (p-vec2f(-0.41,-0.63))*vec2f(5.0,9.0);
  let flash = exp(-dot(spot,spot));
  let caustic = exp(-abs(r2-0.71)*10.0)*smoothstep(0.39,0.83,p.y+0.2*p.x);
  var c = mix(vec3f(0.008,0.36,0.82),vec3f(0.04,0.98,0.95),smoothstep(-0.22,0.85,p.y));
  c += vec3f(0.78,0.65,0.31)*caustic + vec3f(0.72,0.81,0.84)*cap*(0.35+z*0.68);
  c += 1.6*flash + line*vec3f(1.0,0.91,0.99) + rim*vec3f(0.83,0.9,1.0);
  let a = 0.13+0.31*r2+rim+line+flash+cap*0.49+caustic*0.42;
  let shell = min(1.0,a)*(1.0-smoothstep(0.98,1.02,r2));
  let burst = smoothstep(0.0,0.42,contact)*(1.0-contact)*line;
  return vec4f(c+burst,shell*(1.0-smoothstep(0.0,0.66,contact))+burst*0.65);
}
// Local coordinates point toward the nose; the tail trails the body wave.
fn clownfish(uv: vec2f, origin: vec2f, scale: f32, facing: f32, phase: f32) -> vec4f {
  let t = scene.time + phase;
  let drift = vec2f(0.052*sin(t*0.28),0.024*sin(t*0.57));
  let metric = vec2f(scene.aspect,1.0);
  let cursor = 0.5+0.5*scene.pointer;
  let delta = (cursor-origin)*metric-drift;
  let interest = smoothstep(0.62,0.73,cursor.y)*(1.0-smoothstep(0.08,0.39,length(delta)));
  let lane = select(0.038,-0.071,scale<0.05);
  let swim = drift+interest*(delta*0.65+vec2f(0.0,lane));
  let offset = vec2f(swim.x,clamp(origin.y+swim.y,0.682+scale,0.995-scale)-origin.y);
  let q = ((uv-origin)*metric-offset)*vec2f(facing,1.0)/scale;
  if (abs(q.x+0.36)>1.52 || abs(q.y)>1.1) { return vec4f(0.0); }
  let p = turn(q,0.12+0.11*cos(t*0.57));
  let x = p.x;
  let y = p.y - 0.09*smoothstep(0.3,1.6,-x)*sin(t*3.4+x*2.6);
  let ink = vec3f(0.045,0.038,0.065);
  let orange = vec3f(1.0,0.355,0.012);
  let white = vec3f(1.0,0.99,0.94);

  // A rounded fan with a narrow root and a black trailing margin.
  let u = (-x-0.77)/(0.78+0.075*sin(t*3.4));
  let tail = max(abs(y)-0.115-0.38*u,0.51*(length(vec2f((u-0.53)*1.94,y*2.42))-1.0));
  let dorsal = length(vec2f((x+0.16)*0.87,(y+0.42)*2.3))-0.61;
  let lower = length(vec2f((x+0.39)*1.2,(y-0.38)*1.7))-0.33;
  let fin = min(tail,min(dorsal,lower));
  var c = mix(ink,orange+0.065*sin(y*56.0),1.0-smoothstep(-0.095,-0.05,fin));
  var a = 1.0-smoothstep(-0.022,0.022,fin);

  let h = y/(0.53+0.17*x);
  let r = length(vec2f(x,h));
  if (r < 1.04) {
    let z = sqrt(max(0.0,1.0-r*r));
    let headBand = abs(x-0.43+0.24*y*y+0.08*y)-0.099;
    let saddle = abs(x+0.17+0.15*y-0.108*exp(-35.0*y*y))-0.121;
    let stem = abs(x+0.785+0.13*y)-0.063;
    let band = min(headBand,min(saddle,stem));
    var body = mix(ink,orange,smoothstep(0.026,0.057,band));
    body = mix(body,white,1.0-smoothstep(-0.015,0.014,band));
    body *= 0.71+0.29*z;
    body += vec3f(0.24,0.25,0.22)*exp(-17.0*(h+0.49)*(h+0.49))*z;
    body = mix(body,ink,smoothstep(0.91,0.987,r)*0.86);
    let wing = length(vec2f((x-0.115)*1.14,(y-0.15+0.46*x)*1.84))-0.226;
    let wingColor = mix(orange,ink,smoothstep(-0.073,-0.026,wing));
    body = mix(body,wingColor,1.0-smoothstep(-0.022,0.016,wing));
    let eye = vec2f(x-0.718,y+0.092);
    body = mix(body,vec3f(1.0,0.79,0.26),1.0-smoothstep(0.108,0.14,length(eye)));
    body = mix(body,ink,1.0-smoothstep(0.08,0.11,length(eye)));
    body += vec3f(1.3)*exp(-690.0*dot(eye+0.035,eye+0.035));
    let cover = 1.0-smoothstep(0.96,1.035,r);
    c = mix(c,body,cover);
    a = max(a,cover);
  }
  return vec4f(c,a);
}
// Two pairs of iridescent wings fold around a narrow body.
fn morpho(uv: vec2f, anchor: vec2f, size: f32, phase: f32) -> vec4f {
  let t = scene.time+phase;
  let flight = vec2f(0.083*sin(0.54*t),0.042*sin(0.92*t)+0.012*sin(2.2*t));
  let q = ((uv-anchor)*vec2f(scene.aspect,1.0)-flight)/size;
  if (dot(q,q)>2.8) { return vec4f(0.0); }
  let p = turn(q,0.58*cos(t*0.54)-0.21);
  let flap = 0.64+0.35*sin(10.0*t+sin(t));
  let x = abs(p.x)/flap;
  let upper = length(vec2f((x-0.56)*1.77,(p.y+0.44*x+0.095)*2.14));
  let lower = length(vec2f((x-0.42)*2.33,(p.y-0.32)*2.49));
  let edge = min(upper,lower);
  let body = length(p*vec2f(11.0,1.55));
  let navy = vec3f(0.015,0.07,0.225);
  let blue = mix(vec3f(0.025,0.24,0.98),vec3f(0.14,1.0,1.0),flap*(1.0-0.6*edge));
  var c = mix(blue,navy,smoothstep(0.65,0.88,edge));
  c += 0.92*exp(-95.0*dot(vec2f(x-0.86,p.y+0.74),vec2f(x-0.86,p.y+0.74)));
  return vec4f(mix(c,navy,1.0-smoothstep(0.5,1.0,body)),1.0-smoothstep(0.9,1.06,min(edge,body)));
}

fn paint(uv: vec2f) -> vec4f {
  if (abs(uv.x-0.5)<0.04 && (uv.x-0.322)*scene.aspect>0.26 && (0.755-uv.x)*scene.aspect>0.23) { return vec4f(0.0); }
  let t = scene.time*0.28;
  let curve = 0.44+0.135*sin(5.8*uv.x+0.52*sin(t))+0.035*cos(t+uv.x*9.0);
  let k = (uv.y-curve)/(0.039+0.026*cos(8.0*uv.x-t));
  let silk = exp(-k*k)*0.21+0.51*exp(-abs(k-0.64)*24.0)+0.27*exp(-abs(k+0.7)*21.0);
  let light = mix(vec3f(0.1,0.94,1.0),vec3f(0.92,1.0,0.54),0.5+0.5*sin(t*2.0+9.0*uv.x));
  var b = vec4f(light+0.18,silk*smoothstep(0.04,0.39,abs(uv.x-0.5)));
  if (uv.y>0.17 && uv.y<0.61) {
    b = over(b,morpho(uv,vec2f(0.165,0.386),0.038,0.0));
    b = over(b,morpho(uv,vec2f(0.269,0.304),0.024,3.6));
    b = over(b,morpho(uv,vec2f(0.904,0.459),0.03,7.2));
  }
  if ((uv.x-0.322)*scene.aspect < 0.26) {
    if (uv.y > 0.62) {
      b = over(b,clownfish(uv,vec2f(0.22,0.849),0.077,1.0,0.0));
      b = over(b,clownfish(uv,vec2f(0.322,0.754),0.045,1.0,3.4));
    }
    b = over(b,bead(uv,vec2f(0.087,0.721),0.102,4.8));
    b = over(b,bead(uv,vec2f(0.165,0.575),0.039,3.1));
    b = over(b,bead(uv,vec2f(0.049,0.44),0.021,1.7));
  }
  if ((0.755-uv.x)*scene.aspect < 0.23) {
    if (uv.y > 0.62) {
      b = over(b,clownfish(uv,vec2f(0.794,0.795),0.062,-1.0,7.6));
      return over(b,bead(uv,vec2f(0.959,0.902),0.077,5.5));
    }
    b = over(b,bead(uv,vec2f(0.866,0.299),0.144,0.0));
    b = over(b,bead(uv,vec2f(0.755,0.422),0.049,2.7));
    b = over(b,bead(uv,vec2f(0.926,0.093),0.032,1.9));
  }
  return b;
}
