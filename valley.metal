// @id valley
// @level 2
// @name.en Green valley
// @name.ru Зелёная долина
// @clock corner
static float vRiver(float x) { return 40.0 * sin(x * 0.015) + 14.0 * cos(x * 0.006); }
// Where trees stand, 0..1: the woods on both slopes and groves here and there on the valley floor.
static float vWood(float2 w, float d) {
  float grove = smoothstep(0.50, 0.72, sin(w.x * 0.043 + 1.3) * sin(w.y * 0.051 + 0.7) + 0.25 * sin(w.x * 0.11 + w.y * 0.07));
  return max(smoothstep(70.0, 125.0, abs(w.y)), grove * smoothstep(24.0, 40.0, d));
}
// The ground, in metres, without the water (the river bed lies below 0.45, the water's level).
static float vLand(float2 w) {
  float d = abs(w.y - vRiver(w.x));
  float ay = abs(w.y);
  float b = 4.0 + 2.2 * sin(w.x * 0.028) * cos(w.y * 0.035) + 1.3 * sin(w.x * 0.012 + w.y * 0.02) + 0.008 * min(ay, 150.0);
  float2 a1 = w - float2(300.0, -40.0), a2 = w - float2(120.0, 70.0);
  float k1 = max(0.0, 1.0 - dot(a1, a1) / 2600.0), k2 = max(0.0, 1.0 - dot(a2, a2) / 2000.0);
  b += 6.0 * k1 * k1 * (3.0 - 2.0 * k1) + 5.0 * k2 * k2 * (3.0 - 2.0 * k2);
  float wood = vWood(w, d);
  if (wood > 0.0) b += wood * (4.2 + 2.6 * vnoise(w * 0.24) + 1.3 * vnoise(w * 0.71) + 3.0 * smoothstep(70.0, 125.0, ay) * (1.0 + sin(w.x * 0.021) * sin(w.y * 0.017 + 1.0)));
  return mix(-0.6, b, smoothstep(8.0, 27.0, d));
}
static float3 vSky(float3 rd, float3 sun, float t) {
  float e = max(rd.z, 0.0);
  float3 c = mix(float3(0.74, 0.83, 0.90), float3(0.52, 0.70, 0.86), smoothstep(0.0, 0.10, e));
  c = mix(c, float3(0.27, 0.47, 0.74), smoothstep(0.08, 0.30, e));
  c = mix(c, float3(0.11, 0.24, 0.50), smoothstep(0.25, 0.75, e));
  float sd = max(dot(rd, sun), 0.0);
  float2 cu = rd.xy / (e + 0.10) * 0.34 + float2(t * 0.004, 0.0);
  float cl = smoothstep(0.46, 0.76, fbm3(cu) + 0.12 * vnoise(cu * 9.0)) * smoothstep(0.0, 0.07, e);
  c = mix(c, float3(1.00, 0.96, 0.90) * (0.78 + 0.35 * pow(sd, 6.0)), cl * 0.8);
  c += float3(1.00, 0.80, 0.50) * (0.10 * pow(sd, 10.0) + 0.40 * pow(sd, 220.0));
  c += float3(1.00, 0.96, 0.86) * 2.0 * smoothstep(0.99972, 0.99984, sd) * (1.0 - cl * 0.7);
  return c;
}
// How much of the sun reaches a point: the hills and the woods throw long shadows.
static float vShade(float3 q, float3 sun) {
  float sh = 1.0;
  for (int i = 1; i <= 8; i++) {
    float st = 1.5 * pow(float(i), 1.55);
    float3 s = q + sun * st;
    sh = min(sh, 5.0 * (s.z - vLand(s.xy)) / st + 0.6);
  }
  return clamp(sh, 0.0, 1.0);
}

