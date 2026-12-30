// @id living_ocean
// @level 2
// @name.en Living Ocean
// @name.ru Живой океан
// @clock corner
static float3 skyAt(float2 p, float2 sun, float hz, float t) {
  float h = max(p.y - hz, 0.0);
  float3 c = mix(float3(1.00, 0.52, 0.16), float3(0.62, 0.22, 0.30), smoothstep(0.0, 0.42, h));
  c = mix(c, float3(0.06, 0.07, 0.22), smoothstep(0.28, 1.15, h));
  float d = length(p - sun);
  c += float3(1.0, 0.70, 0.35) * (0.05 / (d * d + 0.03)) * 0.30;
  float cl = fbm(float2(p.x * 1.1 + t * 0.008, h * 6.0 + 3.0));
  cl = smoothstep(0.50, 0.80, cl) * smoothstep(0.03, 0.22, h) * smoothstep(0.95, 0.35, h);
  float3 lit = mix(float3(0.30, 0.16, 0.30), float3(1.0, 0.55, 0.30), smoothstep(0.9, 0.0, d));
  c = mix(c, lit, cl * 0.62);
  return c;
}
static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float t = u.time;
  float cyc = fract(t / 180.0);
  float hz = -0.10;
  float2 sun = float2(-0.55 + 1.1 * cyc, hz + 0.07 + 0.30 * sin(cyc * 3.14159));
  float px = 2.0 / u.size.y;
  float3 c;
  if (p.y > hz) {
    c = skyAt(p, sun, hz, t);
    float d = length(p - sun);
    c = mix(c, float3(1.0, 0.93, 0.74), smoothstep(0.082 + px, 0.082 - px, d));
    for (int i = 0; i < 4; i++) {
      float fi = float(i);
      float2 g = float2(fract(t * 0.016 * (1.0 + 0.27 * fi) + 0.31 * fi) * 4.8 - 2.4, 0.38 + 0.11 * fi + 0.03 * sin(t * 0.6 + fi * 2.0));
      float s = 0.030 - 0.004 * fi;
      float2 q = (p - g) / s;
      float flap = 0.30 + 0.30 * sin(t * 5.5 + fi * 2.1);
      float dd = min(sdSeg(q, float2(0.0, 0.0), float2(-1.0, flap)), sdSeg(q, float2(0.0, 0.0), float2(1.0, flap)));
      c = mix(c, float3(0.06, 0.04, 0.09), smoothstep(0.13, 0.06, dd) * 0.9);
    }
  } else {
    float depth = hz - p.y;
    float persp = 1.0 / (depth + 0.035);
    float2 w = float2(p.x * persp * 0.22, persp * 0.55);
    float rip = fbm3(float2(w.x * 2.2 + t * 0.05, w.y * 1.6 - t * 0.55));
    float fine = vnoise(float2(w.x * 7.0 + t * 0.35, w.y * 6.0 - t * 1.3));
    float2 mir = float2(p.x + (rip - 0.5) * 0.10 * (0.3 + depth * 2.0), hz + depth * 0.9);
    float3 refl = skyAt(mir, sun, hz, t);
    float3 teal = mix(float3(0.03, 0.20, 0.24), float3(0.008, 0.05, 0.10), smoothstep(0.0, 0.85, depth));
    c = mix(teal, refl, 0.38 * exp(-depth * 2.2));
    float sx = abs(p.x - sun.x + (rip - 0.5) * 0.30 * (depth * 3.0 + 0.05));
    float path = smoothstep(0.07 + depth * 0.42, 0.0, sx);
    float glint = smoothstep(0.50, 0.95, fine * 0.75 + rip * 0.45);
    c += float3(1.0, 0.52, 0.12) * path * (0.20 + 1.9 * glint);
    c += float3(0.55, 0.75, 0.85) * 0.07 * glint * smoothstep(0.0, 0.3, depth);
  }
  for (int i = 0; i < 3; i++) {
    float fi = float(i);
    float s = 0.085 - 0.022 * fi;
    float2 b = float2(fract(t * 0.0035 * (1.0 + 0.6 * fi) + 0.18 + 0.37 * fi) * 5.0 - 2.5, hz - 0.012 - 0.028 * (2.0 - fi) + 0.004 * sin(t * 0.9 + fi));
    float2 q = (p - b) / s;
    float sailA = min(min(q.x - 0.05, q.y - 0.03), (1.30 - 2.2 * q.x - q.y) * 0.41);
    float sailB = min(min(-q.x - 0.05, q.y - 0.03), (1.00 + 2.6 * q.x - q.y) * 0.36);
    float hull = min(min(-q.y, q.y + 0.17), 0.42 + 0.9 * (q.y + 0.17) - abs(q.x));
    float e = 1.5 * px / s;
    float m = smoothstep(-e, e, max(max(sailA, sailB), hull));
    float3 sail = mix(float3(0.10, 0.05, 0.10), float3(0.95, 0.80, 0.65), step(0.0, max(sailA, sailB)) * 0.75);
    c = mix(c, sail, m);
  }
  return c;
}