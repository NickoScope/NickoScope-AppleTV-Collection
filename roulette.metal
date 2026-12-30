// @id roulette
// @level 2
// @name.en Roulette
// @name.ru Рулетка
// @clock none
static float3 sphere(float3 under, float2 d, float r, float3 col, float px) {
  float3 s = col * (0.40 + 0.75 * smoothstep(r * 1.2, -r * 0.9, d.x - d.y)) + float3(1.0) * 0.65 * smoothstep(r * 0.42, 0.0, length(d - float2(-r * 0.35, r * 0.38)));
  under *= 1.0 - 0.55 * smoothstep(r * 1.5, r * 0.7, length(d - float2(r * 0.35, -r * 0.45)));
  return mix(under, s, smoothstep(px, -px, length(d) - r));
}

static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float fit = min(1.0, u.size.x / u.size.y / 2.0);
  p /= fit;
  float px = 2.0 / (u.size.y * fit);
  float t = u.time, sec = u.second;
  int hh = int(floor(u.hour)), mm = int(floor(u.minute));
  const float TAU = 6.28318;

  // the cloth: green baize under a lamp, a double gold line round the field
  float3 c = float3(0.008, 0.150, 0.060) * (0.75 + 0.35 * vnoise(p * 260.0)) * (0.45 + 0.85 * exp(-dot((p - float2(0.2, 0.2)) * float2(0.40, 0.70), (p - float2(0.2, 0.2)) * float2(0.40, 0.70))));
  float3 gilt = float3(0.95, 0.70, 0.22);
  float2 fd = abs(p - float2(1.10, 0.0)) - float2(0.78, 0.84);
  float field = length(max(fd, 0.0)) + min(max(fd.x, fd.y), 0.0);
  c = mix(c, gilt * 0.75, (smoothstep(px, -px, abs(field) - 0.006) + smoothstep(px, -px, abs(field + 0.035) - 0.003)) * 0.9);

  // the time in gold on the cloth, the date under it
  float ink = 0.0, shade = 0.0;
  int v[4] = { hh / 10, hh % 10, mm / 10, mm % 10 };
  float xs[4] = { 0.560, 0.870, 1.330, 1.640 };
  for (int i = 0; i < 4; i++) {
    float2 q = (p - float2(xs[i], 0.20)) / 0.50;
    ink += glyph(font, v[i], q, 0.0);
    shade += glyph(font, v[i], q - float2(0.012, -0.018), 1.8);
  }
  float dots = min(length(p - float2(1.10, 0.29)), length(p - float2(1.10, 0.11))) - 0.030;
  c *= 1.0 - 0.55 * clamp(shade, 0.0, 1.0);
  float3 leaf = gilt * (0.60 + 0.55 * pow(abs(sin(p.x * 3.0 + p.y * 5.0 + 0.3)), 2.0));
  c = mix(c, leaf, clamp(ink, 0.0, 1.0));
  c = mix(c, leaf, smoothstep(px, -px, dots));
  c = mix(c, gilt * 0.85, text(font, u, 2, (p - float2(1.10, -0.20)) / 0.078, 0.0));
  // three stacks of chips
  for (int s = 0; s < 3; s++) {
    float fs = float(s);
    float2 base = float2(0.72 + 0.38 * fs, -0.66);
    int high = 4 + (s * 2 + mm) % 4;
    float3 tint = s == 0 ? float3(0.70, 0.03, 0.04) : (s == 1 ? float3(0.03, 0.12, 0.55) : float3(0.03, 0.03, 0.035));
    for (int k = 0; k < high; k++) {
      float2 d = p - (base + float2(0.004 * sin(float(k) * 2.1 + fs), 0.026 * float(k)));
      if (abs(d.x) > 0.16 || abs(d.y) > 0.08) continue;
      float rim = length(d * float2(1.0, 2.6)) - 0.135;
      float body = min(rim, max(abs(d.x) - 0.135, abs(d.y + 0.013) - 0.013));
      float stripe = step(0.5, fract(atan2(d.y * 2.6, d.x) / TAU * 6.0 + 0.1 * float(k)));
      float3 cc = mix(tint, float3(0.92), stripe * step(-0.085, rim) + step(0.0, rim) * step(0.5, fract(d.x * 30.0 + float(k) * 0.3)));
      cc *= 0.55 + 0.6 * smoothstep(0.15, -0.15, d.x) ;
      if (k == 0) c *= 1.0 - 0.5 * smoothstep(0.06, -0.02, length((d - float2(0.03, -0.035)) * float2(1.0, 2.6)) - 0.14);
      c = mix(c, cc, smoothstep(px, -px, body));
      c = mix(c, tint * 1.3 + 0.05, smoothstep(px, -px, length(d * float2(1.0, 2.6)) - 0.090) * step(float(high - 1), float(k)));
    }
  }

  // the wheel
  float2 d = p - float2(-0.92, 0.0);
  float r = length(d);
  c *= 1.0 - 0.60 * smoothstep(1.06, 0.93, length(d - float2(0.03, -0.04)));
  if (r < 1.0) {
    // The wheel stands still while the minute lasts. Eight seconds before the next it is spun: four times round, fast
    // in the middle, and it comes to rest as the new minute begins, where it stood.
    // OK on the remote spins it too, and the ball comes back to the minute's own pocket.
    float pressed = u.ctl.w < 0.5 ? u.ctl.x : 999.0;
    bool due = sec >= 52.0;
    float go = due ? sec - 52.0 : ((pressed < 8.0 && sec < 43.5) ? pressed : -1.0);
    int target = due ? (mm + 1) % 60 : mm;
    float spin = clamp(go / 8.0, 0.0, 1.0);
    float turn = TAU * 4.0 * spin * spin * (3.0 - 2.0 * spin);
    float a = atan2(d.x, d.y) - turn;                                  // from the top, clockwise, as the wheel sees it
    float3 wood = mix(float3(0.16, 0.055, 0.020), float3(0.42, 0.17, 0.060), 0.5 + 0.5 * sin(r * 70.0 + vnoise(d * 6.0) * 9.0)) * (0.65 + 0.5 * pow(abs(sin(atan2(d.y, d.x) - 0.9)), 2.0));
    float3 w = wood;                                                   // the bowl and the track the ball runs on
    w = mix(w, wood * 0.45, smoothstep(0.012, 0.0, abs(r - 0.955)));
    float3 chrome = float3(0.80, 0.82, 0.86) * (0.35 + 0.9 * pow(abs(sin(atan2(d.y, d.x) * 1.0 - 0.8)), 3.0));
    // the ring of numbers and the pockets under it
    float k = floor(a / TAU * 60.0 + 0.5);
    float da = a - k * TAU / 60.0;
    int pocket = int(fmod(k + 600.0, 60.0));
    float3 colr = pocket == 0 ? float3(0.02, 0.36, 0.10) : (pocket % 2 == 1 ? float3(0.55, 0.02, 0.03) : float3(0.012, 0.012, 0.014));
    if (r < 0.845 && r > 0.565) {
      float3 ring = colr * (0.75 + 0.4 * smoothstep(0.565, 0.845, r));
      if (r < 0.700) ring *= 0.55 + 0.35 * smoothstep(0.565, 0.700, r);                  // the pocket is a hollow
      float2 q = float2(da * r, r - 0.772) / 0.056;
      float num = glyph(font, pocket / 10, q + float2(0.30, 0.0), 0.0) + glyph(font, pocket % 10, q - float2(0.30, 0.0), 0.0);
      ring = mix(ring, float3(0.95, 0.93, 0.86), clamp(num, 0.0, 1.0) * step(0.700, r));
      float fret = abs(da * r) - 0.0045;                                                 // the frets between pockets are at the half angles
      ring = mix(ring, chrome, smoothstep(px, -px, abs(abs(da) - TAU / 120.0) * r - 0.004));
      ring = mix(ring, chrome * 0.9, smoothstep(px, -px, abs(r - 0.700) - 0.004));
      w = ring + fret * 0.0;
    }
    w = mix(w, chrome, smoothstep(px, -px, abs(r - 0.848) - 0.005));
    // the cone, the ring of the hours on it
    if (r < 0.565) {
      float3 cone = wood * (0.75 + 0.5 * smoothstep(0.565, 0.10, r));
      float hk = floor(a / TAU * 12.0 + 0.5);
      float hda = a - hk * TAU / 12.0;
      int hour12 = int(fmod(hk + 120.0, 12.0));
      int shown = hour12 == 0 ? 12 : hour12;
      float2 hq = float2(hda * r, r - 0.405) / 0.115;
      float hn = shown >= 10 ? glyph(font, 1, hq + float2(0.30, 0.0), 0.0) + glyph(font, shown % 10, hq - float2(0.30, 0.0), 0.0) : glyph(font, shown, hq, 0.0);
      cone = mix(cone, gilt * (0.7 + 0.5 * pow(abs(sin(atan2(d.y, d.x) - 0.8)), 2.0)), clamp(hn, 0.0, 1.0));
      cone = mix(cone, gilt * 0.8, smoothstep(px, -px, abs(r - 0.500) - 0.004) + smoothstep(px, -px, abs(r - 0.315) - 0.004));
      w = cone;
    }
    c = mix(c, w, smoothstep(px, -px, r - 0.985));
    c = mix(c, chrome, smoothstep(px, -px, abs(r - 0.985) - 0.008));

    // the pearl of the hour, in the wheel's inner ring
    float ha = float(hh % 12) * TAU / 12.0 + turn;
    c = sphere(c, d - 0.530 * float2(sin(ha), cos(ha)), 0.026, float3(0.95, 0.80, 0.45), px);

    // the turret: a hub of chrome and four arms, one with a red jewel that sweeps the seconds
    float sa = sec / 60.0 * TAU;
    for (int i = 0; i < 4; i++) {
      float aa2 = sa + float(i) * TAU / 4.0;
      float2 tip = 0.245 * float2(sin(aa2), cos(aa2));
      float arm = sdSeg(d, float2(0.0), tip) - 0.018;
      c = mix(c * (1.0 - 0.4 * smoothstep(0.04, 0.0, sdSeg(d - float2(0.012, -0.018), float2(0.0), tip) - 0.018)), chrome, smoothstep(px, -px, arm));
      c = sphere(c, d - tip, i == 0 ? 0.036 : 0.028, i == 0 ? float3(0.85, 0.03, 0.04) : float3(0.80, 0.82, 0.86), px);
    }
    c = sphere(c, d, 0.105, float3(0.82, 0.84, 0.88), px);
    c = sphere(c, d, 0.045, gilt, px);

    // the ball
    const float flight = 7.3;                                          // seconds from the throw to the pocket
    float br = 0.632, ba = float(mm) * TAU / 60.0 + turn, show = 1.0;
    if (go >= 0.0) {
      float tau = max(flight - go, 0.0);
      float se = flight / 8.0;
      float turnEnd = TAU * 4.0 * se * se * (3.0 - 2.0 * se);           // where the wheel will be when the ball lands
      ba = float(target) * TAU / 60.0 + (go >= flight ? turn : turnEnd - 7.5 * pow(tau, 1.75));
      float fall = smoothstep(0.0, 1.7, tau);
      br = mix(0.632, 0.915, fall) + 0.045 * abs(sin(tau * 11.0)) * smoothstep(0.0, 0.5, tau) * (1.0 - smoothstep(1.0, 1.7, tau));
      show = smoothstep(0.0, 0.25, go);
    } else {
      show = 1.0 - smoothstep(51.65, 51.90, sec);
    }
    float3 withBall = sphere(c, d - br * float2(sin(ba), cos(ba)), 0.030, float3(0.96, 0.95, 0.90), px);
    c = mix(c, withBall, show);
  }
  c *= 1.0 - 0.20 * dot(p * float2(0.42, 0.75), p * float2(0.42, 0.75));
  return c;
}