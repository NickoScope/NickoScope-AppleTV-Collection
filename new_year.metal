// @id new_year
// @level 2
// @name.en New Year in Cannes
// @name.ru Новый год в Каннах
// @clock none
static float3 rgb(float r, float g, float b) { return pow(float3(r, g, b) / 255.0, float3(2.2)); }
static float box(float2 p, float2 lo, float2 hi) { float2 d = max(lo - p, p - hi); return max(d.x, d.y); }
static float cross2(float2 a, float2 b) { return a.x * b.y - a.y * b.x; }
static float tri(float2 p, float2 a, float2 b, float2 c) {             // inside a triangle: below 0
  float s = sign(cross2(b - a, c - a));
  return max(max(-s * cross2(b - a, p - a) / length(b - a), -s * cross2(c - b, p - b) / length(c - b)), -s * cross2(a - c, p - c) / length(a - c));
}
constant float3 ORN[4] = { float3(1.0, 0.035, 0.05), float3(1.0, 0.58, 0.02), float3(0.045, 0.40, 1.0), float3(1.0, 0.10, 0.72) };
constant float3 FW[5] = { float3(1.0, 0.08, 0.08), float3(1.0, 0.58, 0.045), float3(0.08, 0.58, 1.0), float3(0.58, 0.13, 1.0), float3(0.10, 1.0, 0.26) };
constant float2 HOUSE[9] = { float2(3, 47), float2(8, 44), float2(14, 41), float2(20, 43), float2(26, 46), float2(32, 48), float2(11, 48), float2(19, 49), float2(38, 49) };
constant float2 FR[6] = { float2(-10, 3), float2(-8, -3), float2(-2, -6), float2(5, -4), float2(6, 3), float2(-4, 6) };

static float3 fireworks(float2 p, float t, bool party) {
  float3 c = float3(0.0);
  int slots = party ? 4 : 2;
  float period = party ? 1.4 : 3.4, life = 1.3, speed = party ? 0.75 : 0.42;
  for (int b = 0; b < slots; b++) {
    float fb = float(b);
    float tt = t / period + fb / float(slots);
    float id = floor(tt), e = fract(tt) * period;
    if (e > life) continue;
    float2 h = hash22(float2(id * 1.7 + 3.0, fb * 7.3 + 1.0));
    float2 ctr = party ? float2((h.x - 0.5) * 3.5, 0.82 - h.y * 0.95) : float2((h.x - 0.5) * 3.5, -0.03 - h.y * 0.22);
    float3 col = FW[int(hash21(float2(id, fb + 5.0)) * 4.999)];
    float fade = 1.0 - e / life;
    fade *= fade;
    float reach = speed * (1.0 - exp(-e * 1.6));
    for (int k = 0; k < 24; k++) {
      float fk = float(k);
      float a = 6.28318 * hash21(float2(id + 0.3, fk));
      float rr = reach * (0.6 + 0.4 * hash21(float2(fk, id + 3.0)));
      float2 d = p - (ctr + rr * float2(cos(a), sin(a)) - float2(0.0, 0.14 * e * e));
      c += col * fade * 0.00011 / (dot(d, d) + 0.00004);
    }
    float2 d = p - ctr;
    c += col * 0.006 * exp(-e * 8.0) / (dot(d, d) + 0.010);
  }
  return c;
}

// The lamps of the shore as the water sees them, by x alone.
static float3 shoreLight(float x) {
  float lx = fract((x + 1.9375) / 0.1875) - 0.5;
  float3 c = rgb(255, 190, 80) * exp(-lx * lx * 46.0) * 0.9;
  float win = 0.35 + 0.65 * hash21(float2(floor(x / 0.047), 3.0));
  if ((x > -0.5625 && x < -0.22) || (x > -0.156 && x < 0.6875) || (x > 0.75 && x < 1.0625)) c += rgb(255, 205, 110) * 0.55 * win;
  if (x < -0.62) c += rgb(255, 200, 90) * 0.40 * step(0.55, hash21(float2(floor(x / 0.06), 9.0)));
  float tx = x - 1.21875;
  c += ORN[int(fract(x * 9.0) * 3.999)] * 0.55 * exp(-tx * tx * 40.0);
  return c;
}

