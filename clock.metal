// @id clock
// @level 3
// @name.en Clock
// @name.ru Часы
// @clock none
static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float t = u.time * 0.05;
  float day = u.hour / 24.0;
  float3 c = float3(0.008, 0.010, 0.022);
  for (int i = 0; i < 5; i++) {
    float fi = float(i);
    float2 o = float2(1.55 * sin(t * (0.9 + 0.23 * fi) + fi * 2.1), 0.75 * cos(t * (0.7 + 0.19 * fi) + fi * 1.3));
    float d = length((p - o) * float2(0.75, 1.0));
    float3 col = pal(day + fi * 0.17 + t * 0.05, float3(0.45, 0.40, 0.50), float3(0.45, 0.40, 0.45), float3(1.0, 1.0, 1.0), float3(0.55, 0.25, 0.05));
    c += col * col * exp(-d * d * 1.6) * 0.42;
  }
  c *= 0.75 + 0.25 * fbm3(p * 1.5 + t);
  float s = 0.60;
  float2 q = p / s + float2(0.0, -0.10);
  float colon = 0.55 + 0.45 * cos(u.second * 6.28318);
  float d = sdClock(q, u.hour, u.minute, colon) * s;
  float px = 2.0 / u.size.y;
  float w = 0.022;
  c = mix(c, c * 0.35, smoothstep(0.16, 0.0, d) * 0.55);                 // the digits stand in their own shade
  c += float3(1.0, 0.98, 0.95) * smoothstep(w + px, w - px, d);
  c += float3(0.9, 0.9, 1.0) * 0.0009 / (d * d + 0.0012);
  float2 b = p - float2(0.0, -0.62);                                      // the minute, filling
  float track = max(abs(b.x) - 1.15, 0.0);
  float line = length(float2(track, b.y));
  c += float3(1.0) * 0.10 * smoothstep(0.006 + px, 0.006 - px, line);
  float done = -1.15 + 2.30 * u.second / 60.0;
  float fill = length(float2(max(abs(b.x - (done - 1.15) * 0.5) - (done + 1.15) * 0.5, 0.0), b.y));
  c += float3(1.0, 0.97, 0.9) * 0.85 * smoothstep(0.006 + px, 0.006 - px, fill);
  c += float3(1.0, 0.9, 0.8) * 0.0005 / (dot(b - float2(done, 0.0), b - float2(done, 0.0)) + 0.0004);
  float2 tq = (p - float2(0.0, 0.66)) / 0.115;                             // the day and the date, above
  c = mix(c, c * 0.55, text(font, u, 2, tq, 3.5) * 0.9);
  c += float3(1.0, 0.98, 0.95) * text(font, u, 2, tq, 0.0) * 0.80;
  return c;
}