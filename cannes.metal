// @id cannes
// @level 2
// @name.en Cannes: fireworks
// @name.ru Канны: фейерверк
// @clock none
constant float3 FIRE[8] = { float3(1.00, 0.27, 0.24), float3(1.00, 0.59, 0.16), float3(1.00, 0.82, 0.35), float3(0.35, 1.00, 0.51),
                            float3(0.31, 0.71, 1.00), float3(0.78, 0.47, 1.00), float3(1.00, 1.00, 0.90), float3(1.00, 0.35, 0.67) };
constant float CHZ = -0.30;                                   // the horizon: the Croisette stands on it

// Where an ember is, s seconds after the burst: thrown with v, held back by the air (k), pulled down (g).
static float2 ember(float2 v, float s, float k, float g) {
  float e = 1.0 - exp(-k * s);
  return v * e / k - float2(0.0, g) * (s / k - e / (k * k));
}

struct Fire { float3 light; float3 glow; };
// All the light the fireworks give at the point q, and apart from it what every burst throws on the whole sky.
static Fire fireworks(float2 q, float t) {
  float3 sum = float3(0.0), all = float3(0.0);
  for (int s = 0; s < 8; s++) {
    float fs = float(s);
    float per = 3.3 + 1.0 * fract(fs * 0.618034 + 0.21);
    float lt = t / per + fract(fs * 0.754878 + 0.37);
    float n = floor(lt), a = fract(lt) * per;                  // which shell of this mortar, and its age in seconds
    float2 h = hash22(float2(n, fs * 13.1 + 1.0));
    float2 h2 = fract(h * 37.71 + float2(0.31, 0.67)), h3 = fract(h.yx * 91.37 + float2(0.17, 0.43));
    if (h3.y < 0.16) continue;                                 // now and then a mortar waits a turn
    float x0 = (h.x - 0.5) * 3.1;
    float2 c = float2(x0, 0.18 + 0.52 * h.y);
    float climb = 0.95 + 0.30 * h2.x;
    float3 col = FIRE[int(h2.y * 7.99)];
    int kind = h3.x < 0.55 ? 0 : (h3.x < 0.82 ? 1 : 2);        // peony, willow, glitter
    if (kind == 1) col = mix(col, float3(1.00, 0.74, 0.30), 0.75);
    if (a < climb) {                                           // the climb: a warm thin trail, slowing
      float f = a / climb, f0 = max(f - 0.10, 0.0);
      float2 head = float2(x0 + 0.012 * sin(a * 11.0 + fs), CHZ + (c.y - CHZ) * (1.0 - (1.0 - f) * (1.0 - f)));
      float2 back = float2(x0 + 0.012 * sin((a - 0.1) * 11.0 + fs), CHZ + (c.y - CHZ) * (1.0 - (1.0 - f0) * (1.0 - f0)));
      float d = sdSeg(q, head, back);
      float along = clamp(length(q - back) / max(length(head - back), 1e-4), 0.0, 1.0);
      sum += float3(1.00, 0.78, 0.47) * (0.9 * exp(-d * d / 0.000012) * along + 0.5 * exp(-dot(q - head, q - head) / 0.00008));
      continue;
    }
    float sec = a - climb;
    float life = kind == 1 ? 3.3 : 2.4;
    if (sec > life) continue;
    float k = kind == 1 ? 1.7 : 2.2, g = kind == 1 ? 0.34 : 0.26, v0 = kind == 1 ? 0.62 : 1.02;
    float2 dq = q - c;
    float3 wide = col * exp(-sec * 2.6) * 0.028;
    all += wide * exp(-abs(q.x - c.x) * 0.8);                                      // the whole sky takes its colour
    sum += wide * exp(-length(dq) * 1.3);
    sum += mix(float3(1.0), col, 0.5) * exp(-sec * 9.0) * 0.5 * exp(-dot(dq, dq) * 90.0);  // the flash
    float e1 = 1.0 - exp(-k * sec), sec0 = max(sec - (kind == 1 ? 0.32 : 0.17), 0.0), e0 = 1.0 - exp(-k * sec0);
    float a1 = e1 / k, a0 = e0 / k;
    float2 g1 = -float2(0.0, g) * (sec / k - e1 / (k * k)), g0 = -float2(0.0, g) * (sec0 / k - e0 / (k * k));
    float2 fallen = g1;
    float far = length(dq - fallen) - v0 * a1;
    if (far > 0.09) continue;
    int count = kind == 1 ? 60 : 96;
    for (int i = 0; i < count; i++) {
      float fi = float(i);
      float2 r = hash22(float2(fi + n * 3.7, fs + 19.0));
      // an even ring with a little scatter is the ball's rim; the rest fill it
      bool rim = i * 2 < count;
      float ang = rim ? (fi + (r.x - 0.5) * 0.9) / float(count) * 12.56637 : r.x * 6.28318;
      float sp = rim ? 0.80 + 0.20 * r.y : 0.25 + 0.60 * sqrt(r.y);
      float2 v = float2(cos(ang), sin(ang) * 0.92) * v0 * sp;
      float2 now = v * a1 + g1, was = v * a0 + g0;
      float d = sdSeg(dq, now, was);
      if (d > 0.040) continue;
      float left = 1.0 - sec / (life * (0.70 + 0.30 * r.x));
      if (left <= 0.0) continue;
      float along = clamp(length(dq - was) / max(length(now - was), 1e-4), 0.0, 1.0);
      float lit = (left * left * 0.55 + left * 0.45) * smoothstep(0.0, 0.10, a1 * v0);     // holds its light, then goes quickly
      if (kind == 2) lit *= mix(0.15, 1.3, step(0.45, hash21(float2(fi, floor(t * 16.0) + fs))));
      float3 ec = mix(col, float3(1.0), smoothstep(0.82, 1.0, left) * 0.9);        // white-hot for its first breath
      float hd = dot(dq - now, dq - now);
      sum += ec * lit * ((0.15 + 0.85 * along * along) * exp(-d * d / 0.0000130) + 1.0 * exp(-hd / 0.000040) + 0.24 * exp(-hd / 0.00045));
    }
    if (far > 0.0) continue;
    float smoke = fbm3(dq * 7.0 + float2(sec * 0.10, n)) * exp(-dot(dq - fallen * 0.3, dq - fallen * 0.3) * 9.0);
    sum += (col * 0.5 + 0.2) * smoke * 0.05 * smoothstep(0.1, 0.6, sec) * (1.0 - sec / life);
  }
  Fire f;
  f.light = sum;
  f.glow = all;
  return f;
}