// Two digits in one colour, with their shadow. roll 0..1: the next number is coming down into place.
static float3 pairOf(texture2d<float> font, float3 c, float2 q, int value, int next, float roll, float em, float3 col) {
  float cw = 0.66 * em, hy = em * 0.46;
  float ink = 0.0, shade = 0.0, glow = 0.0;
  int v = value, n = next;
  float clip = smoothstep(hy * 1.02, hy * 0.96, abs(q.y));
  for (int j = 1; j >= 0; j--) {
    int dv = v % 10, dn = n % 10;
    v /= 10; n /= 10;
    float s = dv != dn ? roll : 0.0;
    float2 g = float2(q.x - (float(j) - 0.5) * cw, q.y + s * hy * 2.0) / em;
    float2 g2 = g - float2(0.0, hy * 2.0 / em);
    ink += (glyph(font, dv, g, 0.0) + glyph(font, dn, g2, 0.0)) * clip;
    shade += glyph(font, dv, g, 2.6) * clip;
    glow += glyph(font, dv, g, 3.2);
  }
  c *= 1.0 - 0.80 * clamp(shade * 1.6, 0.0, 1.0);
  c += col * glow * 0.20;
  float3 face = mix(col, float3(1.0), 0.16 + 0.22 * smoothstep(-hy, hy, q.y));
  return mix(c, face, clamp(ink, 0.0, 1.0));
}

