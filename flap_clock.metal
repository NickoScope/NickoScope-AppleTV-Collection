// @id flap_clock
// @level 3
// @name.en Flip wall clock
// @name.ru Настенные перекидные часы
// @clock none
static float rbox(float2 p, float2 c, float2 h, float r) {
  float2 d = abs(p - c) - h + r;
  return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - r;
}
// A module of flaps: the recess, and the card in two halves. mask: where the card is.
static float3 flapBase(float3 c, float2 q, float2 hs, float px, thread float &mask) {
  float r = min(hs.x, hs.y) * 0.14;
  float well = rbox(q, float2(0.0), hs + 0.014, r + 0.014);
  c = mix(c, float3(0.0015), smoothstep(px, -px, well));
  c += float3(0.10, 0.11, 0.12) * smoothstep(px * 2.0, 0.0, abs(well)) * smoothstep(0.2, -0.6, q.y / hs.y) * 0.5;      // light on the well's lower lip
  float sd = rbox(q, float2(0.0), hs, r);
  float up = step(0.0, q.y);
  float3 card = mix(float3(0.016, 0.020, 0.026), float3(0.060, 0.068, 0.080), smoothstep(-hs.y, hs.y, q.y));
  card *= mix(0.70, 1.0, up);
  card *= 0.90 + 0.20 * vnoise(q * 260.0);                                      // the grain of the plastic
  float lip = hs.y - q.y;
  card += float3(0.12, 0.13, 0.14) * smoothstep(0.012, 0.0, lip);               // the upper edge catches the lamp
  card *= 1.0 - 0.30 * step(0.5, fract(lip / (hs.y * 0.045))) * smoothstep(hs.y * 0.14, 0.0, lip);        // the pack of flaps behind
  card *= 1.0 - 0.45 * smoothstep(hs.y * 0.30, 0.0, -q.y) * (1.0 - up);         // the upper half's shadow on the lower
  mask = smoothstep(px, -px, sd);
  return mix(c, card, mask);
}
static float3 flapHinge(float3 c, float2 q, float2 hs, float px, float mask) {
  float h = hs.y * 0.016 + 0.0025;
  c = mix(c, float3(0.001), smoothstep(h + px, h - px, abs(q.y)) * mask);
  c += float3(0.11, 0.12, 0.13) * smoothstep(px * 2.5, 0.0, abs(q.y + h + px * 1.5)) * mask;
  float2 e = float2(abs(q.x) - hs.x - 0.004, q.y);                               // the axle's ends
  float pin = length(e) - 0.017;
  c = mix(c, float3(0.20, 0.21, 0.23) * (0.6 + 0.8 * smoothstep(0.012, -0.012, e.y - 0.004)), smoothstep(px, -px, pin));
  return c;
}
static float3 flapInk(float3 c, float2 q, float ink, float mask) {
  float3 white = float3(0.96, 0.955, 0.90) * (q.y > 0.0 ? 1.0 : 0.80);
  return mix(c, white, clamp(ink, 0.0, 1.0) * mask);
}
// One digit on a flap that falls as a real one does. e: seconds since its number changed; T: how long the fall takes.
// The flap hangs a moment, falls faster and faster, strikes, and springs back twice before it lies still.
static float fallInk(texture2d<float> font, float2 q, float hy, float em, int cur, int prev, float e, float T, thread float &shade) {
  int n = cur;
  float y = q.y;
  shade = 1.0;
  if (cur == prev || e < 0.0) return glyph(font, cur, q / em, 0.0);
  float x = clamp(e / T, 0.0, 1.0);
  float a = x * x * (0.35 + 0.65 * x);                                           // gravity: slow off the top, fast at the bottom
  float after = max(e - T, 0.0);
  float spring = 0.30 * exp(-after * 13.0) * abs(sin(after * 21.0)) * step(T, e);  // the rebound, in radians
  if (a < 1.0) {
    float cs = cos(a * 3.14159);
    if (q.y > 0.0) {
      if (a < 0.5) { if (q.y < hy * cs) { n = prev; y = q.y / cs; shade = 0.45 + 0.55 * cs; } else { shade = 0.62 + 0.70 * a; } }
    } else {
      if (a >= 0.5) { float k = -cs; if (-q.y < hy * k) { y = q.y / k; shade = 0.55 + 0.45 * k; } else { n = prev; shade = 0.50 + 0.25 * (1.0 - k); } }
      else { n = prev; shade = 1.0 - 0.55 * a; }                                 // the falling flap's shadow comes down first
    }
  } else if (q.y < 0.0 && spring > 0.001) {
    float k = cos(spring);
    if (-q.y < hy * k) { y = q.y / k; shade = 1.0 - 0.9 * spring; } else { shade = 0.45; }
  }
  return glyph(font, n, float2(q.x, y) / em, 0.0);
}