// The shore at the horizon: the old town's hill with its tower on the left, the hotels of the Croisette, their windows.
static float3 shore(float3 c, float2 p, float3 glow, float px) {
  float y = p.y - CHZ;
  float hill = 0.165 * exp(-pow((p.x + 1.52) / 0.33, 2.0)) + 0.030 * exp(-pow((p.x - 1.75) / 0.30, 2.0));
  float bi = floor(p.x / 0.052), bx = fract(p.x / 0.052);
  float bh = 0.030 + 0.040 * hash21(float2(bi, 4.0)) * step(-1.25, p.x) * step(p.x, 1.55);
  float roof = max(hill + 0.012 * floor(hash21(float2(floor(p.x / 0.03), 9.0)) * 3.0) * step(0.02, hill), bh * step(0.04, bx));
  roof = max(roof, 0.205 * step(abs(p.x + 1.50), 0.013) + 0.012 * step(abs(p.x + 1.50), 0.006) * step(0.5, 1.0));          // the tower of Le Suquet
  if (y < 0.0 || y > roof) return c;
  float3 wall = float3(0.012, 0.011, 0.020) + glow * 0.35;
  float2 wv = float2(p.x / 0.0105, y / 0.0125);
  float2 wi = floor(wv), wf = fract(wv);
  float on = step(0.62, hash21(wi + 3.0)) * step(0.012, y) * step(y, roof - 0.008);
  float win = smoothstep(0.20, 0.32, wf.x) * smoothstep(0.80, 0.68, wf.x) * smoothstep(0.25, 0.38, wf.y) * smoothstep(0.78, 0.66, wf.y);
  float3 lamp = mix(float3(1.00, 0.70, 0.34), float3(1.00, 0.88, 0.66), hash21(wi * 1.3));
  return wall + lamp * win * on * 0.55;
}

