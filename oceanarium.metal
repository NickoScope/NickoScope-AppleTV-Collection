// @id oceanarium
// @level 2
// @name.en Oceanarium
// @name.ru Океанариум
// @clock corner
// A kind of fish. h: half its height against half its length. tail, tailH: the tail's length and half height; fork: how
// deep it is cut. dors, anal: the fins' height. pat: 0 plain, 1 dark bars (n of them), 2 a neon's stripe, 3 spots,
// 4 a clownfish's bands, 5 a tang's mark, 6 a shark's two tones, 7 a net of pale dots. a: the back, b: the belly,
// pc: the pattern, fin: the fins.
struct Sp { float h; float tail; float tailH; float fork; float dors; float anal; int pat; float n; float3 a; float3 b; float3 pc; float3 fin; };
constant Sp SP[14] = {
  { 0.56, 0.95, 0.78, 0.55, 0.42, 0.34, 0, 0.0, float3(0.95, 0.22, 0.02), float3(1.00, 0.55, 0.10), float3(1.0), float3(1.00, 0.36, 0.05) },     // 0 goldfish
  { 1.05, 0.55, 0.60, 0.25, 1.25, 1.35, 1, 3.0, float3(0.62, 0.63, 0.60), float3(0.90, 0.90, 0.84), float3(0.02, 0.02, 0.02), float3(0.55, 0.55, 0.50) }, // 1 angelfish
  { 0.52, 0.50, 0.50, 0.45, 0.36, 0.28, 1, 4.0, float3(0.80, 0.50, 0.08), float3(0.95, 0.82, 0.40), float3(0.02, 0.02, 0.02), float3(0.90, 0.10, 0.02) }, // 2 tiger barb
  { 0.30, 1.00, 0.80, 0.05, 0.30, 0.16, 0, 0.0, float3(0.30, 0.36, 0.28), float3(0.62, 0.66, 0.56), float3(1.0), float3(0.95, 0.20, 0.55) },     // 3 guppy
  { 0.24, 0.42, 0.34, 0.50, 0.20, 0.16, 2, 0.0, float3(0.16, 0.22, 0.12), float3(0.75, 0.78, 0.74), float3(0.05, 0.75, 1.00), float3(0.55, 0.60, 0.60) }, // 4 neon
  { 0.40, 0.45, 0.42, 0.35, 0.40, 0.14, 3, 0.0, float3(0.42, 0.34, 0.22), float3(0.80, 0.74, 0.60), float3(0.10, 0.08, 0.05), float3(0.50, 0.42, 0.30) }, // 5 corydoras
  { 0.50, 0.45, 0.50, 0.15, 0.30, 0.24, 4, 0.0, float3(0.95, 0.30, 0.02), float3(1.00, 0.45, 0.05), float3(1.0), float3(0.95, 0.33, 0.03) },     // 6 clownfish
  { 0.58, 0.48, 0.50, 0.30, 0.30, 0.26, 5, 0.0, float3(0.02, 0.10, 0.75), float3(0.05, 0.22, 0.90), float3(0.01, 0.01, 0.04), float3(0.95, 0.75, 0.02) }, // 7 blue tang
  { 0.70, 0.40, 0.50, 0.20, 0.42, 0.40, 0, 0.0, float3(0.95, 0.72, 0.02), float3(1.00, 0.85, 0.10), float3(1.0), float3(0.98, 0.78, 0.05) },     // 8 yellow tang
  { 0.74, 0.36, 0.44, 0.10, 0.46, 0.40, 1, 2.0, float3(0.92, 0.88, 0.70), float3(1.00, 0.86, 0.20), float3(0.02, 0.02, 0.02), float3(0.98, 0.80, 0.10) }, // 9 butterflyfish
  { 0.20, 0.40, 0.34, 0.60, 0.16, 0.12, 0, 0.0, float3(0.20, 0.30, 0.38), float3(0.82, 0.88, 0.92), float3(1.0), float3(0.45, 0.55, 0.60) },     // 10 a silver one of the shoal
  { 0.20, 0.44, 0.50, 0.65, 0.40, 0.10, 6, 0.0, float3(0.24, 0.29, 0.34), float3(0.80, 0.83, 0.85), float3(0.05), float3(0.22, 0.27, 0.32) },    // 11 reef shark
  { 0.19, 0.40, 0.46, 0.60, 0.30, 0.08, 7, 0.0, float3(0.10, 0.17, 0.24), float3(0.76, 0.80, 0.82), float3(0.75, 0.82, 0.86), float3(0.10, 0.16, 0.22) }, // 12 whale shark
  { 0.46, 0.42, 0.50, 0.12, 0.30, 0.24, 3, 0.0, float3(0.34, 0.24, 0.16), float3(0.62, 0.52, 0.40), float3(0.10, 0.07, 0.05), float3(0.36, 0.26, 0.18) }, // 13 grouper
};

