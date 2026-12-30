// @id flow
// @level 2
// @name.en Flow
// @name.ru Потоки
// @clock corner
static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float t = u.time * 0.12;
  float3 c = mix(float3(0.004, 0.008, 0.020), float3(0.016, 0.006, 0.026), uv.y);
  for (int i = 0; i < 9; i++) {
    float fi = float(i);
    float ph = fi * 1.71;
    float y = p.y * 1.25 - (fi - 4.0) * 0.20
            + 0.34 * sin(p.x * 1.15 + t * (1.0 + 0.13 * fi) + ph)
            + 0.30 * (fbm3(float2(p.x * 0.75 + t * 0.6 + ph, fi * 3.1 + t * 0.15)) - 0.5)
            + 0.07 * sin(p.x * 4.3 - t * 2.3 + ph * 2.0);
    float d = abs(y);
    float pulse = 0.55 + 0.45 * sin(p.x * 2.2 - t * 5.0 + ph);
    float3 col = pal(fi / 9.0 + t * 0.12, float3(0.50, 0.50, 0.55), float3(0.45, 0.45, 0.45), float3(1.0, 1.0, 1.0), float3(0.05, 0.40, 0.70));
    c += col * (0.0045 / (d + 0.0045)) * (0.35 + 0.65 * pulse);
    c += col * 0.10 * exp(-d * 9.0);
    float2 g = float2(p.x * 7.0 - t * (6.0 + fi), y * 60.0);
    float sp = hash21(float2(floor(g.x), fi));
    c += float3(1.0) * step(0.86, sp) * smoothstep(0.5, 0.0, abs(fract(g.x) - 0.5) * 2.0) * smoothstep(0.9, 0.0, abs(g.y)) * 0.55;
  }
  return c;
}