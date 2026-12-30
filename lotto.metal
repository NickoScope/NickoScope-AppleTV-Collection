// @id lotto
// @level 3
// @name.en Lotto clock
// @name.ru Часы-лото
// @clock none
constant float3 DYE[6] = { float3(0.85, 0.05, 0.06), float3(0.95, 0.55, 0.03), float3(0.05, 0.50, 0.14), float3(0.05, 0.22, 0.80), float3(0.50, 0.08, 0.60), float3(0.90, 0.75, 0.05) };
// A ball: its colour, a white disc on it with a digit, lit from the upper left. turn: how far it has rolled (radians).
// face 0..1: how much of the disc is towards us (a ball tumbling in the air shows it and hides it).
static float3 ball(texture2d<float> font, float3 c, float2 d, float r, float3 dye, int digit, float turn, float face, float px) {
  float len = length(d);
  c *= 1.0 - 0.45 * smoothstep(r * 1.45, r * 0.75, length(d - float2(r * 0.30, -r * 0.40)));       // its shadow
  if (len > r + px) return c;
  float3 s = dye * (0.30 + 0.85 * smoothstep(r * 1.3, -r * 1.0, d.x - d.y));
  float2 q = rot(d, turn) / r;
  float2 off = q - float2(0.0, (1.0 - face) * 1.4);                    // the disc slides off over the edge as the ball tumbles
  float disc = length(off) - 0.60;
  float3 paper = float3(0.96, 0.95, 0.90) * (0.60 + 0.50 * smoothstep(r * 1.3, -r * 1.0, d.x - d.y));
  paper = mix(paper, float3(0.02), glyph(font, digit, off / 0.95, 0.0));
  s = mix(s, paper, smoothstep(px / r, -px / r, disc) * step(length(off), 1.6));
  s += float3(1.0) * 0.55 * smoothstep(r * 0.40, 0.0, length(d - float2(-r * 0.36, r * 0.40)));     // the lamp in it
  s *= 1.0 - 0.35 * smoothstep(r * 0.75, r, len);
  return mix(c, s, smoothstep(px, -px, len - r));
}