static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float t = u.time;
  float ph = t * 0.6283185;                                            // the panel's own turn: once in ten seconds
  float px = 2.0 / u.size.y;
  const float shore = -0.625;
  int days = int(u.ny.x + 0.5);
  float rem = u.ny.y;
  bool party = u.ny.z < 86400.0;                                       // the first of January
  float left = float(days) * 86400.0 + rem;

  // the night sky over the bay
  float k = clamp((1.0 - p.y) / 1.625, 0.0, 1.0);
  float n = fbm3(p * float2(1.3, 2.6) + 4.0);
  float3 c = rgb(3.0 + 22.0 * k * k + 6.0 * n * k, 5.0 + 14.0 * k * k, 22.0 + 42.0 * k + 10.0 * n);
  for (int i = 0; i < 3; i++) {
    float fi = float(i);
    float2 g = p * (26.0 + 22.0 * fi) + fi * 9.0;
    float2 id = floor(g);
    float h = hash21(id + fi);
    float d = length(fract(g) - 0.5 - (hash22(id + 4.0) - 0.5) * 0.7);
    c += float3(0.82, 0.86, 1.0) * smoothstep(0.06 * h + 0.012, 0.0, d) * step(0.90, h) * (0.55 + 0.45 * sin(t * (0.8 + 2.0 * h) + h * 30.0)) * smoothstep(-0.35, 0.1, p.y);
  }
  c += fireworks(p, t, party);

  // the Esterel hills far off
  float ridge = -0.415 + 0.11 * (fbm3(float2(p.x * 1.1 + 1.7, 1.7)) - 0.5) + 0.012 * vnoise(float2(p.x * 9.0, 2.0));
  c = mix(c, rgb(14, 14, 40) * (0.8 + 0.5 * smoothstep(shore, ridge, p.y)), smoothstep(ridge + px, ridge - px, p.y));

  float3 glow = float3(0.0);                                           // what the lamps add round themselves
  // Le Suquet: the hill, its tower, the old houses
  float hillTop = shore + 0.41 * exp(-pow((p.x + 1.53) / 0.53, 2.0));
  if (p.x < -0.5) c = mix(c, rgb(34, 22, 38) * (0.75 + 0.5 * fbm3(p * 7.0)), smoothstep(hillTop + px, hillTop - px, p.y));
  if (p.x < -1.2 && p.y < 0.12 && p.y > -0.30) {
    float tw = box(p, float2(-1.625, -0.281), float2(-1.406, 0.031));
    float teeth = box(p, float2(-1.625, 0.031), float2(-1.406, 0.062)) + step(0.5, fract((p.x + 1.625) / 0.0625)) * 0.2;
    float3 stone = rgb(120, 86, 70) * (0.75 + 0.35 * vnoise(p * float2(60.0, 30.0))) * (0.75 + 0.5 * smoothstep(-1.44, -1.62, p.x));
    c = mix(c, stone, smoothstep(px, -px, min(tw, teeth)));
    float wd = box(p, float2(-1.555, -0.118), float2(-1.476, -0.035));
    c = mix(c, rgb(255, 225, 140) * 1.25, smoothstep(px, -px, wd));
    glow += rgb(255, 215, 130) * 0.22 * exp(-max(wd, 0.0) * max(wd, 0.0) * 700.0);
  }
  if (p.x < -0.60 && p.y < -0.20) {
    for (int i = 0; i < 9; i++) {
      float2 a = float2((HOUSE[i].x - 64.0) / 32.0, (32.0 - HOUSE[i].y) / 32.0);          // its top left
      float2 q = p - a;
      if (q.x < -0.03 || q.x > 0.19 || q.y > 0.07 || q.y < -0.14) continue;
      float fi = float(i + 1);
      float body = box(q, float2(0.0, -0.125), float2(0.156, 0.0));
      float roof = tri(q, float2(-0.018, 0.0), float2(0.174, 0.0), float2(0.078, 0.052));
      float3 wallC = rgb(150.0 - fmod(fi, 3.0) * 20.0, 88.0 + fmod(fi, 2.0) * 14.0, 66.0) * (0.55 + 0.25 * vnoise(q * 90.0 + fi));
      c = mix(c, wallC, smoothstep(px, -px, body));
      c = mix(c, rgb(120, 40, 34) * (0.8 + 0.4 * fract(q.x * 60.0)), smoothstep(px, -px, roof));
      float w1 = box(q, float2(0.026, -0.070), float2(0.058, -0.026));
      float w2 = fmod(fi, 2.0) < 0.5 ? box(q, float2(0.094, -0.070), float2(0.126, -0.026)) : 1.0;
      float w = min(w1, w2);
      c = mix(c, rgb(255, 200, 90) * 1.2, smoothstep(px, -px, w));
      glow += rgb(255, 190, 80) * 0.12 * exp(-max(w, 0.0) * max(w, 0.0) * 2600.0);
    }
  }

  // the Croisette: three fronts, the middle one with its two domes
  float front = 1.0, topY = shore;
  if (p.x > -0.5625 && p.x < -0.219) { front = box(p, float2(-0.5625, shore), float2(-0.219, -0.4375)); topY = -0.4375; }
  if (p.x > -0.156 && p.x < 0.6875) { front = box(p, float2(-0.156, shore), float2(0.6875, -0.344)); topY = -0.344; }
  if (p.x > 0.75 && p.x < 1.0625) { front = box(p, float2(0.75, shore), float2(1.0625, -0.469)); topY = -0.469; }
  if (front < px) {
    float3 fc = rgb(96, 82, 100) * (0.55 + 0.45 * smoothstep(shore, topY, p.y)) * (0.9 + 0.2 * vnoise(p * 70.0));
    fc = mix(fc, rgb(190, 170, 170), smoothstep(0.012, 0.006, topY - p.y));
    float2 wg = float2(p.x / 0.047, (p.y - topY) / 0.0625);
    float2 wid = floor(wg), wf = fract(wg) - 0.5;
    float lit = step(0.28, hash21(wid + 17.0)) * step(wid.y, -1.0);
    float wn = max(abs(wf.x) - 0.24, abs(wf.y) - 0.30);
    float3 wc = mix(rgb(255, 205, 110), rgb(255, 170, 80), hash21(wid + 3.0)) * (0.8 + 0.5 * hash21(wid + 8.0));
    fc = mix(fc, mix(float3(0.006, 0.006, 0.012), wc, lit), smoothstep(0.03, -0.03, wn));
    fc += wc * lit * 0.06 * exp(-dot(wf, wf) * 3.0);
    c = mix(c, fc, smoothstep(px, -px, front));
  }
  for (int i = 0; i < 2; i++) {
    float dx = p.x - (i == 0 ? -0.094 : 0.594);
    if (abs(dx) > 0.2 || p.y < -0.36 || p.y > -0.05) continue;
    float base = box(float2(dx, p.y), float2(-0.078, -0.344), float2(0.078, -0.262));
    c = mix(c, rgb(200, 185, 185) * (0.6 + 0.4 * smoothstep(0.08, -0.08, dx)), smoothstep(px, -px, base));
    float2 dq = float2(dx, p.y + 0.262);
    float dome = max(length(dq * float2(1.0, 0.78)) - 0.068, -dq.y);
    c = mix(c, rgb(110, 150, 170) * (0.45 + 0.75 * smoothstep(0.07, -0.05, dx + dq.y * 0.3)), smoothstep(px, -px, dome));
    float spire = box(float2(dx, p.y), float2(-0.004, -0.180), float2(0.004, -0.135));
    c = mix(c, rgb(200, 185, 185), smoothstep(px, -px, spire));
    float2 tip = float2(dx, p.y + 0.128);
    glow += rgb(255, 220, 120) * (0.00006 / (dot(tip, tip) + 0.00003) + 0.12) * exp(-dot(tip, tip) * 500.0);
  }

  // the promenade and its lamps
  float lx = (fract((p.x + 1.9375) / 0.1875) - 0.5) * 0.1875;
  float pole = box(float2(lx, p.y), float2(-0.0035, shore), float2(0.0035, shore + 0.062));
  c = mix(c, float3(0.015, 0.014, 0.02), smoothstep(px, -px, pole) * step(shore, p.y));
  float2 bulb = float2(lx, p.y - (shore + 0.068));
  glow += rgb(255, 190, 80) * (0.00005 / (dot(bulb, bulb) + 0.00002) + 0.0010 / (dot(bulb, bulb) + 0.004));

  // the sea, and the shore's light lying on it
  if (p.y < shore) {
    float dy = shore - p.y;
    float3 sea = mix(rgb(5, 18, 46), rgb(5, 8, 22), smoothstep(0.0, 0.375, dy));
    float wob = 0.010 * sin(dy * 90.0 + t * 2.1 + p.x * 7.0) * (0.4 + dy * 3.0) + 0.006 * (vnoise(float2(p.x * 30.0, dy * 120.0 - t * 1.6)) - 0.5);
    float rip = smoothstep(0.30, 0.75, vnoise(float2(p.x * 16.0 + t * 0.2, dy * 80.0 - t * 1.3)));
    sea += shoreLight(p.x + wob) * exp(-dy * 3.4) * (0.20 + 0.80 * rip) * 0.36;
    sea += float3(0.30, 0.42, 0.62) * 0.05 * smoothstep(0.80, 1.0, vnoise(float2(p.x * 9.0 - t * 0.25, dy * 60.0 + t * 0.5)));
    sea += fireworks(float2(p.x + wob, shore + dy * 1.4), t, party) * 0.25 * rip;        // the fireworks seen in it
    c = sea;
    glow *= 0.0;
  }
  c = mix(c, rgb(90, 66, 60), smoothstep(0.011 + px, 0.011 - px, abs(p.y - shore)));

  // the yacht, riding to and fro
  float bx = -0.0625 + 0.28 * sin(ph);
  float2 yq = float2(p.x - bx, p.y - 0.012 * sin(ph * 3.0));
  if (abs(yq.x) < 0.40 && yq.y < -0.50 && yq.y > -1.0) {
    float hull = max(tri(yq, float2(-0.281, -0.750), float2(0.312, -0.750), float2(0.0, -1.30)), -(yq.y + 0.844));
    float3 hc = mix(rgb(190, 200, 220), rgb(240, 243, 250), smoothstep(-0.84, -0.75, yq.y));
    float refl = box(yq, float2(-0.20, -0.95), float2(0.20, -0.846));
    c += float3(0.55, 0.60, 0.70) * 0.10 * smoothstep(0.02, -0.02, refl) * (0.4 + 0.6 * vnoise(float2(yq.x * 30.0, yq.y * 90.0 - t * 2.0)));
    c = mix(c, hc, smoothstep(px, -px, hull));
    float cabin = box(yq, float2(-0.125, -0.750), float2(0.156, -0.688));
    c = mix(c, rgb(240, 240, 250) * 0.9, smoothstep(px, -px, cabin));
    float cw = max(abs(fract((yq.x + 0.125) / 0.047) - 0.5) - 0.30, (abs(yq.y + 0.716) - 0.013) / 0.047);
    c = mix(c, rgb(255, 205, 110) * 1.2, smoothstep(0.05, -0.05, cw) * step(cabin, 0.0));
    float mast = box(yq, float2(-0.004, -0.688), float2(0.004, -0.531));
    c = mix(c, rgb(170, 170, 190), smoothstep(px, -px, mast));
    float2 top = yq - float2(0.0, -0.528);
    glow += float3(1.0, 0.05, 0.05) * (0.00006 / (dot(top, top) + 0.00002) + 0.10) * exp(-dot(top, top) * 500.0);
  }

  // the tree
  float2 tq = p - float2(1.21875, 0.0);
  if (abs(tq.x) < 0.40 && tq.y < 0.10 && tq.y > -0.70) {
    float trunk = box(tq, float2(-0.047, -0.66), float2(0.047, -0.594));
    c = mix(c, rgb(120, 70, 35) * 0.6, smoothstep(px, -px, trunk));
    for (int i = 3; i >= 0; i--) {
      float fi = float(i);
      float ay = -0.031 - 0.1125 * fi, w = 0.125 + 0.0594 * fi;
      float edge = 0.014 * (vnoise(float2(tq.y * 90.0, fi * 3.0 + sign(tq.x))) - 0.5);
      float td = tri(tq + float2(edge * sign(tq.x), 0.0), float2(0.0, ay + 0.094), float2(-w, ay - 0.125), float2(w, ay - 0.125));
      float3 gc = mix(rgb(24, 135, 66), rgb(12, 88, 52), smoothstep(-0.02, 0.02, tq.x));
      gc *= 0.55 + 0.60 * smoothstep(ay - 0.125, ay + 0.094, tq.y) + 0.20 * vnoise(tq * float2(60.0, 120.0));
      c = mix(c, gc, smoothstep(px, -px, td));
    }
    int bi = 0;
    for (int row = 1; row <= 7; row++) {
      float y = (32.0 - (35.0 + float(row) * 2.4)) / 32.0, w = float(row) * 1.35 / 32.0;
      int m = row / 2 + 1;
      for (int j = 0; j <= m; j++) {
        bi++;
        float2 d = tq - float2(-w + 2.0 * w * float(j) / float(m), y);
        float tw = 0.45 + 0.55 * max(0.0, sin(ph * 5.0 + float(bi) * 1.7));
        float d2 = dot(d, d);
        glow += ORN[(row + j) % 4] * tw * (0.00006 / (d2 + 0.00002) + 0.035 * exp(-d2 * 1400.0));
      }
    }
  }
  float sr = min(abs(tq.x), abs(tq.y));                                // its star
  glow += rgb(255, 225, 110) * ((0.00008 / (sr * sr + 0.00005)) * smoothstep(0.13, 0.0, length(tq)) + (0.5 + 0.25 * sin(ph * 3.0)) * 0.9 * exp(-dot(tq, tq) * 90.0));

  // the palm, moving a little in the wind
  float2 pq = p - float2(1.78, 0.0);
  if (abs(pq.x) < 0.5 && pq.y < 0.20 && pq.y > -0.70) {
    float ty = clamp((-0.125 - pq.y) / 0.531, 0.0, 1.0);
    float tx = sin(ty * 1.6) * 0.0625;
    float trunk = abs(pq.x - tx - 0.016) - (0.022 + 0.012 * ty);
    float3 bark = rgb(110, 76, 46) * (0.5 + 0.5 * fract(pq.y * 26.0)) * (0.7 + 0.5 * smoothstep(0.03, -0.03, pq.x - tx));
    c = mix(c, bark, smoothstep(px, -px, trunk) * step(pq.y, -0.125) * step(shore, pq.y));
    float2 crown = float2(0.031 + 0.031 * sin(ph), -0.125);
    for (int i = 0; i < 6; i++) {
      float2 e = float2(FR[i].x, -FR[i].y) / 32.0 * 1.25;
      float2 mid = crown + e * 0.55 + float2(0.0, 0.075);
      float2 end = crown + e + float2(0.0, 0.012 * sin(ph * 2.0 + float(i)));
      float d1 = sdSeg(pq, crown, mid), d2 = sdSeg(pq, mid, end);
      float along = clamp(dot(pq - crown, e) / dot(e, e), 0.0, 1.0);
      float leaf = (0.030 * (1.0 - along * 0.75)) * (0.55 + 0.45 * abs(sin(along * 42.0)));          // the frond is cut into leaves
      c = mix(c, mix(rgb(40, 150, 80), rgb(30, 115, 70), along) * 0.8, smoothstep(leaf + px, leaf - px, min(d1, d2)));
    }
  }

  // the string of lamps across the top
  float gx = p.x * 32.0 + 64.0;
  float wire = abs(p.y - (0.719 - 0.0375 * sin(gx * 0.22))) - 0.0025;
  c = mix(c, float3(0.010, 0.010, 0.018), smoothstep(px, -px, wire) * 0.8);
  float gk = floor((gx - 1.0) / 7.0 + 0.5);
  float lampx = gk * 7.0 + 1.0;
  float2 gd = float2((gx - lampx) / 32.0, p.y - (0.719 - 0.0375 * sin(lampx * 0.22)) + 0.022);
  float chase = fmod(gk + floor(t * 2.0), 3.0) < 0.5 ? 1.0 : 0.32;
  float g2 = dot(gd * float2(1.0, 0.75), gd * float2(1.0, 0.75));
  glow += ORN[int(fmod(gk + 400.0, 4.0))] * chase * (0.00010 / (g2 + 0.00004) + 0.05) * exp(-g2 * 700.0);

  c += glow;

  // the count
  if (party) {
    float2 q1 = (p - float2(0.0, 0.50)) / 0.27;
    float3 gold = mix(rgb(255, 220, 90), rgb(255, 120, 120), smoothstep(-0.2, 1.2, p.x + 0.3 * sin(t * 0.7)));
    c *= 1.0 - 0.75 * clamp(text(font, u, 5, q1, 2.6) * 1.6, 0.0, 1.0);
    c += gold * text(font, u, 5, q1, 3.2) * 0.35;
    c = mix(c, mix(gold, float3(1.0), 0.2), text(font, u, 5, q1, 0.0));
    float2 q2 = (p - float2(0.0, 0.16)) / 0.13;
    c *= 1.0 - 0.7 * clamp(text(font, u, 7, q2, 2.6) * 1.6, 0.0, 1.0);
    c = mix(c, float3(1.0), text(font, u, 7, q2, 0.0));
  } else {
    float2 hq = (p - float2(0.0, 0.885)) / 0.098;
    c *= 1.0 - 0.6 * clamp(text(font, u, 4, hq, 2.6) * 1.6, 0.0, 1.0);
    c += rgb(255, 215, 100) * text(font, u, 4, hq, 3.2) * 0.25;
    c = mix(c, rgb(255, 215, 100), text(font, u, 4, hq, 0.0));
    if (left <= 60.0) {
      int nn = int(ceil(left));
      float beat = fract(left);
      float3 col = rgb(255.0, 90.0 + float(nn) * 2.0, 60.0);
      float em = 0.86 * (0.90 + 0.10 * beat * beat);
      c = pairOf(font, c, p - float2(0.0, 0.40), nn, nn, 0.0, em, col);
      c += col * 0.25 * beat * exp(-dot(p - float2(0.0, 0.40), p - float2(0.0, 0.40)) * 2.5);
    } else {
      int hh = int(rem / 3600.0), mm = int(fmod(rem, 3600.0) / 60.0), ss = int(fmod(rem, 60.0));
      float roll = smoothstep(0.22, 0.0, fract(rem));
      bool m0 = ss == 0, h0 = m0 && mm == 0, d0 = h0 && hh == 0;
      const float em = 0.56, cy = 0.425;
      int dd = min(days, 99);
      c = pairOf(font, c, p - float2(-1.406, cy), dd, max(dd - 1, 0), d0 ? roll : 0.0, em, rgb(255, 110, 110));
      c = pairOf(font, c, p - float2(-0.469, cy), hh, (hh + 23) % 24, h0 ? roll : 0.0, em, rgb(255, 215, 90));
      c = pairOf(font, c, p - float2(0.469, cy), mm, (mm + 59) % 60, m0 ? roll : 0.0, em, rgb(120, 230, 150));
      c = pairOf(font, c, p - float2(1.406, cy), ss, (ss + 59) % 60, roll, em, rgb(110, 200, 255));
      for (int i = 0; i < 4; i++) {
        float2 lq = (p - float2(-1.406 + 0.9375 * float(i), 0.135)) / 0.082;
        c = mix(c, rgb(150, 170, 220), label(font, i, lq));
      }
      float2 dq = float2(min(abs(p.x), abs(p.x - 0.9375)), abs(p.y - cy) - 0.085);
      float dots = length(dq) - 0.030;
      c = mix(c, rgb(225, 225, 255), smoothstep(px, -px, dots) * (0.65 + 0.35 * cos(fract(rem) * 6.28318)));
    }
  }
  return c;
}