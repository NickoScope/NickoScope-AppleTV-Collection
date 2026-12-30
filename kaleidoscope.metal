// @id kaleidoscope
// @level 3
// @name.en Kaleidoscope
// @name.ru Калейдоскоп
// @clock corner
static float3 mood(float n, float m) {
  float3 d = float3(0.0, 0.33, 0.67) + float3(0.13, 0.41, 0.77) * m;
  return pal(n, float3(0.52, 0.48, 0.50), float3(0.48, 0.46, 0.50), float3(1.0, 1.0, 0.9), d);
}
static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float t = u.time * 0.045;
  float stage = u.time / 40.0;
  float m0 = floor(stage), k = smoothstep(0.925, 1.0, fract(stage));
  float r = length(p);
  float a = atan2(p.y, p.x) + t * 0.35;
  float seg = 6.28318 / 8.0;
  a = abs(a - seg * floor(a / seg) - seg * 0.5);
  float2 q = r * float2(cos(a), sin(a));
  q = q * 1.35 + float2(t * 1.1, sin(t * 0.7) * 0.6);
  float2 wv = float2(fbm(q * 1.6 + t), fbm(q * 1.6 - t + 4.0));
  float n = fbm(q * 2.2 + 2.2 * wv);
  float facets = abs(sin(n * 22.0 + r * 3.0 - u.time * 0.2));
  float3 c0 = mood(n * 1.9 + r * 0.35 - t, m0);
  float3 c1 = mood(n * 1.9 + r * 0.35 - t, m0 + 1.0);
  float3 c = mix(c0, c1, k);
  c = c * c * (0.55 + 0.85 * pow(n, 1.2));
  c += float3(1.0) * pow(1.0 - facets, 24.0) * 0.35;
  c *= 0.25 + 0.75 * smoothstep(0.0, 0.5, facets);
  c *= smoothstep(1.9, 0.55, r);
  return c;
}