// @id warp
// @level 2
// @name.en Warp
// @name.ru Варп
// @clock corner
static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float t = u.time;
  float r = length(p) + 1e-4;
  float a = atan2(p.y, p.x);
  float z = 0.55 / r;
  float2 tv = float2(a * 1.9099, z + t * 0.9);
  float gas = fbm(float2(cos(a), sin(a)) * (1.4 + 0.3 * sin(tv.y * 0.3)) + float2(tv.y * 0.45, -tv.y * 0.30));
  float rings = 0.5 + 0.5 * sin(tv.y * 5.0);
  float3 base = pal(tv.y * 0.035 + gas * 0.6, float3(0.50, 0.45, 0.55), float3(0.45, 0.40, 0.45), float3(1.0, 1.0, 1.0), float3(0.60, 0.25, 0.05));
  float3 c = base * base * (0.03 + 0.9 * pow(gas, 3.0)) * (0.55 + 0.45 * rings) * smoothstep(0.0, 0.7, r);
  float2 dir = p / r;
  for (int i = 0; i < 14; i++) {
    float fi = float(i);
    float depth = fract(fi / 14.0 + t * 0.22);
    float sc = mix(26.0, 0.9, depth);
    float2 g = p * sc + fi * float2(13.1, 7.7);
    float2 id = floor(g);
    float h = hash21(id + fi);
    float2 dv = fract(g) - 0.5 - (hash22(id + 5.0) - 0.5) * 0.6;
    float along = dot(dv, dir), across = dot(dv, float2(-dir.y, dir.x));
    float len = 0.02 + 0.40 * depth * depth;
    float d = length(float2(max(abs(along) - len, 0.0), across));
    c += mix(float3(0.7, 0.85, 1.0), float3(1.0, 0.9, 0.8), h) * smoothstep(0.022, 0.0, d) * step(0.80, h) * depth * depth * 1.5;
  }
  c += float3(0.9, 0.95, 1.0) * 0.006 / (r * r + 0.01);
  return c;
}