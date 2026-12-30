// @id tourbillon
// @level 3
// @name.en Tourbillon
// @name.ru Турбийон
// @clock none
static float beam(float d, float w) { return exp(-d * d / (w * w)) + 0.16 * w * w / (d * d + w * w * 5.0); }
static float ringD(float2 p, float r) { return abs(length(p) - r); }
// The outline of a toothed wheel: N teeth of height h on a circle R, turned by ang.
static float wheelD(float2 p, float R, float h, float N, float ang) {
  float r = length(p), a = atan2(p.y, p.x) + ang;
  return abs(r - (R + h * clamp(sin(N * a) * 2.4, -1.0, 1.0)));
}
// Marks round a circle: N of them from r0 to r1.
static float marksD(float2 p, float N, float r0, float r1) {
  float r = length(p), a = atan2(p.x, p.y);
  float across = (fract(a / 6.28318 * N + 0.5) - 0.5) / N * 6.28318 * r;
  return length(float2(across, max(max(r0 - r, r - r1), 0.0)));
}
// The balance at time t, seen from the cage's middle: rim, two arms, four weights, the hairspring, the roller's jewel.
static float balance(float2 d, float t, float w) {
  float swing = 2.35 * sin(t * 6.28318 * 2.5);                        // two and a half swings a second
  float2 b = rot(d, -swing);
  float I = beam(ringD(b, 0.300), w) + beam(sdSeg(b, float2(-0.300, 0.0), float2(0.300, 0.0)), w);
  I += beam(ringD(float2(abs(b.x) - 0.300, b.y), 0.022), w) + beam(ringD(float2(b.x, abs(b.y) - 0.300), 0.022), w);
  float r = length(b), a = atan2(b.y, b.x);
  float pitch = 0.0052 * (1.0 + 0.10 * sin(t * 6.28318 * 2.5));        // the spring opens and closes as the balance swings
  float k = floor((r / pitch - a) / 6.28318 + 0.5);
  float spiral = abs(r - pitch * (a + 6.28318 * k));
  I += beam(spiral, w * 0.8) * step(0.030, r) * step(r, 0.200) * 0.75;
  I += beam(ringD(b - float2(0.0, -0.085), 0.012), w);
  return I;
}