// One fish over what is there. pos: its middle; size: half its length; face: -1..1, the way it swims, less than 1 while
// it turns; beat: where its tail is in its stroke; far 0..1: how much water is between it and the glass; water: that
// water's colour; light: how much light its depth has. hue: turns the colour of a guppy's tail, each its own.
static float3 fish(float3 dst, float2 p, float2 pos, float size, float face, int kind, float beat, float far, float3 water, float light, float hue, float px) {
  float2 q = (p - pos) / size;
  if (abs(q.x) > 2.3 || abs(q.y) > 2.6) return dst;
  Sp s = SP[kind];
  float dir = face >= 0.0 ? 1.0 : -1.0, turn = max(abs(face), 0.20);
  q.x = q.x * dir / turn;
  if (abs(q.x) > 2.3) return dst;
  float aa = px / size * 1.2;
  q.y -= sin(q.x * 2.4 + beat) * 0.11 * smoothstep(0.55, -1.5, q.x);            // the stroke runs down the body to the tail
  float t = clamp(q.x, -1.0, 1.0);
  float prof = sqrt(max(1.0 - t * t, 0.0)) * mix(0.42, 1.0, smoothstep(-1.0, 0.10, t));
  prof = max(prof, 0.17 * step(q.x, -0.4) * step(-1.02, q.x));                 // the stem of the tail
  if (kind == 1) prof = max(0.0, 1.0 - abs(t + 0.05) * 1.05) * 0.95 + 0.12 * step(abs(t), 0.98);      // the angelfish is a lozenge
  float top = s.h * prof;
  float body = abs(q.x) <= 1.0 ? abs(q.y) - top : 1.0;

  float tx = (-0.90 - q.x) / s.tail;                                           // along the tail, 0 at its root
  float fan = s.tailH * pow(clamp(tx, 0.0, 1.0), 0.72) * (1.0 + 0.10 * sin(beat * 1.0 + tx * 2.0));
  float cut = s.fork * s.tailH * max(tx - 0.40, 0.0) / 0.60;
  float tail = (tx >= 0.0 && tx <= 1.0) ? max(abs(q.y) - fan, cut - abs(q.y)) : 1.0;
  float ud = (q.x + 0.55) / 1.05;                                              // along the back, where the fin on it stands
  float dfin = (ud >= 0.0 && ud <= 1.0 && q.y > 0.0) ? q.y - (top + s.dors * pow(sin(ud * 3.14159), 0.65) * (1.0 - 0.35 * ud)) : 1.0;
  float ua = (q.x + 0.75) / 0.80;
  float afin = (ua >= 0.0 && ua <= 1.0 && q.y < 0.0) ? -q.y - (top + s.anal * pow(sin(ua * 3.14159), 0.65) * (0.65 + 0.35 * ua)) : 1.0;
  if (kind == 1) {                                                             // long trailing fins, above and below
    dfin = (ud >= 0.0 && ud <= 1.0 && q.y > 0.0) ? q.y - (top + s.dors * pow(1.0 - ud, 1.6) * smoothstep(0.0, 0.15, ud) + 0.05) : 1.0;
    afin = (ud >= 0.0 && ud <= 1.0 && q.y < 0.0) ? -q.y - (top + s.anal * pow(1.0 - ud, 1.6) * smoothstep(0.0, 0.15, ud) + 0.05) : 1.0;
  }
  if (kind >= 11 && kind <= 12) {                                              // a shark's fin: one stiff triangle, and the upper lobe of the tail the longer
    float us = (q.x + 0.05) / 0.50;
    dfin = (us >= 0.0 && us <= 1.0 && q.y > 0.0) ? q.y - (top + s.dors * (1.0 - us) * smoothstep(0.0, 0.25, us) * 1.6) : 1.0;
    tail = (tx >= 0.0 && tx <= 1.0) ? max(abs(q.y - 0.18 * tx) - fan * (q.y > 0.18 * tx ? 1.0 : 0.62), cut - abs(q.y - 0.18 * tx)) : 1.0;
  }
  float fins = min(min(tail, dfin), afin);
  float2 pf = float2(q.x - 0.18, q.y + top * 0.45);                            // the side fin, beating
  float pec = length(rot(pf, 0.5 + 0.35 * sin(beat * 1.3)) * float2(1.0, 2.6)) - (kind >= 11 && kind <= 12 ? 0.34 : 0.22);
  if (body > aa && fins > aa && pec > aa) return dst;

  float v = clamp(q.y / max(top, 0.05), -1.0, 1.0);                            // -1 the belly, 1 the back
  float3 col = mix(s.b, s.a, smoothstep(-0.55, 0.60, v));
  float3 finC = s.fin;
  if (kind == 3) { finC = pal(hue, float3(0.60, 0.45, 0.50), float3(0.45, 0.45, 0.45), float3(1.0), float3(0.0, 0.33, 0.67)); }
  if (s.pat == 1) {
    float bars = step(fract((q.x + 1.0) * 0.5 * s.n + 0.30), 0.36);
    col = mix(col, s.pc, bars * (kind == 9 ? step(0.45, q.x) + step(q.x, -0.55) : 1.0) * 0.92);
  } else if (s.pat == 2) {
    col = mix(col, float3(0.90, 0.06, 0.03), step(q.x, 0.05) * step(v, 0.10) * step(-0.75, v));
    float stripe = smoothstep(0.24, 0.10, abs(v - 0.30)) * step(-0.85, q.x) * step(q.x, 0.80);
    col = mix(col, s.pc * 1.6, stripe);
  } else if (s.pat == 3) {
    col = mix(col, s.pc, smoothstep(0.58, 0.70, vnoise(q * float2(9.0, 11.0) + float(kind) * 7.0)) * 0.75);
  } else if (s.pat == 4) {
    float w = min(min(abs(q.x - 0.52), abs(q.x + 0.05)), abs(q.x + 0.66) + 0.03);
    col = mix(col, float3(0.02), smoothstep(0.16, 0.13, w));
    col = mix(col, float3(0.96), smoothstep(0.115, 0.095, w));
  } else if (s.pat == 5) {
    float mark = max(-(length((q - float2(-0.10, 0.02)) * float2(0.9, 1.9)) - 0.36), abs(q.y - 0.06) - 0.36);
    col = mix(col, s.pc, smoothstep(0.03, -0.03, mark) * step(-0.72, q.x) * step(q.x, 0.50));
    col = mix(col, s.fin, step(q.x, -0.80));
  } else if (s.pat == 6) {
    col = mix(s.b, s.a, smoothstep(-0.30, -0.05, v + 0.08 * sin(q.x * 5.0)));
    col *= 1.0 - 0.5 * smoothstep(0.012, 0.0, abs(fract(q.x * 14.0) - 0.5) * 0.07) * step(0.30, q.x) * step(q.x, 0.52) * step(abs(v), 0.5);     // the gills
  } else if (s.pat == 7) {
    col = mix(s.b, s.a, smoothstep(-0.45, -0.15, v));
    float2 dg = float2(q.x * 11.0, v * 3.2);
    float dots = smoothstep(0.26, 0.14, length(fract(dg + float2(0.0, 0.5 * fmod(floor(dg.x), 2.0))) - 0.5));
    col = mix(col, s.pc, dots * step(-0.1, v) * 0.85);
  }
  col *= 0.62 + 0.50 * smoothstep(-1.0, 1.0, v);                               // the light comes from above
  col += float3(0.30) * exp(-pow((v - 0.42) * 4.5, 2.0)) * step(body, 0.0) * 0.5;       // and lies along the back
  float2 e = q - float2(0.66, top * 0.22);
  float eye = length(e) - (kind >= 11 && kind <= 12 ? 0.035 : 0.095);
  col = mix(col, float3(0.92, 0.90, 0.80), smoothstep(aa, -aa, eye));
  col = mix(col, float3(0.01), smoothstep(aa, -aa, eye + (kind >= 11 && kind <= 12 ? 0.008 : 0.045)));

  float finA = smoothstep(aa, -aa, fins) * 0.86;
  float3 finCol = finC * (0.86 + 0.14 * sin(q.y * 46.0 + q.x * 8.0)) * (0.55 + 0.45 * smoothstep(-1.0, 1.0, v));        // the fin's rays
  float bodyA = smoothstep(aa, -aa, body);
  float pecA = smoothstep(aa, -aa, pec) * 0.55 * (1.0 - step(body, -0.0) * 0.0);
  float3 thing = mix(finCol, col, bodyA);
  thing = mix(thing, finC * 0.9, pecA * bodyA);
  float alpha = max(bodyA, finA);
  thing = mix(thing * light, water, far);
  return mix(dst, thing, alpha * (1.0 - far * 0.35));
}

