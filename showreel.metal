// @id showreel
// @level 2
// @name.en Showreel
// @name.ru Демо-ролик
// @clock corner
constant float3 CUBE[8] = { float3(-1, -1, -1), float3(1, -1, -1), float3(1, 1, -1), float3(-1, 1, -1), float3(-1, -1, 1), float3(1, -1, 1), float3(1, 1, 1), float3(-1, 1, 1) };
constant int EDGE[24] = { 0, 1, 1, 2, 2, 3, 3, 0, 4, 5, 5, 6, 6, 7, 7, 4, 0, 4, 1, 5, 2, 6, 3, 7 };
static float3 hue(float h, float s, float v) {
  float3 k = clamp(abs(fract(h + float3(0.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
  return v * mix(float3(1.0), k, s);
}
static float ease(float x) { x = clamp(x, 0.0, 1.0); return x * x * (3.0 - 2.0 * x); }
// A corner of the cube, turned and thrown on the screen: xy where, z how far.
static float3 corner(float3 v, float a, float b, float size) {
  float x1 = v.x * cos(a) - v.z * sin(a), z1 = v.x * sin(a) + v.z * cos(a);
  float y1 = v.y * cos(b) - z1 * sin(b), z2 = v.y * sin(b) + z1 * cos(b);
  float zz = z2 + 3.6;
  return float3(float2(x1, y1) * size / zz, zz);
}
// A title with its shadow.
static float3 title(float3 c, texture2d<float> font, int row, float2 q, float3 ink, float a) {
  c = mix(c, c * 0.25, banner(font, row, q, 3.5) * a * 0.9);
  return mix(c, ink, banner(font, row, q, 0.0) * a);
}

static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float fit = min(1.0, u.size.x / u.size.y / 2.0);
  p /= fit;
  float px = 2.0 / (u.size.y * fit);
  float T = fract(u.time / 15.0), time = u.time;
  const float cut[5] = { 0.0, 0.30, 0.58, 0.84, 1.0 };
  int id = T < cut[1] ? 0 : (T < cut[2] ? 1 : (T < cut[3] ? 2 : 3));
  float span = cut[id + 1] - cut[id], lt = (T - cut[id]) / span;
  float fade = ease(min(lt, 1.0 - lt) * span / 0.022);
  float3 c = float3(0.0);
  float r = length(p);
  if (id == 0) {
    // plasma: four waves summed, through the rainbow
    float ph = time * 0.75;
    float v = sin(p.x * 2.16 + ph) + sin(p.y * 3.34 - ph * 1.3) + sin((p.x + p.y) * 1.37 + ph * 0.7) + sin(r * 2.95 - ph * 1.6);
    float w = sin(p.x * 1.1 - p.y * 2.3 + ph * 0.5 + v * 0.8);
    c = hue(v * 0.115 + 0.04 * w + time * 0.05, 0.82, 1.0) * (0.80 + 0.20 * sin(v * 2.6 + w));
    c += float3(1.0) * 0.10 * pow(max(sin(v * 1.7 + ph), 0.0), 8.0);
    float drop = ease(lt * 3.0);
    c = title(c, font, 5, (p - float2(0.0, 1.35 - drop * 1.22)) / 0.50, float3(1.0), 1.0);
    c = title(c, font, 7, (p - float2(0.0, -0.22)) / 0.17, float3(0.85, 0.90, 1.00), ease((lt - 0.5) * 2.0));
  } else if (id == 1) {
    // tunnel: rings of fire coming at us, a chequer turning on its wall, the far end dark
    float ang = atan2(p.y, p.x) / 6.28318 + 0.5;
    float deep = 0.55 / max(r, 0.004) + time * 1.5;
    float a8 = ang * 8.0 + time * 0.35 + 0.35 * sin(deep * 0.6);
    float soft = clamp(0.05 / max(r, 0.02), 0.03, 1.0);
    float chk = smoothstep(-soft, soft, sin(a8 * 3.14159) * sin(deep * 3.14159));
    float f = abs(fract(deep * 0.21 + time * 0.08) * 2.0 - 1.0);
    float3 fire = clamp(float3(f * 3.0, f * 3.0 - 1.0, f * 3.0 - 2.0), 0.0, 1.0);
    c = fire * mix(0.42, 1.0, chk) * smoothstep(0.0, 0.42, r) * (0.85 + 0.25 * r);
    c += float3(1.00, 0.45, 0.10) * 0.10 * exp(-r * 2.5);
    c = title(c, font, 8, (p - float2(-1.30, -0.74)) / 0.26, float3(1.00, 0.80, 0.48), 1.0);
  } else if (id == 2) {
    // a wire cube and a smaller one inside it, turning on two axes over drifting stars
    for (int k = 0; k < 2; k++) {
      float fk = float(k);
      float2 g = (p + float2(time * (0.03 + 0.05 * fk), 0.0)) * (13.0 + 9.0 * fk), gi = floor(g);
      float hs = hash21(gi + fk * 31.0);
      c += float3(0.60, 0.68, 0.90) * step(0.90, hs) * smoothstep(0.09, 0.0, length(fract(g) - 0.5 - (hash22(gi) - 0.5) * 0.6)) * (0.5 + 0.5 * sin(time * 2.0 + hs * 50.0));
    }
    float size = 2.05 + 0.20 * sin(time * 1.6);
    for (int k = 0; k < 2; k++) {
      float sc = k == 0 ? 1.0 : 0.46;
      float a = time * (k == 0 ? 1.1 : -1.7), b = time * (k == 0 ? 0.8 : 1.2);
      for (int e = 0; e < 12; e++) {
        float3 v0 = corner(CUBE[EDGE[e * 2]] * sc, a, b, size), v1 = corner(CUBE[EDGE[e * 2 + 1]] * sc, a, b, size);
        float d = sdSeg(p, v0.xy, v1.xy);
        if (d > 0.20) continue;
        float nearer = 1.25 - 0.22 * (v0.z + v1.z) * 0.5 + 0.2;
        float3 lc = hue(float(e) * 0.078 + time * 0.25 + 0.5 * float(k), 0.80, 1.0);
        c += lc * nearer * (smoothstep(0.0075 + px, 0.0075 - px, d) + 0.38 * exp(-d * d / 0.0006) + 0.10 * exp(-d / 0.05));
      }
      for (int n = 0; n < 8; n++) {
        float3 v = corner(CUBE[n] * sc, a, b, size);
        float2 d = p - v.xy;
        c += float3(1.00, 0.94, 0.70) * (0.9 * exp(-dot(d, d) / 0.00035) + 0.25 * exp(-dot(d, d) / 0.006)) * (k == 0 ? 1.0 : 0.6);
      }
    }
    c = title(c, font, 9, (p - float2(-1.30, 0.80)) / 0.17, float3(0.78, 0.90, 1.00), 1.0);
    c = title(c, font, 6, (p - float2(3.6 - ease(lt * 2.0) * 3.05, -0.60)) / 0.22, float3(1.00, 0.90, 0.35), 1.0);
  } else {
    // the end: rays drawing in to the middle, and the name
    float left = 1.0 - lt;
    float ang = atan2(p.y, p.x) / 6.28318 * 24.0 - T * 6.0;
    float off = abs(fract(ang) - 0.5) / 24.0 * 6.28318 * r;                 // how far from the nearest ray, across it
    float along = smoothstep(0.30, 0.34, r) * smoothstep(0.34 + left * 2.4, 0.30 + left * 2.4, r);
    float3 rc = hue(floor(ang) / 24.0 + T * 4.0, 0.82, 1.0);
    c = rc * along * (smoothstep(0.006 + px, 0.006 - px, off) + 0.30 * exp(-off * off / 0.0008));
    float a = ease(lt * 2.0);
    c = mix(c, float3(0.0), 0.75 * a * smoothstep(1.5, 0.3, abs(p.x)) * smoothstep(0.42, 0.18, abs(p.y + 0.02)));
    c = title(c, font, 6, (p - float2(0.0, 0.07)) / 0.34, float3(1.00, 0.92, 0.47), a);
    c = title(c, font, 7, (p - float2(0.0, -0.17)) / 0.13, float3(0.78, 0.82, 0.90), a);
  }
  return c * fade;
}