// @id reaction
// @level 3
// @name.en Reaction
// @name.ru Реакция
// @clock none
// The seen chemical at a point, smoothed over its neighbours so that no cell of the field shows.
static float chem(texture2d<float> font, float2 s) {
  const float2 e = float2(0.5 / 384.0, 0.5 / 192.0);
  return 0.25 * (field(font, s + e) + field(font, s - e) + field(font, s + float2(e.x, -e.y)) + field(font, s + float2(-e.x, e.y)));
}
static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float fit = min(1.0, u.size.x / u.size.y / 2.0);
  p /= fit;
  float2 s = float2((p.x + 2.0) / 4.0, (1.0 - p.y) / 2.0);
  if (s.x < 0.0 || s.x > 1.0 || s.y < 0.0 || s.y > 1.0) return float3(0.0);
  const float2 e = float2(1.0 / 384.0, 1.0 / 192.0);
  float v = chem(font, s);
  float dx = chem(font, s + float2(e.x, 0.0)) - chem(font, s - float2(e.x, 0.0));
  float dy = chem(font, s - float2(0.0, e.y)) - chem(font, s + float2(0.0, e.y));
  // the colours, from the ground through the chemical's body to its edge; they drift with the clock, without a seam
  float t = fmod(floor(u.minute) * 60.0 + u.second, 240.0);
  float a = 0.5 + 0.5 * sin(t * 6.28318 / 80.0), b = 0.5 + 0.5 * sin(t * 6.28318 / 120.0 + 1.0);
  float3 c0 = float3(4.0 + 10.0 * a, 6.0 + 8.0 * b, 18.0 + 20.0 * a) / 255.0;
  float3 c1 = float3(20.0 + 60.0 * b, 40.0 + 80.0 * a, 120.0 + 100.0 * b) / 255.0;
  float3 c2 = float3(200.0 * a + 30.0, 90.0 + 60.0 * b, 220.0 - 120.0 * a) / 255.0;
  float3 c3 = float3(255.0 - 40.0 * b, 170.0 + 60.0 * a, 80.0 + 60.0 * b) / 255.0;
  float3 c4 = float3(1.00, 0.96, 0.86);
  float i = v * 127.5;
  float3 c = mix(c0, c1, smoothstep(0.0, 30.0, i));
  c = mix(c, c2, smoothstep(30.0, 60.0, i));
  c = mix(c, c3, smoothstep(60.0, 95.0, i));
  c = mix(c, c4, smoothstep(95.0, 140.0, i));
  // light on it: the chemical stands a little proud of the ground, and shines
  float3 n = normalize(float3(-dx * 7.0, -dy * 7.0, 1.0));
  const float3 L = normalize(float3(-0.45, 0.55, 0.70));
  float lit = max(dot(n, L), 0.0);
  float shine = pow(max(dot(reflect(-L, n), float3(0.0, 0.0, 1.0)), 0.0), 48.0);
  c = c * (0.50 + 0.75 * lit) + float3(1.0, 0.98, 0.95) * shine * 0.55 * smoothstep(0.10, 0.35, v);
  c += c1 * 0.35 * smoothstep(0.02, 0.10, length(float2(dx, dy))) * (1.0 - smoothstep(0.15, 0.5, v));        // a rim of light round every shape
  return c * (1.0 - 0.25 * dot(p * float2(0.35, 0.6), p * float2(0.35, 0.6)));
}