static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float fit = min(1.0, u.size.x / u.size.y / 2.0);
  p /= fit;
  float px = 2.0 / (u.size.y * fit);
  float t = u.time, e = u.second;
  int hh = int(floor(u.hour)), mm = int(floor(u.minute));
  int was = (hh * 60 + mm + 1439) % 1440;
  int cur[4] = { hh / 10, hh % 10, mm / 10, mm % 10 };
  int old[4] = { was / 600, (was / 60) % 10, (was % 60) / 10, was % 10 };
  // OK on the remote draws the time again, at any moment: the four drop and the same four digits roll out anew.
  float pressed = u.ctl.w < 0.5 ? u.ctl.x : 999.0;
  if (pressed < 4.6 && e > 4.6) { e = pressed; for (int i = 0; i < 4; i++) old[i] = cur[i]; }

  // the studio: a dark blue wall, a lamp on it, a floor line
  float3 c = float3(0.010, 0.016, 0.045) + float3(0.030, 0.045, 0.110) * exp(-dot((p - float2(-0.6, 0.3)) * float2(0.5, 0.8), (p - float2(-0.6, 0.3)) * float2(0.5, 0.8)));
  c = mix(c, float3(0.020, 0.014, 0.012) * (0.8 + 0.4 * vnoise(p * float2(4.0, 90.0))), smoothstep(-0.855 + px, -0.855 - px, p.y));

  // the globe's stand and the air pipe under it
  const float2 G = float2(-1.02, 0.14);
  const float R = 0.78;
  float stand = min(max(abs(p.x - G.x) - 0.10, abs(p.y + 0.74) - 0.12), max(abs(p.x - G.x) - 0.42, abs(p.y + 0.84) - 0.035));
  c = mix(c, float3(0.50, 0.52, 0.56) * (0.35 + 0.8 * smoothstep(0.3, -0.3, p.x - G.x + (p.y + 0.8))), smoothstep(px, -px, stand));

  // inside the globe: the air comes up the middle and the balls go with it and fall back down the sides
  float2 gd = p - G;
  float gr = length(gd);
  if (gr < R) {
    c = mix(c, float3(0.020, 0.030, 0.060), 0.55);
    float blow = 0.80 + 0.20 * sin(t * 1.7);
    c += float3(0.6, 0.7, 0.9) * 0.05 * blow * exp(-pow(gd.x * 4.5, 2.0)) * smoothstep(-R, R * 0.4, -gd.y + 0.2) * (0.6 + 0.4 * vnoise(float2(gd.x * 30.0, gd.y * 8.0 - t * 9.0)));
    for (int i = 0; i < 24; i++) {
      float fi = float(i);
      float2 h = hash22(float2(fi, 3.0)), h2 = hash22(float2(fi, 11.0));
      float a = t * (2.2 + 2.6 * h.x) * blow + fi * 2.4, b = t * (1.9 + 2.9 * h.y) * blow + fi * 1.7;
      float2 v = float2(0.62 * sin(a) + 0.34 * sin(a * 1.73 + h2.x * 6.0), 0.55 * sin(b + 1.0) + 0.30 * sin(b * 2.11 + h2.y * 6.0) + 0.14 * abs(sin(b * 3.3)));
      v /= max(1.0, length(v) * 1.05);
      float2 at = v * (R - 0.105);
      if (abs(gd.x - at.x) > 0.11 || abs(gd.y - at.y) > 0.11) continue;
      c = ball(font, c, gd - at, 0.092, DYE[i % 6], i % 10, a * 1.3, 0.5 + 0.5 * cos(b * 1.5 + fi), px);
    }
  }
  // the glass itself: a bright rim, the lamp's window on it, a darker belt where the two halves meet
  float rim = abs(gr - R);
  c += float3(0.65, 0.80, 1.00) * (smoothstep(0.016, 0.0, rim) * 0.55 + exp(-pow((gr - R + 0.05) * 16.0, 2.0)) * 0.10 * step(gr, R));
  if (gr < R) {
    c += float3(1.0) * 0.16 * smoothstep(0.30, 0.0, length((gd - float2(-0.34, 0.38)) * float2(1.0, 1.9))) + float3(1.0) * 0.05 * smoothstep(0.10, 0.0, length(gd - float2(0.36, -0.42)));
    c = mix(c, float3(0.45, 0.47, 0.52), smoothstep(0.012, 0.004, abs(gd.y)) * 0.35);
  }

  // the chute out of the globe and the rail the drawn balls stand on
  const float railY = -0.56, r = 0.215;
  float2 mouth = float2(-0.42, -0.36);
  float slope = sdSeg(p, mouth + float2(0.0, -r - 0.012), float2(0.02, railY - r - 0.012));
  float rail = min(slope, sdSeg(p, float2(0.02, railY - r - 0.012), float2(1.93, railY - r - 0.012))) - 0.012;
  c = mix(c * (1.0 - 0.4 * smoothstep(0.05, 0.0, rail)), float3(0.75, 0.77, 0.82) * (0.45 + 0.8 * smoothstep(0.012, -0.012, p.y - (railY - r - 0.012))), smoothstep(px, -px, rail));
  for (int i = 0; i < 3; i++) {                                         // its legs
    float leg = max(abs(p.x - (0.10 + 0.88 * float(i))) - 0.012, max(p.y - (railY - r - 0.02), -0.86 - p.y));
    c = mix(c, float3(0.40, 0.42, 0.46), smoothstep(px, -px, leg));
  }
  float slot[4] = { 0.30, 0.74, 1.26, 1.70 };

  // the minute before's four balls: the rail lets them go and they fall
  if (e < 1.4) {
    for (int i = 0; i < 4; i++) {
      float fall = max(e - 0.06 * float(i), 0.0);
      float2 at = float2(slot[i] + 0.10 * fall, railY - 3.2 * fall * fall);
      c = ball(font, c, p - at, r, DYE[i], old[i], -1.5 * fall, 1.0, px);
    }
  }
  // the new ones: out of the globe one after another, down the chute and along the rail, the last digit first
  for (int i = 0; i < 4; i++) {
    float out = 0.95 + 0.62 * float(3 - i);                             // when this one leaves the globe
    float go = clamp((e - out) / 1.55, 0.0, 1.0);
    if (e < out) continue;
    float ease = 1.0 - (1.0 - go) * (1.0 - go);                         // it rolls off its speed
    float x = mix(mouth.x, slot[i], ease);
    float y = x < 0.02 ? mix(mouth.y, railY, clamp((x - mouth.x) / (0.02 - mouth.x), 0.0, 1.0)) : railY;
    y += 0.03 * abs(sin(go * 9.0)) * (1.0 - go) * step(0.02, x);        // a small hop where the chute meets the rail
    c = ball(font, c, p - float2(x, y), r, DYE[i], cur[i], (x - slot[i]) / r, 1.0, px);
  }
  float colon = length(float2(p.x - 1.00, abs(p.y - railY) - 0.085)) - 0.026;
  c = mix(c, float3(0.90, 0.92, 1.0) * (0.55 + 0.45 * cos(fract(u.second) * 6.28318)), smoothstep(px, -px, colon) * step(4.4, e));

  // the day and the date over the rail
  float2 tq = (p - float2(1.00, 0.42)) / 0.092;
  c += float3(0.55, 0.66, 0.95) * text(font, u, 2, tq, 0.0) * 0.9;
  c *= 1.0 - 0.22 * dot(p * float2(0.42, 0.75), p * float2(0.42, 0.75));
  return c;
}