// Where a fish is at time t on its own way: xy, and z how it faces (-1..1). i tells the fish apart.
static float3 swim(float i, float t, float2 centre, float2 range, float speed) {
  float a = t * speed + i * 2.399;
  float x = sin(a) + 0.22 * sin(2.3 * a + i * 1.7);
  float vx = cos(a) + 0.506 * cos(2.3 * a + i * 1.7);
  float y = sin(a * 0.63 + i * 1.3) + 0.35 * sin(a * 1.7 + i * 4.1);
  return float3(centre + range * float2(x / 1.22, y / 1.35), clamp(vx / 0.45, -1.0, 1.0));
}

// Light broken by the surface, walking over what lies below it.
static float caustics(float2 p, float t) {
  float a = sin(p.x * 9.0 + sin(p.y * 7.0 + t * 0.9) * 1.6 + t * 0.7);
  float b = sin(p.x * 5.3 - t * 0.55 + sin(p.y * 11.0 - t * 0.4) * 1.3);
  float c = sin((p.x + p.y) * 7.1 + t * 0.6 + sin(p.x * 3.0) * 2.0);
  return pow(clamp(1.0 - abs(a * b + 0.35 * c), 0.0, 1.0), 5.0);
}
// Bubbles going up in a column round x0: 1 on a bubble's rim.
static float bubbles(float2 p, float t, float x0, float width, float bottom) {
  float s = 0.0;
  for (int i = 0; i < 3; i++) {
    float fi = float(i);
    float sc = 26.0 + 14.0 * fi;
    float2 g = float2((p.x - x0) * sc + sin(p.y * 6.0 + t * 2.0 + fi) * 0.5, (p.y - t * (0.38 + 0.13 * fi)) * sc);
    float2 id = floor(g);
    float h = hash21(id + fi * 5.0);
    float d = length(fract(g) - 0.5 - (hash22(id + 2.0) - 0.5) * 0.5);
    float r = 0.10 + 0.16 * h;
    float in = step(abs(p.x - x0), width * (0.6 + 0.8 * (p.y - bottom))) * step(bottom, p.y) * step(0.72, h);
    s += (smoothstep(0.05, 0.0, abs(d - r)) + 0.8 * smoothstep(0.06, 0.0, length(fract(g) - 0.5 - (hash22(id + 2.0) - 0.5) * 0.5 - float2(-r * 0.4, r * 0.4)))) * in;
  }
  return s;
}// A coral head: which kind by k. Returns its colour and, in w, how much of the point it covers.
static float4 coral(float2 q, int k, float t, float px) {
  float a = 0.0;
  float3 col = float3(0.0);
  if (k == 0) {                                                               // branching: a hand of fingers
    float d = 1.0;
    for (int i = 0; i < 7; i++) {
      float fi = float(i);
      float ang = -1.1 + 0.37 * fi + 0.05 * sin(t * 0.6 + fi);
      float len = 0.30 + 0.16 * hash21(float2(fi, 3.0));
      float2 tip = len * float2(sin(ang), cos(ang));
      d = min(d, sdSeg(q, float2(0.0), tip) - 0.030 * (1.0 - 0.5 * clamp(dot(q, tip) / dot(tip, tip), 0.0, 1.0)));
      d = min(d, sdSeg(q, tip * 0.55, tip * 0.55 + 0.14 * float2(sin(ang + 0.7), cos(ang + 0.7))) - 0.018);
    }
    a = smoothstep(px, -px, d);
    col = float3(0.62, 0.16, 0.62) * (0.6 + 0.7 * smoothstep(-0.03, 0.02, -d - 0.012 + q.y * 0.02));
  } else if (k == 1) {                                                        // brain: a dome with its maze
    float d = length(q * float2(1.0, 1.35)) - 0.26;
    a = smoothstep(px, -px, d) * step(0.0, q.y);
    float maze = sin(q.x * 60.0 + sin(q.y * 44.0) * 2.5) * sin(q.y * 52.0 + sin(q.x * 38.0) * 2.5);
    col = float3(0.80, 0.56, 0.10) * (0.55 + 0.35 * smoothstep(-0.2, 0.2, maze)) * (0.6 + 0.7 * q.y / 0.2);
  } else if (k == 2) {                                                        // a sea fan, swaying
    float2 f = float2(q.x - 0.10 * q.y * sin(t * 0.7), q.y);
    float d = length(f * float2(1.0, 0.85) - float2(0.0, 0.20)) - 0.27;
    float net = abs(sin(atan2(f.x, f.y) * 26.0)) * abs(sin(length(f) * 70.0));
    a = smoothstep(px, -px, d) * step(0.0, f.y) * smoothstep(0.05, 0.25, net + 0.15);
    col = float3(0.95, 0.30, 0.12) * (0.7 + 0.5 * f.y / 0.4);
  } else if (k == 3) {                                                        // a table of plates
    float d = min(abs(q.y - 0.16) - 0.022 + 0.05 * abs(q.x), abs(q.y - 0.07) - 0.018 + 0.08 * abs(q.x + 0.05));
    d = max(d, abs(q.x) - 0.36);
    d = min(d, max(abs(q.x) - 0.035, abs(q.y - 0.08) - 0.09));
    a = smoothstep(px, -px, d);
    col = float3(0.16, 0.55, 0.42) * (0.6 + 0.9 * smoothstep(0.0, 0.2, q.y));
  } else {                                                                    // an anemone: arms that wave
    float arms = 0.0;
    for (int i = 0; i < 9; i++) {
      float fi = float(i);
      float ang = -1.2 + 0.30 * fi + 0.18 * sin(t * 1.1 + fi * 1.7);
      float2 tip = (0.17 + 0.03 * sin(t + fi)) * float2(sin(ang), cos(ang));
      arms = max(arms, smoothstep(px, -px, sdSeg(q, float2(0.0), tip) - 0.016));
    }
    a = max(arms, smoothstep(px, -px, length(q * float2(1.0, 1.6)) - 0.10) * step(-0.02, q.y));
    col = mix(float3(0.85, 0.35, 0.50), float3(1.0, 0.85, 0.75), smoothstep(0.08, 0.20, length(q)));
  }
  return float4(col, a);
}