static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float fit = min(1.0, u.size.x / u.size.y / 2.0);
  p /= fit;
  float px = 2.0 / (u.size.y * fit);
  float3 c = float3(0.0);

  // the frame: four bars of brushed metal, mitred, the lamp on the upper and the left one
  float sdOut = rbox(p, float2(0.0), float2(1.965, 0.965), 0.060);
  float sdIn = rbox(p, float2(0.0), float2(1.855, 0.855), 0.030);
  bool flat = abs(p.y) / 0.965 > abs(p.x) / 1.965;
  float side = flat ? (p.y > 0.0 ? 1.20 : 0.30) : (p.x < 0.0 ? 0.92 : 0.46);
  float across = clamp(-sdOut / 0.11, 0.0, 1.0);
  float grain = flat ? vnoise(float2(p.x * 2.0, p.y * 520.0)) : vnoise(float2(p.x * 520.0, p.y * 2.0));
  float3 metal = float3(0.52, 0.55, 0.59) * side * (0.70 + 0.45 * sin(across * 3.14159)) * (0.80 + 0.40 * grain);
  metal += float3(0.9) * smoothstep(0.010, 0.0, -sdOut) * (side > 0.8 ? 0.6 : 0.05);            // the outer edge, bright where the lamp is
  metal *= 1.0 - 0.6 * smoothstep(0.012, 0.0, sdIn) * (side > 0.8 ? 1.0 : 0.2);
  c = mix(c, metal, smoothstep(px, -px, sdOut));
  float3 face = float3(0.0045, 0.0075, 0.0125) * (0.8 + 0.4 * vnoise(p * 140.0));
  float lit = rbox(p - float2(0.035, -0.045), float2(0.0), float2(1.855, 0.855), 0.030);         // the frame's shadow falls down and right
  face *= 0.30 + 0.70 * smoothstep(0.0, 0.07, -lit);
  c = mix(c, face, smoothstep(px, -px, sdIn));

  int year = int(u.cal.x + 0.5), day = int(u.cal.z + 0.5), before = int(u.cal.w + 0.5);
  int hh = int(floor(u.hour)), mm = int(floor(u.minute)), ss = int(floor(u.second));
  int T = hh * 3600 + mm * 60 + ss;
  int Ts = (T + 86399) % 86400, Tm = (T + 86340) % 86400, Th = (T + 82800) % 86400;
  float sinceS = fract(u.second), sinceM = u.second, sinceH = u.minute * 60.0, sinceD = u.hour * 3600.0;
  float mask, shade;

  // the day of the week
  float2 q = p - float2(-0.905, 0.625);
  float2 hs = float2(0.875, 0.150);
  c = flapBase(c, q, hs, px, mask);
  c = flapHinge(flapInk(c, q, flapWord(font, 1, q / 0.255), mask), q, hs, px, mask);

  // the month, and the day of it
  q = p - float2(0.500, 0.625);
  hs = float2(0.440, 0.150);
  c = flapBase(c, q, hs, px, mask);
  c = flapHinge(flapInk(c, q, flapWord(font, 0, q / 0.255), mask), q, hs, px, mask);
  for (int i = 0; i < 2; i++) {
    q = p - float2(i == 0 ? 1.195 : 1.585, 0.625);
    hs = float2(0.185, 0.150);
    c = flapBase(c, q, hs, px, mask);
    int cur = i == 0 ? day / 10 : day % 10, prev = i == 0 ? before / 10 : before % 10;
    float g = fallInk(font, q, hs.y, 0.30, cur, prev, sinceD - 0.10 * float(1 - i), 0.50, shade);
    c = flapHinge(flapInk(c, q, g, mask) * mix(1.0, shade, mask), q, hs, px, mask);
  }

  // the time, on four large flaps: each falls when its number changes, the left ones a moment after the right
  int curT[4] = { hh / 10, hh % 10, mm / 10, mm % 10 };
  int prevT[4] = { (Th / 3600) / 10, (Th / 3600) % 10, ((Tm / 60) % 60) / 10, ((Tm / 60) % 60) % 10 };
  float cxT[4] = { -0.020, 0.445, 1.085, 1.550 };
  for (int i = 0; i < 4; i++) {
    q = p - float2(cxT[i], -0.047);
    hs = float2(0.218, 0.405);
    c = flapBase(c, q, hs, px, mask);
    float since = (i < 2 ? sinceH : sinceM) - 0.07 * float(3 - i);
    float g = fallInk(font, q, hs.y, 0.66, curT[i], prevT[i], since, 0.55, shade);
    c = flapHinge(flapInk(c, q, g, mask) * mix(1.0, shade, mask), q, hs, px, mask);
  }
  float colon = min(length(p - float2(0.765, 0.10)), length(p - float2(0.765, -0.19))) - 0.030;
  c = mix(c, float3(0.80, 0.80, 0.76), smoothstep(px, -px, colon));

  // the seconds, falling every second; the year; the half of the day
  for (int i = 0; i < 2; i++) {
    q = p - float2(i == 0 ? -0.105 : 0.185, -0.700);
    hs = float2(0.135, 0.138);
    c = flapBase(c, q, hs, px, mask);
    int cur = i == 0 ? ss / 10 : ss % 10, prev = i == 0 ? (Ts % 60) / 10 : (Ts % 60) % 10;
    float g = fallInk(font, q, hs.y, 0.275, cur, prev, sinceS, 0.36, shade);
    c = flapHinge(flapInk(c, q, g, mask) * mix(1.0, shade, mask), q, hs, px, mask);
  }
  q = p - float2(0.800, -0.700);
  hs = float2(0.420, 0.138);
  c = flapBase(c, q, hs, px, mask);
  float ink = 0.0;
  int y = year;
  for (int j = 3; j >= 0; j--) { ink += glyph(font, y % 10, (q - float2((float(j) - 1.5) * 0.175, 0.0)) / 0.265, 0.0); y /= 10; }
  c = flapHinge(flapInk(c, q, ink, mask), q, hs, px, mask);
  q = p - float2(1.510, -0.700);
  hs = float2(0.265, 0.138);
  c = flapBase(c, q, hs, px, mask);
  c = flapHinge(flapInk(c, q, flapWord(font, u.hour >= 12.0 ? 3 : 2, q / 0.225), mask), q, hs, px, mask);

  // the dial
  float2 d = p - float2(-1.030, -0.156);
  float r = length(d);
  const float R = 0.594, F = 0.500;
  c *= 1.0 - 0.75 * smoothstep(R + 0.07, R - 0.03, length(d - float2(0.035, -0.050)));           // its shadow on the face
  if (r < R + px) {
    float ang = atan2(d.x, d.y);                                                 // from 12, clockwise
    float towards = cos(ang + 0.785);                                            // 1 where the ring faces the lamp
    float w = (r - F) / (R - F);
    float3 ring = mix(float3(0.07, 0.075, 0.085), float3(0.92, 0.94, 0.97), pow(0.5 + 0.5 * towards * cos((w - 0.45) * 3.4), 1.6));
    ring *= 0.85 + 0.25 * sin(ang * 2.0 + 1.0);
    ring = mix(ring, float3(0.02), smoothstep(0.012, 0.0, R - r));
    c = mix(c, ring, smoothstep(px, -px, r - R));
    float3 cream = float3(0.94, 0.92, 0.83) * (0.84 + 0.16 * (1.0 - r / F));
    cream *= 0.62 + 0.38 * smoothstep(F, F - 0.075, length(d - float2(-0.022, 0.030)));          // the ring's shadow inside, at the upper left
    float m60 = (fract(ang / 6.28318 * 60.0 + 0.5) - 0.5) / 60.0 * 6.28318 * r;
    float m12 = (fract(ang / 6.28318 * 12.0 + 0.5) - 0.5) / 12.0 * 6.28318 * r;
    float m4 = (fract(ang / 6.28318 * 4.0 + 0.5) - 0.5) / 4.0 * 6.28318 * r;
    float tick = smoothstep(0.0030 + px, 0.0030 - px, abs(m60)) * step(F - 0.050, r) * step(r, F - 0.022);
    tick = max(tick, smoothstep(0.0085 + px, 0.0085 - px, abs(m12)) * step(F - 0.085, r) * step(r, F - 0.022));
    tick = max(tick, smoothstep(0.0140 + px, 0.0140 - px, abs(m4)) * step(F - 0.120, r) * step(r, F - 0.022));
    cream = mix(cream, float3(0.020, 0.022, 0.026), tick);
    float ha = fmod(u.hour, 12.0) / 12.0 * 6.28318, ma = u.minute / 60.0 * 6.28318;
    float sf = fract(u.second);
    float sa = (floor(u.second) + smoothstep(0.0, 0.10, sf) + 0.012 * sin(sf * 60.0) * exp(-sf * 14.0)) / 60.0 * 6.28318;      // it ticks, and trembles
    float2 hd = float2(sin(ha), cos(ha)), md = float2(sin(ma), cos(ma)), sd = float2(sin(sa), cos(sa));
    float2 so = d - float2(0.014, -0.020);
    float sh = min(min(sdSeg(so, -0.05 * hd, 0.270 * hd) - 0.022, sdSeg(so, -0.06 * md, 0.405 * md) - 0.015), sdSeg(so, -0.12 * sd, 0.430 * sd) - 0.005);
    cream *= 1.0 - 0.38 * smoothstep(0.016, -0.004, sh);
    float hh = sdSeg(d, -0.05 * hd, 0.270 * hd) - 0.022 * (1.0 - 0.35 * clamp(dot(d, hd) / 0.27, 0.0, 1.0));
    float mh = sdSeg(d, -0.06 * md, 0.405 * md) - 0.015 * (1.0 - 0.40 * clamp(dot(d, md) / 0.405, 0.0, 1.0));
    cream = mix(cream, float3(0.015, 0.017, 0.020), smoothstep(px, -px, min(hh, mh)));
    float sec = min(sdSeg(d, -0.12 * sd, 0.430 * sd) - 0.0048, length(d + 0.085 * sd) - 0.020);
    cream = mix(cream, float3(0.72, 0.045, 0.030), smoothstep(px, -px, sec));
    cream = mix(cream, float3(0.012), smoothstep(px, -px, r - 0.034));
    cream = mix(cream, float3(0.60, 0.035, 0.025), smoothstep(px, -px, r - 0.016));
    cream += float3(1.0) * 0.07 * smoothstep(0.30, 0.0, length(d - float2(-0.16, 0.22)));         // the glass
    c = mix(c, cream, smoothstep(px, -px, r - F));
  }
  return c;
}