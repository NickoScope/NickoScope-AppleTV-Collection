// @id solids
// @level 3
// @name.en Solids
// @name.ru Многогранники
// @clock corner
static float3 spin(float3 v, float a, float b) {
  float ca = cos(a), sa = sin(a), cb = cos(b), sb = sin(b);
  v = float3(ca * v.x + sa * v.z, v.y, -sa * v.x + ca * v.z);
  return float3(v.x, cb * v.y - sb * v.z, sb * v.y + cb * v.z);
}
static float2 proj(float3 v) { return v.xy * (2.6 / (4.2 + v.z)); }
static float edgesOf(float2 p, int kind, float a, float b, float size) {
  float d = 1e3;
  if (kind == 0) {
    const float3 v[4] = {float3(1, 1, 1), float3(1, -1, -1), float3(-1, 1, -1), float3(-1, -1, 1)};
    for (int i = 0; i < 4; i++) for (int j = i + 1; j < 4; j++)
      d = min(d, sdSeg(p, proj(spin(v[i] * size * 0.78, a, b)), proj(spin(v[j] * size * 0.78, a, b))));
  } else if (kind == 1) {
    for (int i = 0; i < 8; i++) for (int j = i + 1; j < 8; j++) {
      int x = i ^ j;
      if (x == 1 || x == 2 || x == 4) {
        float3 vi = float3((i & 1) ? 1.0 : -1.0, (i & 2) ? 1.0 : -1.0, (i & 4) ? 1.0 : -1.0) * size * 0.72;
        float3 vj = float3((j & 1) ? 1.0 : -1.0, (j & 2) ? 1.0 : -1.0, (j & 4) ? 1.0 : -1.0) * size * 0.72;
        d = min(d, sdSeg(p, proj(spin(vi, a, b)), proj(spin(vj, a, b))));
      }
    }
  } else if (kind == 2) {
    const float3 v[6] = {float3(1, 0, 0), float3(-1, 0, 0), float3(0, 1, 0), float3(0, -1, 0), float3(0, 0, 1), float3(0, 0, -1)};
    for (int i = 0; i < 6; i++) for (int j = i + 1; j < 6; j++)
      if (dot(v[i], v[j]) > -0.5) d = min(d, sdSeg(p, proj(spin(v[i] * size * 1.25, a, b)), proj(spin(v[j] * size * 1.25, a, b))));
  } else {
    const float g = 1.618034;
    const float3 v[12] = {float3(-1, g, 0), float3(1, g, 0), float3(-1, -g, 0), float3(1, -g, 0), float3(0, -1, g), float3(0, 1, g),
                          float3(0, -1, -g), float3(0, 1, -g), float3(g, 0, -1), float3(g, 0, 1), float3(-g, 0, -1), float3(-g, 0, 1)};
    for (int i = 0; i < 12; i++) for (int j = i + 1; j < 12; j++)
      if (distance(v[i], v[j]) < 2.1) d = min(d, sdSeg(p, proj(spin(v[i] * size * 0.66, a, b)), proj(spin(v[j] * size * 0.66, a, b))));
  }
  return d;
}
static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float t = u.time;
  float3 c = mix(float3(0.006, 0.008, 0.022), float3(0.020, 0.012, 0.040), uv.y);
  for (int i = 0; i < 3; i++) {
    float fi = float(i);
    float2 g = p * (26.0 + 30.0 * fi) + float2(t * 0.25 * (fi + 1.0), t * 0.08);
    float2 id = floor(g);
    float h = hash21(id + fi * 3.0);
    float d = length(fract(g) - 0.5 - (hash22(id) - 0.5) * 0.7);
    c += float3(0.8, 0.88, 1.0) * smoothstep(0.05 * h + 0.012, 0.0, d) * step(0.90, h) * (0.6 + 0.4 * sin(t * (1.0 + 2.0 * h) + h * 50.0));
  }
  float stage = t / 20.0;
  int kind = int(fmod(floor(stage), 4.0));
  int next = (kind + 1) % 4;
  float k = smoothstep(0.86, 1.0, fract(stage));
  float a = t * 0.31, b = t * 0.19 + 0.4;
  float d1 = edgesOf(p, kind, a, b, 0.62 * (1.0 - 0.35 * k));
  float d2 = edgesOf(p, next, a, b, 0.62 * (0.65 + 0.35 * k));
  float px = 2.0 / u.size.y;
  float3 colA = pal(floor(stage) * 0.23, float3(0.55), float3(0.45), float3(1.0), float3(0.0, 0.33, 0.67));
  float3 colB = pal((floor(stage) + 1.0) * 0.23, float3(0.55), float3(0.45), float3(1.0), float3(0.0, 0.33, 0.67));
  float w = 0.0045;
  c += colA * (1.0 - k) * (smoothstep(w + px, w - px, d1) + 0.0007 / (d1 * d1 + 0.0004));
  c += colB * k * (smoothstep(w + px, w - px, d2) + 0.0007 / (d2 * d2 + 0.0004));
  return c;
}