static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float fit = min(1.0, u.size.x / u.size.y / 2.0);
  p /= fit;
  float t = u.time;
  float ang = u.second / 60.0 * 6.28318;
  float3 ro = float3(196.0 + cos(ang) * 150.0, sin(ang) * 150.0, 36.0 + 5.0 * sin(ang * 2.0));
  float2 f2 = normalize(float2(196.0, 0.0) - ro.xy);
  float3 rd = normalize(float3(f2, 0.0) * 2.8 + float3(f2.y, -f2.x, 0.0) * p.x + float3(0.0, 0.0, 1.0) * (p.y - 0.42));
  const float3 sun = normalize(float3(-0.5, -0.3, 0.27));
  const float3 sunCol = float3(1.00, 0.90, 0.72);
  if (rd.z > -0.0015) {
    // far ridges stand behind the valley, bluer and paler with distance
    float3 sky = vSky(rd, sun, t);
    float az = atan2(rd.y, rd.x), e = max(rd.z, 0.0);
    float3 air = float3(0.66, 0.76, 0.84) + float3(0.30, 0.16, 0.02) * pow(max(dot(rd, sun), 0.0), 4.0);
    for (int i = 0; i < 3 && e < 0.12; i++) {
      float fi = float(i);
      float ridge = 0.016 + 0.018 * (2.0 - fi) + (0.050 - 0.012 * fi) * fbm3(float2(az * (2.2 + fi * 1.3) + fi * 9.0, fi));
      float3 rc = mix(float3(0.13, 0.27, 0.20), air, max(0.90 - 0.12 * fi, smoothstep(0.030, 0.0, e)));
      sky = mix(sky, rc, smoothstep(0.0015, -0.0015, e - ridge));
    }
    return sky;
  }

  float t1 = min((ro.z - 0.45) / -rd.z, 3000.0);
  float tt = max((ro.z - 26.0) / -rd.z, 0.0);
  bool land = false;
  for (int i = 0; i < 90; i++) {
    float3 q = ro + rd * tt;
    float dh = q.z - vLand(q.xy);
    if (dh < 0.0015 * tt) { land = true; break; }
    tt += max(dh * 0.55, 0.004 * tt + 0.08);
    if (tt >= t1) break;
  }
  float3 c;
  if (land || tt < t1 || vLand((ro + rd * t1).xy) > 0.5) {     // far off the ray ends in the haze over land, not in the river
    tt = min(tt, t1);
    float3 q = ro + rd * tt;
    float2 w = q.xy;
    float e = 0.25 + 0.004 * tt;
    float3 n = normalize(float3(vLand(w - float2(e, 0.0)) - vLand(w + float2(e, 0.0)), vLand(w - float2(0.0, e)) - vLand(w + float2(0.0, e)), 2.0 * e));
    float near = exp(-tt / 160.0);
    float3 g = mix(float3(0.20, 0.40, 0.09), float3(0.29, 0.50, 0.12), smoothstep(0.35, 0.65, vnoise(w * 0.06)));
    g *= 1.0 + near * 0.35 * (vnoise(w * 2.3) - 0.5) + 0.20 * (vnoise(w * 0.4) - 0.5);
    float meadow = smoothstep(0.52, 0.68, vnoise(w * 0.017 + 40.0));
    g = mix(g, float3(0.40, 0.62, 0.15), meadow * 0.8);
    float2 fl = w * 1.1, fid = floor(fl);
    float fh = hash21(fid);
    g = mix(g, fh > 0.96 ? float3(1.0, 0.95, 0.80) : float3(1.0, 0.82, 0.20),
            meadow * near * step(0.90, fh) * smoothstep(0.28, 0.12, length(fract(fl) - 0.5 - (hash22(fid) - 0.5) * 0.5)));
    float3 sand = float3(0.88, 0.81, 0.65) * (0.92 + 0.16 * vnoise(w * 1.9));
    g = mix(sand, g, smoothstep(0.9, 2.0, q.z));
    float wood = vWood(w, abs(w.y - vRiver(w.x)));
    float crown = 0.65 * vnoise(w * 0.24) + 0.35 * vnoise(w * 0.71);
    float3 leaf = mix(float3(0.015, 0.060, 0.015), float3(0.085, 0.190, 0.035), crown * crown);
    leaf = mix(leaf, float3(0.150, 0.180, 0.030), 0.45 * smoothstep(0.6, 0.9, vnoise(w * 0.07 + 20.0)));
    g = mix(g, leaf * (0.70 + 0.6 * vnoise(w * 2.6)), smoothstep(0.10, 0.45, wood));
    float sh = vShade(q + n * 0.15, sun);
    c = g * (float3(0.34, 0.44, 0.58) * (0.55 + 0.45 * n.z) + sunCol * 2.3 * max(dot(n, sun), 0.0) * sh);
  } else {
    tt = t1;
    float3 q = ro + rd * tt;
    float2 w = q.xy;
    float calm = exp(-tt / 260.0);
    float2 flow = float2(t * 1.3, 0.0);
    float2 rip = float2(vnoise(w * 0.9 - flow) - 0.5, vnoise(w * 0.9 + 7.0 - flow * 0.7) - 0.5) * 0.16 * calm
               + float2(vnoise(w * 4.0 - flow * 2.0) - 0.5, vnoise(w * 4.0 + 3.0 - flow * 2.0) - 0.5) * 0.07 * calm * calm;
    float3 n = normalize(float3(rip, 1.0));
    float3 rf = reflect(rd, n);
    rf.z = abs(rf.z);
    float fres = 0.06 + 0.94 * pow(1.0 - max(dot(-rd, n), 0.0), 4.0);
    float sh = vShade(q, sun);
    float3 deep = float3(0.07, 0.19, 0.27) * (0.45 + 0.55 * sh);
    float3 sky = vSky(rf, sun, t);
    sky = mix(sky * float3(0.45, 0.55, 0.60), sky, 0.25 + 0.75 * sh);
    c = mix(deep, sky, fres) + sunCol * 1.5 * sh * pow(max(dot(rf, sun), 0.0), 260.0);
    float bed = vLand(w);                                         // the sand shows through the shallow water at the banks
    c = mix(c, float3(0.70, 0.66, 0.50) * (0.5 + 0.5 * sh), 0.55 * smoothstep(-0.25, 0.45, bed));
    c += float3(1.0) * 0.35 * smoothstep(0.30, 0.45, bed) * calm * (0.5 + 0.5 * vnoise(w * 3.0 + flow));
  }
  c = 1.0 - exp(-c * 1.25);
  float sd = max(dot(rd, sun), 0.0);
  float3 haze = float3(0.66, 0.76, 0.84) + float3(0.30, 0.16, 0.02) * pow(sd, 4.0);
  return mix(c, haze, 0.93 * (1.0 - exp(-max(tt - 60.0, 0.0) / 1100.0)));
}