static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float fit = min(1.0, u.size.x / u.size.y / 2.0);
  p /= fit;
  float px = 2.0 / (u.size.y * fit);
  float t = u.time;
  bool sea = p.y < CHZ;
  float depth = CHZ - p.y;
  // the water is not a mirror: what it shows is lower, dimmer and never quite in the same place
  float2 q = p;
  if (sea) {
    float rip = (vnoise(float2(p.x * 34.0, depth * 260.0 - t * 1.6)) - 0.5) + 0.5 * (vnoise(float2(p.x * 90.0 + t, depth * 700.0 - t * 2.3)) - 0.5);
    q = float2(p.x + rip * (0.012 + 0.10 * depth), CHZ + depth / 0.55 + rip * 0.05 * depth);
  }
  Fire fw = fireworks(q, t);
  float3 light = fw.light, glow = fw.glow;
  float up = q.y - CHZ;
  // the night over the bay is not black: the town keeps the lower sky warm
  float3 c = mix(float3(0.050, 0.030, 0.022), float3(0.008, 0.012, 0.036), smoothstep(0.0, 0.34, up));
  c = mix(c, float3(0.002, 0.004, 0.014), smoothstep(0.3, 1.3, up));
  float2 sg = q * 46.0, si = floor(sg);
  float sh = hash21(si);
  c += float3(0.85, 0.90, 1.00) * step(0.955, sh) * smoothstep(0.07, 0.0, length(fract(sg) - 0.5 - (hash22(si + 1.7) - 0.5) * 0.7))
     * smoothstep(0.15, 0.6, up) * (0.45 + 0.35 * sin(t * (0.8 + 2.0 * sh) + sh * 40.0));
  c += light;
  c = shore(c, q, glow, px);
  // the lamps of the Croisette, the odd one brighter
  float lx = q.x / 0.040, li = floor(lx);
  float warm = hash21(float2(li, 2.0)) > 0.7 ? 1.0 : 0.55;
  float2 ld = float2((fract(lx) - 0.5) * 0.040, q.y - CHZ - 0.006);
  c += float3(1.00, 0.74, 0.43) * warm * step(abs(q.x + 0.05), 1.62) * (0.9 * exp(-dot(ld, ld) / 0.000010) + 0.10 * exp(-dot(ld, ld) / 0.00012));

  if (sea) {
    float3 water = mix(float3(0.012, 0.024, 0.070), float3(0.003, 0.006, 0.022), smoothstep(0.0, 0.7, depth));
    float keep = 0.50 * (1.0 - 0.45 * smoothstep(0.0, 0.7, depth));
    // each lamp lays a long broken path of light on the water
    float streak = exp(-pow((fract(p.x / 0.040) - 0.5) * 0.040 / (0.004 + 0.02 * depth), 2.0)) * exp(-depth * 20.0)
                 * (0.4 + 0.6 * vnoise(float2(p.x * 60.0, depth * 500.0 - t * 2.0))) * step(abs(p.x + 0.05), 1.62);
    float wl = hash21(float2(floor(p.x / 0.040), 2.0)) > 0.7 ? 1.0 : 0.55;
    c = water + c * keep + float3(1.00, 0.70, 0.38) * wl * streak * 0.55 + glow * 0.5;
    // yachts at anchor: a dark hull, a riding light on the mast, its trembling line on the water
    for (int i = 0; i < 5; i++) {
      float fi = float(i);
      float2 b = float2(-1.45 + 0.74 * fi + 0.2 * hash21(float2(fi, 5.0)), CHZ - 0.035 - 0.10 * hash21(float2(fi, 8.0)));
      float sc = 0.6 + 2.2 * (CHZ - b.y);
      float2 d = (p - b) / sc;
      float hull = max(abs(d.x) - 0.085 + 0.9 * max(-d.y, 0.0), abs(d.y) - 0.012);
      hull = min(hull, max(abs(d.x + 0.012) - 0.040, abs(d.y - 0.020) - 0.010));
      hull = min(hull, max(abs(d.x) - 0.0016, abs(d.y - 0.085) - 0.075));
      c = mix(c, float3(0.004, 0.005, 0.010) + glow * 0.25, smoothstep(px / sc, -px / sc, hull));
      float2 m = d - float2(0.0, 0.162);
      c += float3(1.0, 0.95, 0.85) * (0.9 * exp(-dot(m, m) / 0.000012) + 0.08 * exp(-dot(m, m) / 0.0004));
      float under = -d.y - 0.015;
      c += float3(1.0, 0.92, 0.78) * 0.22 * step(0.0, under) * exp(-under * 9.0) * exp(-pow((d.x + (vnoise(float2(under * 90.0 - t * 1.5, fi)) - 0.5) * 0.02) / 0.004, 2.0));
    }
  }
  // the time, low over the water, the way a clock on a promenade would be
  const float em = 0.30;
  float2 cc = p - float2(0.0, -0.735);
  int hh = int(floor(u.hour)), mm = int(floor(u.minute));
  int ds[4] = { hh / 10, hh % 10, mm / 10, mm % 10 };
  float xs[4] = { -1.16, -0.50, 0.50, 1.16 };
  float ink = 0.0, halo = 0.0;
  for (int i = 0; i < 4; i++) {
    ink = max(ink, glyph(font, ds[i], (cc - float2(xs[i] * em, 0.0)) / em, 0.0));
    halo = max(halo, glyph(font, ds[i], (cc - float2(xs[i] * em, 0.0)) / em, 4.0));
  }
  float dots = min(length(cc - float2(0.0, 0.060)), length(cc - float2(0.0, -0.060))) - 0.016;
  ink = max(ink, smoothstep(px, -px, dots));
  float3 brass = float3(0.82, 0.70, 0.50) + glow * 3.0;
  c = mix(c, c * 0.35, halo * 0.8);
  c = mix(c, brass, ink * 0.92) + brass * halo * 0.10;
  return c;
}