static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float fit = min(1.0, u.size.x / u.size.y / 2.0);
  p /= fit;
  float t = u.time;
  float w = 0.0042 + 1.0 / (u.size.y * fit);
  float I = 0.0, faint = 0.0;

  // the tube's own grid
  float2 gq = abs(fract(p / 0.25 + 0.5) - 0.5) * 0.25;
  faint += beam(min(gq.x, gq.y), w * 0.6) * 0.045 + beam(min(abs(p.x), abs(p.y)), w * 0.6) * 0.05;

  // the dial
  float2 d = p - float2(-1.02, 0.02);
  I += beam(ringD(d, 0.80), w) + 0.45 * beam(ringD(d, 0.765), w);
  I += beam(marksD(d, 12.0, 0.66, 0.75), w) + 0.5 * beam(marksD(d, 60.0, 0.72, 0.75), w);
  I += 0.8 * beam(sdDigit((d - float2(-0.062, 0.52)) / 0.105, 1) * 0.105, w) + 0.8 * beam(sdDigit((d - float2(0.062, 0.52)) / 0.105, 2) * 0.105, w);
  I += 0.8 * beam(sdDigit((d - float2(0.53, 0.0)) / 0.105, 3) * 0.105, w) + 0.8 * beam(sdDigit((d - float2(0.0, -0.53)) / 0.105, 6) * 0.105, w);
  I += 0.8 * beam(sdDigit((d - float2(-0.53, 0.0)) / 0.105, 9) * 0.105, w);
  float ha = fmod(u.hour, 12.0) / 12.0 * 6.28318, ma = u.minute / 60.0 * 6.28318;
  float2 hd = float2(sin(ha), cos(ha)), md = float2(sin(ma), cos(ma));
  float2 hn = float2(hd.y, -hd.x), mn = float2(md.y, -md.x);
  float hour = min(min(sdSeg(d, hn * 0.035, hd * 0.40), sdSeg(d, -hn * 0.035, hd * 0.40)), min(sdSeg(d, hn * 0.035, -hd * 0.08), sdSeg(d, -hn * 0.035, -hd * 0.08)));
  float minute = min(min(sdSeg(d, mn * 0.026, md * 0.62), sdSeg(d, -mn * 0.026, md * 0.62)), min(sdSeg(d, mn * 0.026, -md * 0.10), sdSeg(d, -mn * 0.026, -md * 0.10)));
  I += 1.25 * beam(hour, w) + 1.25 * beam(minute, w) + beam(ringD(d, 0.022), w);
  // the train: the centre wheel under the hands, then two more down to the cage
  float sec = u.minute * 60.0;
  faint += 0.55 * beam(wheelD(d, 0.30, 0.012, 64.0, -u.minute / 60.0 * 6.28318), w) + 0.4 * beam(ringD(d, 0.10), w);
  float2 d3 = p - float2(-0.34, -0.52);
  faint += 0.7 * beam(wheelD(d3, 0.27, 0.012, 60.0, sec / 450.0 * 6.28318), w) + 0.5 * beam(ringD(d3, 0.045), w) + 0.4 * beam(marksD(d3, 5.0, 0.06, 0.22), w);
  float2 d4 = p - float2(0.16, -0.60);
  faint += 0.7 * beam(wheelD(d4, 0.19, 0.011, 48.0, -u.second / 60.0 * 6.28318), w) + 0.5 * beam(ringD(d4, 0.035), w) + 0.4 * beam(marksD(rot(d4, u.second / 60.0 * 6.28318), 4.0, 0.05, 0.15), w);
  // the barrel above, its spring wound inside
  float2 db = p - float2(-0.02, 0.60);
  float rb = length(db), ab = atan2(db.y, db.x) + t * 0.01;
  float kb = floor((rb / 0.0075 - ab) / 6.28318 + 0.5);
  faint += 0.8 * beam(wheelD(db, 0.30, 0.012, 72.0, t * 0.002), w) + 0.5 * beam(abs(rb - 0.0075 * (ab + 6.28318 * kb)), w * 0.8) * step(0.05, rb) * step(rb, 0.26);
  // the bridges: two bars, a screw's ring at each end
  faint += 0.45 * beam(sdSeg(p, float2(-0.34, -0.52), float2(0.16, -0.60)), w) + 0.45 * beam(sdSeg(p, float2(-0.02, 0.60), float2(-0.34, -0.52)), w);

  // the tourbillon
  float2 c0 = p - float2(1.02, -0.02);
  I += beam(ringD(c0, 0.70), w) + 0.6 * beam(wheelD(c0, 0.665, 0.010, 90.0, 0.0), w);             // the fixed wheel the cage walks round
  I += 0.5 * beam(marksD(c0, 60.0, 0.71, 0.74), w) + 0.9 * beam(marksD(c0, 12.0, 0.71, 0.77), w);
  float turn = u.second / 60.0 * 6.28318;                               // once a minute, so the cage shows the seconds
  float2 cg = rot(c0, turn);                                            // seen from the cage
  I += beam(ringD(cg, 0.55), w);
  for (int i = 0; i < 3; i++) {
    float2 arm = rot(cg, float(i) * 2.0944);
    I += beam(min(sdSeg(arm, float2(0.030, 0.34), float2(0.060, 0.55)), sdSeg(arm, float2(-0.030, 0.34), float2(-0.060, 0.55))), w);
    I += 0.8 * beam(ringD(arm - float2(0.0, 0.49), 0.020), w);
  }
  I += 1.3 * beam(min(sdSeg(cg, float2(0.0, 0.55), float2(-0.030, 0.63)), min(sdSeg(cg, float2(0.0, 0.55), float2(0.030, 0.63)), sdSeg(cg, float2(-0.030, 0.63), float2(0.030, 0.63)))), w);   // its pointer
  I += beam(ringD(cg, 0.34), w * 0.8) * 0.5;
  // the balance, with what the beam left of it a moment ago
  I += balance(cg, t, w) + 0.45 * balance(cg, t - 0.012, w) + 0.22 * balance(cg, t - 0.026, w) + 0.10 * balance(cg, t - 0.044, w);
  // the escape wheel in the cage, a step at each beat, and the fork that lets it go
  float beat = floor(t * 5.0);
  float2 ew = cg - float2(0.0, -0.44);
  float ea = (beat + smoothstep(0.0, 0.25, fract(t * 5.0))) / 30.0 * 6.28318;
  float re = length(ew), ae = atan2(ew.y, ew.x) + ea;
  float saw = fract(ae / 6.28318 * 15.0);
  I += beam(abs(re - (0.070 + 0.030 * saw)), w) * step(re, 0.12) + 0.7 * beam(ringD(ew, 0.045), w) + beam(ringD(ew, 0.012), w);
  float rock = (fmod(beat, 2.0) < 0.5 ? 1.0 : -1.0) * 0.20 * smoothstep(0.0, 0.2, fract(t * 5.0));
  float2 fk = rot(cg - float2(0.0, -0.29), rock * (fmod(beat, 2.0) < 0.5 ? 1.0 : 1.0));
  I += beam(min(sdSeg(fk, float2(0.0, -0.06), float2(0.0, 0.16)), min(sdSeg(fk, float2(-0.06, -0.06), float2(0.06, -0.06)), sdSeg(fk, float2(-0.025, 0.16), float2(0.025, 0.16)))), w);

  // the date below, written by the same beam
  float2 tq = (p - float2(0.0, -0.90)) / 0.085;
  I += 0.9 * text(font, u, 2, tq, 0.0) + 0.5 * text(font, u, 2, tq, 2.5);

  I += faint * 0.55;
  float flicker = 0.94 + 0.06 * sin(t * 61.0) * sin(t * 7.3);
  float3 c = float3(0.035, 1.000, 0.300) * I * 0.80 * flicker;
  c += float3(0.55, 1.00, 0.70) * max(I - 0.9, 0.0) * 0.55;             // where the beam is hot it goes white
  c += float3(0.000, 0.016, 0.006) * (1.0 - 0.5 * dot(p * float2(0.45, 0.8), p * float2(0.45, 0.8)));       // the tube's glass is never quite black
  c *= 1.0 - 0.35 * pow(dot(p * float2(0.47, 0.90), p * float2(0.47, 0.90)), 2.0);
  return c;
}