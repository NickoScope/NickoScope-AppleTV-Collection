// @id belt_clock
// @level 3
// @name.en Belt clock
// @name.ru Ленточные часы
// @clock none
static float stepTo(float x) {                                        // a stepper's move: there, a little past, and back
  x = clamp(x, 0.0, 1.0);
  return x * x * (3.0 - 2.0 * x) + 0.055 * sin(x * 6.28318) * (1.0 - x);
}
// An upright belt: its middle at cx, half its width halfW, the number being read at yWin, its pulleys' tops at yTop and
// yBot. value is the number read now, of mod numbers in all; e 0..1 how far the belt has come to it. lying: the same
// belt laid level (p turned a quarter), its numbers kept upright.
static float3 belt(texture2d<float> font, float3 c, float2 p, float cx, float halfW, float yWin, float yTop, float yBot,
                   float spacing, float em, int value, int mod, float e, float px, bool lying) {
  float ax = p.x - cx;
  if (abs(ax) > halfW + 0.10 || p.y > yTop + 0.06 || p.y < yBot - 0.06) return c;
  const float R = 0.15;                                               // the pulleys' radius
  float2 sh = float2(ax - (lying ? -0.020 : 0.022), p.y - (lying ? 0.022 : -0.020));           // the belt's shadow on the plate
  c *= 1.0 - 0.60 * smoothstep(0.035, -0.02, abs(sh.x) - halfW) * step(yBot - 0.02, sh.y) * step(sh.y, yTop + 0.02);
  float y = p.y, round = 1.0;
  float up = (y - (yTop - R)) / R, dn = ((yBot + R) - y) / R;
  if (up > 0.0) { float th = asin(clamp(up, 0.0, 1.0)); y = (yTop - R) + R * th; round = cos(th); }
  if (dn > 0.0) { float th = asin(clamp(dn, 0.0, 1.0)); y = (yBot + R) - R * th; round = cos(th); }
  float cs = (yWin - y) / spacing - (1.0 - e);                        // numbers from the one being read
  float n = floor(cs + 0.5), f = cs - n;
  int v = int(fmod(float(value) + n + float(mod) * 8.0, float(mod)));
  float2 q = (lying ? float2(f * spacing, ax) : float2(ax, -f * spacing)) / em;
  float ink = glyph(font, v / 10, q + float2(0.31, 0.0), 0.0) + glyph(font, v % 10, q - float2(0.31, 0.0), 0.0);
  float run = cs * spacing;
  float3 b = float3(0.014, 0.014, 0.016) * (0.75 + 0.5 * vnoise(float2(ax * 260.0, run * 260.0)));
  b += float3(0.010) * step(0.5, fract((ax + run) * 70.0)) + float3(0.008) * step(0.5, fract((ax - run) * 70.0));      // the weave
  float tooth = step(0.5, fract(run / 0.050)) * step(halfW * 0.85, abs(ax));
  b = mix(b, float3(0.040, 0.040, 0.046), tooth);                     // the teeth along both edges
  b = mix(b, float3(0.94, 0.93, 0.89) * (0.92 + 0.08 * vnoise(q * 90.0)), clamp(ink, 0.0, 1.0) * step(abs(ax), halfW * 0.82));
  float lamp = lying ? smoothstep(-halfW, halfW, ax) : smoothstep(halfW, -halfW, ax);          // the lamp is up and to the left
  b *= (0.30 + 0.80 * round) * (0.78 + 0.34 * lamp);
  b += float3(0.10, 0.10, 0.11) * smoothstep(0.012, 0.0, halfW - abs(ax)) * round;              // the edge catches the light
  float on = smoothstep(px, -px, abs(ax) - halfW) * step(yBot, p.y) * step(p.y, yTop);
  c = mix(c, b, on);
  // the pulleys' flanges, seen edge on at both ends
  float fl = min(abs(p.y - (yTop - R)), abs(p.y - (yBot + R)));
  float flange = max(abs(ax) - (halfW + 0.035), fl - R);
  float rim = max(abs(abs(ax) - (halfW + 0.020)) - 0.016, fl - R);
  float curve = sqrt(max(1.0 - (fl / R) * (fl / R), 0.0));
  c = mix(c, float3(0.62, 0.64, 0.68) * (0.25 + 0.95 * curve) * (0.8 + 0.4 * vnoise(float2(ax * 40.0, p.y * 600.0))), smoothstep(px, -px, rim) * step(flange, 0.0));
  return c;
}
// A wheel of brass: N teeth, turned by ang, round the point d is measured from.
static float3 wheel(float3 c, float2 d, float R, float N, float ang, float px) {
  float r = length(d), a = atan2(d.y, d.x) + ang;
  if (r > R * 1.2) return c * (1.0 - 0.45 * smoothstep(R * 1.25, R * 1.0, length(d - float2(0.02, -0.025))));
  float outer = R * (1.0 + 0.075 * clamp(sin(N * a) * 2.6, -1.0, 1.0));
  float holes = length(float2(r - R * 0.56, (fract(a / 6.28318 * 5.0) - 0.5) / 5.0 * 6.28318 * r)) - R * 0.20;
  float3 brass = float3(0.78, 0.55, 0.20) * (0.55 + 0.55 * pow(abs(sin(a * 1.0 - ang + 0.9)), 3.0)) * (0.85 + 0.25 * vnoise(float2(r * 300.0, a * 3.0)));
  brass *= 0.85 + 0.25 * smoothstep(R * 0.9, R * 0.2, r);
  float3 m = brass;
  m = mix(m, float3(0.90, 0.90, 0.92) * (0.5 + 0.5 * cos(a - ang)), smoothstep(px, -px, r - R * 0.13));        // the steel arbor
  float mask = smoothstep(px, -px, r - outer) * smoothstep(-px, px, holes);
  c *= 1.0 - 0.45 * smoothstep(R * 1.25, R * 1.0, length(d - float2(0.02, -0.025))) * (1.0 - mask);
  return mix(c, m, mask);
}

