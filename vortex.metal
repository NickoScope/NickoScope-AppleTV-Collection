// @id vortex
// @level 3
// @name.en Vortex
// @name.ru Водоворот
// @clock corner
static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float t = u.time;
  float stage = t / 30.0;
  float arms0 = 2.0 + fmod(floor(stage), 4.0), arms1 = 2.0 + fmod(floor(stage) + 1.0, 4.0);
  float k = smoothstep(0.9, 1.0, fract(stage));
  float r = length(p) + 1e-4;
  float a = atan2(p.y, p.x);
  float lr = log(r);
  float sw = a + 2.6 * lr - t * 0.35;
  float s0 = 0.5 + 0.5 * cos(arms0 * sw), s1 = 0.5 + 0.5 * cos(arms1 * sw);
  float arm = mix(pow(s0, 3.0), pow(s1, 3.0), k);
  float2 q = float2(cos(sw), sin(sw)) * (1.2 + 0.5 * lr) + float2(0.0, lr * 1.6 - t * 0.22);
  float gas = fbm(q * 1.7 + fbm3(q * 3.0));
  float fall = exp(-r * 1.55);
  float3 hot = float3(1.0, 0.86, 0.62), mid = float3(0.95, 0.30, 0.55), cold = float3(0.12, 0.25, 0.85);
  float3 col = mix(cold, mid, smoothstep(1.1, 0.35, r));
  col = mix(col, hot, smoothstep(0.42, 0.0, r));
  float3 c = col * arm * (0.35 + 1.25 * gas) * fall * 2.4;
  c += hot * 0.035 / (r * r + 0.012);
  c += cold * 0.10 * gas * exp(-r * 0.9);
  float2 g = rot(p, 2.6 * lr - t * 0.35) * (9.0 + 3.0 * sin(lr)) / (r + 0.25);
  float2 id = floor(g);
  float h = hash21(id);
  float d = length(fract(g) - 0.5 - (hash22(id + 2.0) - 0.5) * 0.6);
  c += float3(1.0, 0.95, 0.9) * smoothstep(0.10, 0.0, d) * step(0.80, h) * fall * 2.2 * (0.4 + arm);
  c *= smoothstep(2.2, 0.9, r);
  return c;
}