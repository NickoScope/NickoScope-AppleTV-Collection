// @id aurora
// @level 3
// @name.en Aurora
// @name.ru Северное сияние
// @clock corner
static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float t = u.time;
  float3 c = mix(float3(0.006, 0.014, 0.040), float3(0.001, 0.003, 0.012), smoothstep(-0.3, 1.0, p.y));
  for (int i = 0; i < 3; i++) {
    float fi = float(i);
    float2 g = p * (30.0 + 34.0 * fi) + fi * 9.0;
    float2 id = floor(g);
    float h = hash21(id + fi);
    float d = length(fract(g) - 0.5 - (hash22(id + 4.0) - 0.5) * 0.7);
    c += float3(0.85, 0.9, 1.0) * smoothstep(0.05 * h + 0.012, 0.0, d) * step(0.90, h) * (0.6 + 0.4 * sin(t * (0.8 + 2.0 * h) + h * 30.0));
  }
  float3 glow = float3(0.0);
  for (int i = 0; i < 4; i++) {
    float fi = float(i);
    float x = p.x * (0.75 + 0.10 * fi) + fi * 0.9;
    float bend = fbm3(float2(x * 0.9 + t * 0.020 * (1.0 + 0.3 * fi), fi * 4.0 + t * 0.012));
    float base = -0.30 + 0.16 * fi + (bend - 0.5) * 1.0;
    float h = p.y - base;
    float rays = 0.45 + 0.55 * vnoise(float2(x * 16.0 + bend * 8.0, t * 0.35 + fi * 3.0));
    float fine = 0.7 + 0.3 * vnoise(float2(x * 60.0 + bend * 20.0, t * 0.6));
    float body = smoothstep(0.0, 0.035, h) * exp(-h * (2.0 + 0.5 * fi)) * rays * fine;
    float3 col = mix(float3(0.10, 1.00, 0.45), float3(0.60, 0.20, 0.95), smoothstep(0.05, 0.85, h * 1.2 + 0.15 * sin(fi + t * 0.07)));
    glow += col * body * (0.62 - 0.09 * fi) * (0.65 + 0.35 * sin(t * 0.13 + fi * 2.0 + x * 0.6));
  }
  c += glow;
  float ridge = -0.58 + 0.34 * fbm3(float2(p.x * 1.2 + 3.0, 1.0)) + 0.05 * vnoise(float2(p.x * 11.0, 2.0)) + 0.012 * vnoise(float2(p.x * 60.0, 5.0));
  float px = 2.0 / u.size.y;
  float m = smoothstep(ridge + px, ridge - px, p.y);
  float snow = smoothstep(0.0, 0.25, ridge - p.y) * (0.5 + 0.5 * fbm3(p * float2(5.0, 16.0)));
  float3 land = float3(0.003, 0.006, 0.010) + (float3(0.010, 0.022, 0.026) + glow * 0.05) * snow;
  c = mix(c, land, m);
  return c;
}