static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float fit = min(1.0, u.size.x / u.size.y / 2.0);
  p /= fit;
  float px = 2.0 / (u.size.y * fit);
  int hh = int(floor(u.hour)), mm = int(floor(u.minute)), ss = int(floor(u.second));
  float eS = stepTo(fract(u.second) / 0.24), eM = stepTo(u.second / 0.60), eH = stepTo(u.minute * 60.0 / 1.0);

  // the plate: dark steel brushed level, engraved rings, a screw in each corner
  float3 c = float3(0.050, 0.054, 0.062) * (0.60 + 0.55 * vnoise(float2(p.x * 2.5, p.y * 520.0))) * (0.55 + 0.75 * exp(-dot((p - float2(-0.5, 0.4)) * float2(0.45, 0.7), (p - float2(-0.5, 0.4)) * float2(0.45, 0.7))));
  float eng = min(abs(length(p - float2(-1.18, -0.52)) - 0.50), abs(length(p - float2(-1.18, -0.52)) - 0.53));
  c *= 1.0 - 0.5 * smoothstep(0.006, 0.0, eng);
  for (int i = 0; i < 4; i++) {
    float2 d = p - float2(i % 2 == 0 ? -1.86 : 1.86, i < 2 ? 0.86 : -0.86);
    float r = length(d);
    if (r > 0.09) continue;
    float3 s = float3(0.55, 0.57, 0.62) * (0.45 + 0.75 * smoothstep(0.07, -0.07, d.x - d.y)) ;
    s = mix(s, float3(0.02), smoothstep(0.010 + px, 0.010 - px, abs(rot(d, 0.6 + float(i)).y)) * step(r, 0.055));       // the slot
    c = mix(c * (1.0 - 0.5 * smoothstep(0.085, 0.06, r)), s, smoothstep(px, -px, r - 0.062));
  }

  // the wheels below, the small one driven by the large; the seconds' motor turns them a tooth a second
  float turn = (float(ss) + eS) / 24.0 * 6.28318;
  c = wheel(c, p - float2(-1.18, -0.52), 0.30, 24.0, turn, px);
  c = wheel(c, p - float2(-0.70, -0.62), 0.175, 14.0, -turn * 24.0 / 14.0 + 0.224, px);
  c = wheel(c, p - float2(-0.42, -0.46), 0.115, 9.0, turn * 24.0 / 9.0 + 0.10, px);

  // the three belts
  c = belt(font, c, float2(p.y, -p.x), 0.12, 0.250, 0.50, 1.84, 0.03, 0.80, 0.47, hh, 24, eH, px, true);
  c = belt(font, c, p, 0.50, 0.300, 0.12, 0.90, -0.90, 0.50, 0.50, mm, 60, eM, px, false);
  c = belt(font, c, p, 1.28, 0.200, 0.12, 0.90, -0.90, 0.34, 0.33, ss, 60, eS, px, false);

  // the reading frame over them: polished steel, a red mark at each end
  float2 fd = abs(p - float2(0.36, 0.12)) - float2(1.17, 0.270);
  float frame = abs(length(max(fd, 0.0)) + min(max(fd.x, fd.y), 0.0) - 0.03) - 0.020;
  c *= 1.0 - 0.45 * smoothstep(0.03, 0.0, abs(length(max(fd - float2(-0.016, 0.02) * 0.0, 0.0)) + min(max(fd.x, fd.y), 0.0) - 0.03 + 0.012) - 0.020);
  float3 steel = float3(0.72, 0.74, 0.78) * (0.35 + 0.85 * smoothstep(-0.02, 0.02, -frame * 0.0 + (p.y - 0.12) * (p.y > 0.12 ? 0.08 : -0.02)));
  steel = float3(0.70, 0.72, 0.77) * (0.40 + 0.75 * smoothstep(0.30, -0.30, (p.x - 0.36) * 0.25 - (p.y - 0.12)));
  c = mix(c, steel, smoothstep(px, -px, frame));
  float mark = min(max(abs(p.y - 0.12) - (0.045 - (p.x + 0.86) * 0.9), -(p.x + 0.86)), max(abs(p.y - 0.12) - (0.045 + (p.x - 1.58) * 0.9), p.x - 1.58));
  c = mix(c, float3(0.80, 0.045, 0.030), smoothstep(px, -px, mark) * step(-0.92, p.x) * step(p.x, 1.64));

  // the glass over it all: one soft band of light
  float band = p.x * 0.5 + p.y + 0.25;
  c += float3(0.55, 0.62, 0.72) * 0.045 * smoothstep(0.22, 0.0, abs(band)) + float3(0.5, 0.56, 0.66) * 0.022 * smoothstep(0.08, 0.0, abs(band - 0.42));
  c *= 1.0 - 0.28 * dot(p * float2(0.42, 0.75), p * float2(0.42, 0.75));
  return c;
}