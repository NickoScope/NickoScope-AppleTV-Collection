// @id aquarium
// @level 3
// @name.en Aquarium
// @name.ru Аквариум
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
}static float sandTop(float x) { return -0.70 + 0.045 * sin(x * 1.7 + 0.4) + 0.020 * sin(x * 4.3) + 0.012 * vnoise(float2(x * 7.0, 1.0)); }

static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float t = u.time;
  float px = 2.0 / u.size.y;
  const float surface = 0.86;
  float depth = clamp((surface - p.y) / 1.56, 0.0, 1.0);
  float3 water = mix(float3(0.050, 0.330, 0.400), float3(0.006, 0.070, 0.150), pow(depth, 0.8));
  float3 c = water;
  // the back of the tank: plants out of focus, and the lamp's light coming down
  float back = fbm3(float2(p.x * 2.2, p.y * 1.4 + 3.0));
  c = mix(c, float3(0.010, 0.110, 0.070), smoothstep(0.45, 0.70, back) * smoothstep(0.3, -0.7, p.y) * 0.55);
  float shafts = pow(vnoise(float2(p.x * 3.2 + p.y * 0.9, t * 0.13)), 2.0) + 0.6 * pow(vnoise(float2(p.x * 7.0 + p.y * 1.6 + 4.0, t * 0.2)), 3.0);
  c += float3(0.30, 0.55, 0.50) * shafts * 0.16 * smoothstep(-0.7, 0.9, p.y);

  // far fish first: the angelfish, the goldfish
  float3 w = swim(1.0, t, float2(0.35, 0.05), float2(1.05, 0.34), 0.16);
  c = fish(c, p, w.xy, 0.20, w.z, 1, t * 3.2, 0.30, water, 0.95, 0.0, px);

  // the tall ribbon plants, swaying, the back ones behind the fish
  for (int k = 0; k < 11; k++) {
    float fk = float(k);
    float bx = (k < 6 ? -1.86 + 0.115 * fk : 1.24 + 0.125 * (fk - 6.0)) + 0.03 * hash21(float2(fk, 2.0));
    float hgt = 0.62 + 0.75 * hash21(float2(fk, 5.0));
    float base = sandTop(bx);
    float up = (p.y - base) / hgt;
    if (up < 0.0 || up > 1.0 || abs(p.x - bx) > 0.30) continue;
    float sway = sin(up * 2.6 + t * 0.6 + fk * 1.3) * 0.085 * up + sin(up * 6.0 - t * 0.9 + fk) * 0.018 * up;
    float wdt = 0.024 * (1.0 - up * 0.7) + 0.004;
    float d = abs(p.x - bx - sway) - wdt;
    float3 leaf = mix(float3(0.020, 0.200, 0.050), float3(0.120, 0.520, 0.110), up) * (0.75 + 0.5 * hash21(float2(fk, 9.0)));
    leaf += float3(0.10, 0.25, 0.05) * smoothstep(wdt * 0.5, 0.0, abs(p.x - bx - sway));       // the vein down the middle
    float farK = 0.10 + 0.35 * hash21(float2(fk, 13.0));
    c = mix(c, mix(leaf, water, farK), smoothstep(px, -px, d));
  }

  w = swim(0.0, t, float2(-0.30, -0.12), float2(1.20, 0.32), 0.21);
  c = fish(c, p, w.xy, 0.185, w.z, 0, t * 4.0, 0.16, water, 1.0, 0.0, px);

  // the bushy plant: four stems with leaves in pairs
  for (int k = 0; k < 4; k++) {
    float fk = float(k);
    float bx = -0.98 + 0.11 * fk;
    float hgt = 0.44 + 0.16 * hash21(float2(fk, 31.0));
    float base = sandTop(bx);
    float up = (p.y - base) / hgt;
    if (up < 0.0 || up > 1.05 || abs(p.x - bx) > 0.22) continue;
    float sway = sin(up * 2.0 + t * 0.5 + fk * 2.0) * 0.05 * up + (fk - 1.5) * 0.05 * up;
    float dx = p.x - bx - sway;
    float pair = fract(up * 9.0);
    float leaf = abs(dx) - 0.085 * sin(pair * 3.14159) * (1.0 - 0.45 * up);
    float stem = abs(dx) - 0.006;
    float3 lc = mix(float3(0.030, 0.280, 0.060), float3(0.200, 0.640, 0.140), 0.3 + 0.7 * up) * (0.8 + 0.3 * sin(pair * 3.14159));
    c = mix(c, lc * 0.9, smoothstep(px, -px, min(leaf, stem)) * step(up, 1.0));
  }

  // the wood: a branch from the right, reaching up and left
  float wood = min(min(sdSeg(p, float2(1.62, -0.72), float2(1.18, -0.30)) - 0.060, sdSeg(p, float2(1.18, -0.30), float2(0.70, -0.10)) - 0.036),
                   min(sdSeg(p, float2(1.18, -0.30), float2(1.36, 0.06)) - 0.026, sdSeg(p, float2(0.86, -0.16), float2(0.66, -0.34)) - 0.018));
  float3 wc = float3(0.120, 0.070, 0.040) * (0.6 + 0.7 * fbm3(p * float2(7.0, 26.0))) * (0.7 + 0.6 * smoothstep(-0.05, 0.05, wood + 0.03 + (p.y + p.x) * 0.0));
  c = mix(c, wc, smoothstep(px, -px, wood));

  // the middle water: barbs and guppies, the shoal of neons
  for (int i = 0; i < 4; i++) {
    float fi = float(i);
    w = swim(10.0 + fi, t, float2(-0.20 + 0.30 * fi, 0.10 - 0.10 * fi), float2(1.25, 0.36), 0.33 + 0.04 * fi);
    c = fish(c, p, w.xy, 0.105, w.z, 2, t * 7.0 + fi, 0.10, water, 1.0, 0.0, px);
  }
  for (int i = 0; i < 3; i++) {
    float fi = float(i);
    w = swim(20.0 + fi, t, float2(0.40 - 0.50 * fi, 0.42 - 0.07 * fi), float2(1.10, 0.20), 0.38 + 0.05 * fi);
    c = fish(c, p, w.xy, 0.088, w.z, 3, t * 9.0 + fi * 2.0, 0.06, water, 1.0, 0.15 + 0.31 * fi, px);
  }
  float3 lead = swim(30.0, t, float2(0.0, -0.28), float2(1.30, 0.20), 0.26);
  for (int i = 0; i < 9; i++) {
    float fi = float(i);
    float2 off = float2(-0.115 * fi * sign(lead.z) + 0.03 * sin(t * 1.3 + fi), 0.060 * (fmod(fi, 3.0) - 1.0) + 0.02 * sin(t * 1.7 + fi * 2.0));
    c = fish(c, p, lead.xy + off * 0.9, 0.060, lead.z, 4, t * 11.0 + fi, 0.05, water, 1.0, 0.0, px);
  }

  // the bottom: sand with its grain, stones, the lamp's light walking on it
  float st = sandTop(p.x);
  if (p.y < st + 0.14) {
    float caus = caustics(p * float2(1.0, 2.4), t);
    float2 s1 = (p - float2(-0.42, -0.71)) * float2(1.0, 1.7), s2 = (p - float2(0.52, -0.73)) * float2(1.0, 1.9), s3 = (p - float2(-1.30, -0.74)) * float2(1.0, 2.1);
    float stone = min(min(length(s1) - 0.20, length(s2) - 0.15), length(s3) - 0.12);
    float2 sn = p.y > -0.72 ? float2(0.0) : float2(0.0);
    float3 rock = float3(0.20, 0.20, 0.21) * (0.55 + 0.8 * fbm3(p * 9.0)) * (0.55 + 0.75 * smoothstep(-0.10, 0.12, p.y + 0.72 - 0.3 * abs(stone)));
    rock *= 0.8 + 0.6 * caus;
    c = mix(c, rock, smoothstep(px, -px, stone) * step(st - 0.02, p.y));
    float grain = hash21(floor(p * u.size.y * 0.22)) * 0.5 + 0.5 * vnoise(p * 60.0);
    float3 sand = mix(float3(0.150, 0.110, 0.060), float3(0.420, 0.330, 0.200), grain) * (0.70 + 0.9 * caus) * (0.55 + 0.45 * smoothstep(-1.0, st, p.y));
    float peb = smoothstep(0.30, 0.22, length(fract(p * float2(17.0, 30.0)) - 0.5 - (hash22(floor(p * float2(17.0, 30.0))) - 0.5) * 0.4)) * step(0.80, hash21(floor(p * float2(17.0, 30.0)) + 4.0));
    sand = mix(sand, float3(0.10, 0.09, 0.08) + 0.25 * hash21(floor(p * float2(17.0, 30.0)) + 9.0), peb);
    sand *= 1.0 - 0.45 * smoothstep(0.06, -0.02, stone) * step(p.y, st);      // the stones' shadow
    c = mix(c, sand, smoothstep(px, -px, p.y - st));
  }
  w = swim(40.0, t * 0.6, float2(0.10, 0.0), float2(1.40, 0.0), 0.30);        // the corydoras, working along the sand
  w.y = sandTop(w.x) + 0.050 + 0.012 * abs(sin(t * 2.0));
  c = fish(c, p, w.xy, 0.085, w.z, 5, t * 8.0, 0.04, water, 1.0, 0.0, px);

  // a carpet of grass at the front, and the airstone's bubbles
  float grassTop = st + (0.035 + 0.075 * vnoise(float2(p.x * 46.0, 3.0))) * smoothstep(0.35, 0.55, vnoise(float2(p.x * 2.3, 8.0)));
  float blade = 0.6 + 0.4 * sin(p.x * 330.0 + sin(p.y * 40.0 + t) * 1.5);
  c = mix(c, float3(0.050, 0.340, 0.070) * blade * (0.6 + 0.8 * (p.y - st) / 0.11), smoothstep(px, -px, p.y - grassTop) * step(st - 0.01, p.y));
  c += float3(0.75, 0.92, 0.95) * bubbles(p, t, -1.52, 0.060, sandTop(-1.52)) * 0.45 * step(p.y, surface);

  // the snail, slow on the right-hand glass
  float2 sq = p - float2(1.90, -0.20 + 0.30 * sin(t * 0.021));
  float shell = length(sq) - 0.045;
  float3 sc = mix(float3(0.30, 0.20, 0.08), float3(0.62, 0.46, 0.20), 0.5 + 0.5 * sin(atan2(sq.y, sq.x) * 1.0 + length(sq) * 190.0));
  c = mix(c, float3(0.34, 0.28, 0.16), smoothstep(px, -px, length((sq - float2(0.02, -0.045)) * float2(1.6, 0.8)) - 0.030));
  c = mix(c, sc, smoothstep(px, -px, shell));

  // the surface from below, the lamp above it, the glass at the sides
  float sy = surface + 0.012 * sin(p.x * 9.0 + t * 1.3) + 0.008 * sin(p.x * 23.0 - t * 2.1);
  if (p.y > sy - 0.05) {
    float mirror = 0.5 + 0.5 * sin(p.x * 30.0 + sin(p.x * 7.0 + t) * 3.0 + t * 1.7);
    float3 under = mix(c, float3(0.55, 0.85, 0.85), 0.30 + 0.35 * mirror);
    c = mix(c, under, smoothstep(sy - 0.05, sy, p.y));
    float3 above = float3(0.012, 0.014, 0.016) + float3(1.0, 0.98, 0.90) * 0.9 * exp(-pow((p.y - 0.955) * 26.0, 2.0)) * (0.8 + 0.2 * sin(p.x * 3.0));
    c = mix(c, above, smoothstep(sy, sy + 0.012, p.y));
    c += float3(0.9, 1.0, 1.0) * 0.5 * smoothstep(0.010, 0.0, abs(p.y - sy));
  }
  float side = max(abs(p.x) - 1.955, 0.0);
  c = mix(c, float3(0.010, 0.030, 0.034), smoothstep(0.0, 0.004, side) * 0.9);
  c += float3(0.35, 0.60, 0.60) * 0.25 * smoothstep(0.012, 0.0, abs(abs(p.x) - 1.955));
  c *= 0.86 + 0.20 * smoothstep(1.2, 0.2, abs(p.x) * 0.6 + abs(p.y) * 0.3);
  return c;
}