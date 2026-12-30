// @id waterfront_dusk
// @level 2
// @name.en Waterfront at Dusk
// @name.ru Набережная в сумерках
// @clock corner
static float3 city(float2 p, U u, float hz) {
  float t = u.time;
  float h = max(p.y - hz, 0.0);
  float3 c = mix(float3(1.00, 0.48, 0.20), float3(0.45, 0.16, 0.42), smoothstep(0.0, 0.40, h));
  c = mix(c, float3(0.035, 0.035, 0.13), smoothstep(0.25, 1.1, h));
  float2 g = p * 60.0;
  float2 id = floor(g);
  float hs = hash21(id);
  float sd = length(fract(g) - 0.5 - (hash22(id + 1.7) - 0.5) * 0.6);
  c += float3(0.9, 0.92, 1.0) * smoothstep(0.05, 0.0, sd) * step(0.93, hs) * smoothstep(0.25, 0.8, h) * (0.6 + 0.4 * sin(t * (1.0 + 3.0 * hs) + hs * 30.0));
  float2 m = p - float2(0.95, 0.62);
  float moon = smoothstep(0.070, 0.066, length(m)) * smoothstep(0.058, 0.064, length(m - float2(0.028, 0.014)));
  c += float3(1.0, 0.95, 0.80) * moon;
  c += float3(0.9, 0.8, 0.6) * 0.004 / (dot(m, m) + 0.01);
  for (int layer = 0; layer < 3; layer++) {
    float fl = float(layer);
    float wdt = 0.115 - 0.022 * fl;
    float x = p.x + fl * 0.37;
    float bi = floor(x / wdt);
    float bx = fract(x / wdt);
    float r = hash21(float2(bi, fl * 5.0 + 2.0));
    float bh = (0.10 + 0.42 * r * r + 0.10 * hash21(float2(bi * 0.31, fl))) * (0.55 + 0.25 * fl);
    float roof = hz + bh - step(0.75, r) * smoothstep(0.42, 0.5, abs(bx - 0.5)) * 0.03;
    float inside = step(p.y, roof) * step(0.035, bx) * step(bx, 0.965);
    if (inside > 0.5) {
      float3 wall = mix(float3(0.10, 0.07, 0.16), float3(0.025, 0.02, 0.05), fl * 0.5);
      float2 wv = float2(bx * (5.0 + floor(r * 4.0)), (p.y - hz) / 0.026);
      float2 wi = floor(wv), wf = fract(wv);
      float on = step(0.52, hash21(wi + float2(bi * 3.1, fl * 11.0)));
      float flick = step(0.985, hash21(wi + floor(t * 0.15) + bi));
      float win = smoothstep(0.18, 0.26, wf.x) * smoothstep(0.82, 0.74, wf.x) * smoothstep(0.22, 0.32, wf.y) * smoothstep(0.80, 0.70, wf.y);
      float3 lamp = mix(float3(1.0, 0.72, 0.32), float3(0.75, 0.88, 1.0), step(0.8, hash21(wi * 1.7 + bi)));
      c = wall + lamp * win * on * (1.0 - flick) * (1.0 - 0.3 * fl) * step(p.y, roof - 0.012);
    }
  }
  float2 n1 = (p - float2(-0.62, hz + 0.20)) / float2(0.085, 0.022);
  float2 n2 = (p - float2(0.42, hz + 0.13)) / float2(0.070, 0.020);
  float b1 = abs(max(abs(n1.x), abs(n1.y)) - 1.0) * 0.022;
  float b2 = abs(max(abs(n2.x), abs(n2.y)) - 1.0) * 0.020;
  float buzz = 0.85 + 0.15 * sin(t * 13.0) * step(0.6, sin(t * 0.7));
  c += float3(1.0, 0.15, 0.55) * (0.00006 / (b1 * b1 + 0.00003)) * 0.8 * buzz;
  c += float3(0.15, 0.85, 1.0) * (0.00006 / (b2 * b2 + 0.00003)) * 0.8;
  return c;
}
static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float t = u.time;
  float hz = -0.22;
  if (p.y > hz) return city(p, u, hz);
  float depth = hz - p.y;
  float persp = 1.0 / (depth + 0.04);
  float rip = fbm3(float2(p.x * persp * 0.5 + t * 0.04, persp * 0.9 - t * 0.35));
  float fine = vnoise(float2(p.x * persp * 2.2, persp * 3.0 - t * 0.9));
  float2 mir = float2(p.x + (rip - 0.5) * 0.06 * (1.0 + depth * 5.0), hz + depth * 1.15 + (fine - 0.5) * 0.02 * depth * 6.0);
  float3 c = city(mir, u, hz) * (0.50 * exp(-depth * 1.3) + 0.10);
  c = mix(c, float3(0.01, 0.012, 0.035), smoothstep(0.1, 0.95, depth) * 0.6);
  c += float3(0.9, 0.6, 0.5) * 0.05 * smoothstep(0.80, 0.98, fine) * exp(-depth * 2.0);
  return c;
}