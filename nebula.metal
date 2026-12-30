// @id nebula
// @level 3
// @name.en Nebula
// @name.ru Туманность
// @clock corner
static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float t = u.time * 0.010;
  float2 q = p * 0.75 + float2(t, t * 0.35);
  float2 w = float2(fbm(q * 1.3 + float2(0.0, t * 1.7)), fbm(q * 1.3 + float2(5.2, -t * 1.3)));
  float n = fbm(q + 1.9 * w);
  float n2 = fbm(q * 2.1 - 1.3 * w + 7.0);
  float ripple = 0.5 + 0.5 * sin(18.0 * n + u.time * 0.25);
  float3 c = float3(0.004, 0.005, 0.014);
  c += float3(0.60, 0.10, 0.42) * pow(n, 4.6) * 3.2;
  c += float3(0.06, 0.30, 0.80) * pow(n2, 5.0) * 3.0;
  c += float3(1.00, 0.55, 0.22) * pow(max(n * n2 * 2.4 - 0.42, 0.0), 2.0) * 3.0;
  c *= 0.92 + 0.08 * ripple;
  float dust = fbm(q * 3.1 + w * 2.0);
  c *= 1.0 - 0.55 * smoothstep(0.50, 0.72, dust) * smoothstep(0.3, 0.6, n);
  for (int i = 0; i < 4; i++) {
    float fi = float(i);
    float2 g = p * (38.0 + 46.0 * fi) + float2(t * 6.0 * (fi + 1.0), fi * 13.0);
    float2 id = floor(g), f = fract(g) - 0.5;
    float h = hash21(id + fi * 7.1);
    float2 o = (hash22(id + 3.3) - 0.5) * 0.7;
    float d = length(f - o);
    float tw = 0.65 + 0.35 * sin(u.time * (0.8 + 2.4 * h) + h * 40.0);
    float core = smoothstep(0.045 * h + 0.01, 0.0, d) * step(0.90 - 0.02 * fi, h);
    float halo = 0.004 / (d * d + 0.004) * step(0.975, h);
    float3 tint = mix(float3(0.75, 0.85, 1.0), float3(1.0, 0.85, 0.7), hash21(id + 9.1));
    c += tint * (core * 1.4 + halo * 0.25) * tw * (1.15 - min(n * 1.4, 1.0));
  }
  return c;
}