static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float t = u.time;
  float px = 2.0 / u.size.y;
  // the hour's light: day 1 at noon, dusk 1 at sunrise and sunset, night the rest
  float hr = u.hour;
  float day = smoothstep(6.0, 9.0, hr) * (1.0 - smoothstep(17.0, 20.0, hr));
  float dusk = max(smoothstep(5.0, 6.5, hr) * (1.0 - smoothstep(6.5, 9.0, hr)), smoothstep(17.0, 19.0, hr) * (1.0 - smoothstep(19.0, 21.5, hr)));
  float night = clamp(1.0 - day - dusk * 0.6, 0.0, 1.0);
  float lightK = 0.16 + 0.84 * day + 0.30 * dusk;
  float depth = clamp((1.0 - p.y) / 2.0, 0.0, 1.0);
  float3 top = float3(0.030, 0.260, 0.520) * day + float3(0.200, 0.090, 0.330) * dusk * 0.8 + float3(0.006, 0.020, 0.070) * night;
  float3 deep = float3(0.004, 0.040, 0.130) * day + float3(0.030, 0.012, 0.070) * dusk * 0.8 + float3(0.001, 0.003, 0.016) * night;
  float3 water = mix(top, deep, pow(depth, 0.75));
  float3 c = water;
  float shafts = pow(vnoise(float2(p.x * 2.6 + p.y * 0.8, t * 0.10)), 2.0) + 0.7 * pow(vnoise(float2(p.x * 6.0 + p.y * 1.7 + 3.0, t * 0.16)), 3.0);
  float3 sun = float3(0.45, 0.75, 0.95) * day + float3(0.75, 0.40, 0.55) * dusk * 0.6 + float3(0.25, 0.32, 0.55) * night * 0.35;
  c += sun * shafts * 0.22 * smoothstep(-0.8, 1.0, p.y);
  float sy = 0.94 + 0.010 * sin(p.x * 7.0 + t * 0.9) + 0.006 * sin(p.x * 19.0 - t * 1.6);       // the surface, high above
  c += sun * (0.45 + 0.20 * fbm3(float2(p.x * 5.0 + t * 0.2, t * 0.15))) * smoothstep(sy - 0.10, sy + 0.04, p.y) * 0.7;

  // out in the haze: a rock arch, and the great ones as shadows first
  float arch = max(p.y - (-0.18 + 0.20 * fbm3(float2(p.x * 1.3, 4.0)) - 0.55 * pow(abs(p.x - 0.55), 1.2)), -(length((p - float2(0.50, -0.62)) * float2(1.0, 1.25)) - 0.26));
  c = mix(c, mix(water, float3(0.0), 0.28), smoothstep(px, -px, arch) * smoothstep(-0.95, -0.4, p.y) * 0.9);

  float3 w = swim(1.0, t, float2(0.0, 0.34), float2(2.30, 0.16), 0.050);
  c = fish(c, p, w.xy, 0.92, w.z, 12, t * 1.1, 0.62, water, lightK, 0.0, px);                   // the whale shark
  float3 m = swim(2.0, t, float2(0.2, 0.02), float2(2.0, 0.30), 0.075);                           // the manta
  {
    float2 q = (p - m.xy) / 0.42;
    float dir = m.z >= 0.0 ? 1.0 : -1.0;
    q.x *= dir / max(abs(m.z), 0.25);
    float flap = sin(t * 1.3) * 0.34;
    float wing = abs(q.y - flap * abs(q.x) * 0.0) ;
    float span = 1.0 - abs(q.x + 0.1) * 1.0;
    float up = (q.y > 0.0 ? 1.0 : 0.55);
    float body = wing - max(span, 0.0) * (0.55 + flap * (q.y > 0.0 ? 0.9 : -0.3)) * up;
    body = max(body, abs(q.x + 0.1) - 1.0);
    float tailL = max(abs(q.y + 0.02) - 0.012, max(-q.x - 2.1, q.x + 0.9));
    float horns = min(length((q - float2(0.95, 0.10)) * float2(0.6, 2.4)) - 0.10, length((q - float2(0.95, -0.10)) * float2(0.6, 2.4)) - 0.10);
    float d = min(body, tailL) + horns * 0.0;
    float3 mc = mix(float3(0.80, 0.84, 0.86), float3(0.05, 0.07, 0.10), smoothstep(-0.10, 0.12, q.y)) * (0.7 + 0.4 * smoothstep(-0.6, 0.6, q.y));
    c = mix(c, mix(mc * lightK, water, 0.45), smoothstep(px / 0.42, -px / 0.42, d) * 0.92);
  }

  // the ball of small fish, turning in the open water
  float2 ball = float2(-0.55 + 0.75 * sin(t * 0.045), 0.18 + 0.14 * sin(t * 0.071));
  float2 away = ball - swim(3.0, t, float2(0.0, -0.05), float2(2.1, 0.30), 0.085).xy;            // it opens before the reef shark
  float fear = smoothstep(0.9, 0.2, length(away));
  if (length((p - ball) * float2(0.6, 1.0)) < 0.80) for (int i = 0; i < 46; i++) {
    float fi = float(i);
    float2 h = hash22(float2(fi, 7.0));
    float ang = h.x * 6.28318 + t * (0.5 + 0.5 * h.y) * (fmod(fi, 2.0) < 0.5 ? 1.0 : -1.0);
    float rad = (0.10 + 0.34 * sqrt(h.y)) * (1.0 + 0.9 * fear);
    float2 at = ball + rad * float2(cos(ang) * 1.35, sin(ang) * 0.72) + normalize(away + 0.001) * fear * 0.10;
    float facing = -sin(ang) * (fmod(fi, 2.0) < 0.5 ? 1.0 : -1.0);
    c = fish(c, p, at, 0.045, clamp(facing * 2.5, -1.0, 1.0), 10, t * 12.0 + fi, 0.30, water, lightK * (0.8 + 0.4 * h.x), 0.0, px);
  }
  w = swim(3.0, t, float2(0.0, -0.05), float2(2.1, 0.30), 0.085);
  c = fish(c, p, w.xy, 0.50, w.z, 11, t * 2.4, 0.30, water, lightK, 0.0, px);                   // the reef shark

  // the turtle, rowing
  float3 tu = swim(4.0, t, float2(0.5, 0.42), float2(1.6, 0.22), 0.060);
  {
    float2 q = (p - tu.xy) / 0.20;
    float dir = tu.z >= 0.0 ? 1.0 : -1.0;
    q.x *= dir / max(abs(tu.z), 0.3);
    float row = sin(t * 1.6);
    float shell = length(q * float2(0.85, 1.45)) - 0.62;
    float head = length((q - float2(0.86, 0.06)) * float2(1.0, 1.3)) - 0.20;
    float2 f1 = rot(q - float2(0.38, -0.18), -0.9 + 0.55 * row), f2 = rot(q - float2(-0.50, -0.14), 0.9 - 0.3 * row);
    float flip = min(length(f1 * float2(2.6, 0.75) - float2(0.0, -0.36)) - 0.36, length(f2 * float2(2.8, 1.1) - float2(0.0, -0.20)) - 0.22);
    float scute = smoothstep(0.03, 0.0, abs(fract(q.x * 2.6 + 0.5 * floor(q.y * 3.4)) - 0.5) - 0.44) + smoothstep(0.03, 0.0, abs(fract(q.y * 3.4) - 0.5) - 0.44);
    float3 sc = float3(0.20, 0.26, 0.10) * (0.6 + 0.6 * smoothstep(-0.4, 0.5, q.y)) * (1.0 - 0.45 * clamp(scute, 0.0, 1.0));
    float3 skin = float3(0.36, 0.42, 0.20) * (0.6 + 0.5 * vnoise(q * 14.0));
    float aa2 = px / 0.20;
    float3 thing = mix(skin, sc, smoothstep(aa2, -aa2, shell));
    thing = mix(thing, float3(0.01), smoothstep(aa2, -aa2, length(q - float2(0.93, 0.11)) - 0.030));
    c = mix(c, mix(thing * lightK, water, 0.22), smoothstep(aa2, -aa2, min(min(shell, head), flip)));
  }

  // the jellies, pulsing; at night they are lamps
  for (int i = 0; i < 5; i++) {
    float fi = float(i);
    float2 jp = float2(-1.7 + 0.85 * fi + 0.12 * sin(t * 0.11 + fi), 0.50 - 0.35 * fract(fi * 0.37) + 0.20 * sin(t * 0.05 + fi * 2.0));
    float2 q = (p - jp) / (0.085 + 0.02 * fract(fi * 0.61));
    if (abs(q.x) > 2.0 || q.y > 1.5 || q.y < -4.5) continue;
    float pulse = 0.5 + 0.5 * sin(t * 1.4 + fi * 2.0);
    float bell = max(length(float2(q.x * (1.0 - 0.15 * pulse), max(q.y, 0.0) * (1.25 + 0.2 * pulse) + min(q.y, 0.0) * 3.0)) - 1.0, -q.y - 0.30 - 0.10 * sin(q.x * 9.0));
    float arms = 1.0;
    for (int k = 0; k < 5; k++) {
      float fk = float(k);
      float ax = (fk - 2.0) * 0.36;
      float along = clamp(-q.y / 3.8, 0.0, 1.0);
      arms = min(arms, abs(q.x - ax - 0.22 * sin(q.y * 2.2 + t * 1.5 + fk + fi) * along) - 0.045 * (1.0 - along));
    }
    arms = max(arms, max(q.y + 0.1, -q.y - 3.8));
    float3 jc = mix(float3(0.55, 0.70, 1.00), float3(1.00, 0.55, 0.85), fract(fi * 0.43));
    float glowK = 0.25 + 0.75 * night;
    float aj = px / 0.09;
    c += jc * glowK * (smoothstep(aj, -aj, bell) * (0.30 + 0.45 * smoothstep(-1.0, -0.2, bell)) + smoothstep(aj, -aj, arms) * 0.22);
    c += jc * night * 0.10 * exp(-dot(q * float2(1.0, 0.55), q * float2(1.0, 0.55)) * 0.55);
  }

  // the reef: sand, and coral heads at both ends
  float st = -0.74 + 0.05 * sin(p.x * 1.3 + 1.0) + 0.02 * sin(p.x * 3.7) + 0.20 * exp(-pow((p.x + 1.55) / 0.42, 2.0)) + 0.26 * exp(-pow((p.x - 1.50) / 0.50, 2.0));
  float caus = caustics(p * float2(1.0, 2.2), t) * (day + 0.35 * dusk + 0.12 * night);
  if (p.y < st + 0.02) {
    float grain = hash21(floor(p * u.size.y * 0.22)) * 0.5 + 0.5 * vnoise(p * 50.0);
    float mound = max(exp(-pow((p.x + 1.55) / 0.42, 2.0)), exp(-pow((p.x - 1.50) / 0.50, 2.0)));
    float3 sand = mix(float3(0.300, 0.270, 0.200), float3(0.620, 0.560, 0.420), grain);
    sand = mix(sand, float3(0.16, 0.15, 0.17) * (0.6 + 0.8 * fbm3(p * 8.0)), smoothstep(0.25, 0.6, mound));          // rock under the coral
    sand *= (0.55 + 1.0 * caus) * lightK * (0.6 + 0.4 * smoothstep(-1.0, st, p.y));
    c = mix(c, mix(sand, water, 0.12), smoothstep(px, -px, p.y - st));
  }
  for (int i = 0; i < 10; i++) {
    float fi = float(i);
    float cx = i < 5 ? -1.92 + 0.19 * fi : 1.08 + 0.20 * (fi - 5.0);
    float base = -0.74 + 0.05 * sin(cx * 1.3 + 1.0) + 0.02 * sin(cx * 3.7) + 0.20 * exp(-pow((cx + 1.55) / 0.42, 2.0)) + 0.26 * exp(-pow((cx - 1.50) / 0.50, 2.0));
    float2 q = (p - float2(cx, base - 0.02)) / (0.85 + 0.5 * hash21(float2(fi, 21.0)));
    if (abs(q.x) > 0.5 || q.y < -0.05 || q.y > 0.6) continue;
    float4 k = coral(q, int(fmod(fi * 3.0 + 1.0, 5.0)), t, px * 1.2);
    float3 kc = k.rgb * pal(fi * 0.21, float3(0.62), float3(0.38), float3(1.0), float3(0.0, 0.33, 0.67));
    kc *= 0.55 + 0.75 * fbm3(q * 26.0 + fi) ;                                  // the coral's own grain
    kc *= 0.35 + 0.95 * smoothstep(-0.05, 0.45, q.y);                         // dark at its foot, lit above
    c = mix(c, mix(kc * (0.55 + 0.9 * caus) * lightK, water, 0.08), k.a);
  }
  // garden eels, standing out of the sand
  for (int i = 0; i < 6; i++) {
    float fi = float(i);
    float ex = -0.55 + 0.20 * fi + 0.03 * hash21(float2(fi, 40.0));
    float eb = -0.74 + 0.05 * sin(ex * 1.3 + 1.0) + 0.02 * sin(ex * 3.7);
    float up = (p.y - eb) / (0.15 + 0.04 * sin(t * 0.5 + fi));
    if (up < 0.0 || up > 1.0) continue;
    float d = abs(p.x - ex - 0.035 * sin(up * 3.0 + t * 0.9 + fi) * up) - 0.010;
    c = mix(c, mix(float3(0.80, 0.78, 0.66) * (0.6 + 0.4 * step(0.5, fract(up * 7.0))) * lightK, water, 0.15), smoothstep(px, -px, d));
  }

  // the reef's own fish, near the glass
  w = swim(5.0, t, float2(-1.45, -0.32), float2(0.36, 0.14), 0.30);
  c = fish(c, p, w.xy, 0.075, w.z, 6, t * 9.0, 0.05, water, lightK + 0.15, 0.0, px);
  w = swim(6.0, t, float2(-1.30, -0.22), float2(0.42, 0.16), 0.26);
  c = fish(c, p, w.xy, 0.060, w.z, 6, t * 10.0, 0.05, water, lightK + 0.15, 0.0, px);
  for (int i = 0; i < 3; i++) {
    float fi = float(i);
    w = swim(7.0 + fi, t, float2(1.25 + 0.15 * fi, -0.10 + 0.12 * fi), float2(0.60, 0.22), 0.22 + 0.04 * fi);
    c = fish(c, p, w.xy, 0.105 - 0.01 * fi, w.z, 7 + i, t * 7.0 + fi, 0.07, water, lightK + 0.15, 0.0, px);
  }
  w = swim(11.0, t, float2(0.0, -0.42), float2(0.95, 0.10), 0.070);
  c = fish(c, p, w.xy, 0.21, w.z, 13, t * 2.6, 0.10, water, lightK + 0.10, 0.0, px);            // the grouper, slow and near

  // plankton sparking at night, and what drifts in the water always
  float2 g = p * 22.0 + float2(t * 0.15, t * 0.08);
  float2 id = floor(g);
  float hsp = hash21(id);
  float dsp = length(fract(g) - 0.5 - (hash22(id + 3.0) - 0.5) * 0.7);
  c += float3(0.35, 0.95, 0.85) * night * smoothstep(0.05, 0.0, dsp) * step(0.955, hsp) * (0.5 + 0.5 * sin(t * (1.0 + 3.0 * hsp) + hsp * 50.0));
  c += float3(0.8, 0.9, 1.0) * 0.06 * lightK * smoothstep(0.05, 0.0, dsp) * step(hsp, 0.20);
  c *= 0.84 + 0.22 * smoothstep(1.3, 0.2, abs(p.x) * 0.55 + abs(p.y) * 0.35);                    // the thick glass darkens the edges
  return c;
}