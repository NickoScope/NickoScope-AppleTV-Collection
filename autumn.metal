// @id autumn
// @level 3
// @name.en Autumn
// @name.ru Осень
// @clock corner
constant float3 LEAF[8] = { float3(0.88, 0.29, 0.06), float3(0.96, 0.46, 0.07), float3(0.93, 0.62, 0.10), float3(0.75, 0.18, 0.05),
                            float3(0.65, 0.31, 0.07), float3(0.95, 0.74, 0.19), float3(0.50, 0.20, 0.07), float3(0.84, 0.39, 0.08) };
// the lumps a maple's crown is made of: where, and how big, in the crown's own units
constant float3 LUMP[7] = { float3(0.00, 0.00, 0.62), float3(-0.52, -0.10, 0.44), float3(0.50, -0.06, 0.46), float3(-0.28, 0.40, 0.46),
                            float3(0.30, 0.42, 0.44), float3(0.00, 0.70, 0.36), float3(-0.05, -0.38, 0.44) };
constant float2 SUN = float2(1.16, -0.06);

// One leaf, pointed at both ends, seen at the angle a and tumbled by k (1 flat towards us, 0 edge on). Returns 0..1.
static float leaf(float2 d, float size, float a, float k, float soft) {
  float2 r = rot(d, a) / size;
  r.y /= max(k, 0.18);
  float body = length(float2(r.x, r.y * 1.7 + 0.35 * r.x * r.x * sign(r.y))) - 1.0 + 0.55 * abs(r.x) * abs(r.x);
  return smoothstep(soft, -soft, body);
}

// A row of firs standing on the line y = base: 1 inside a tree.
static float firs(float2 p, float base, float cell, float lo, float hi, float seed, float px) {
  float x = p.x / cell, i = floor(x);
  float m = 0.0;
  for (int k = -1; k <= 1; k++) {
    float id = i + float(k);
    float2 h = hash22(float2(id, seed));
    float cx = (id + 0.5 + (h.x - 0.5) * 0.7) * cell;
    float tall = mix(lo, hi, h.y);
    float yy = (p.y - base) / tall;
    if (yy < 0.0 || yy > 1.0) continue;
    float wide = tall * (0.16 + 0.10 * hash21(float2(id, seed + 3.0))) * (1.0 - yy) * (0.72 + 0.28 * fract(yy * 9.0 + h.x)) + tall * 0.012;
    m = max(m, smoothstep(px, -px, abs(p.x - cx) - wide));
  }
  return m;
}

// A maple: the trunk and boughs, then the crown. base is where it stands, s its size; the crown's middle is 2.2 s up.
static float3 maple(float3 c, float2 p, float2 base, float s, float t, float seed, float px) {
  float2 cc = base + float2(0.03 * s, 2.2 * s);
  float2 q = (p - cc) / s;
  if (abs(q.x) > 1.35 || q.y > 1.35 || q.y < -2.4) return c;
  float2 L = normalize(SUN - cc);
  // the trunk, wider at the foot, and four boughs into the crown
  float up = clamp((p.y - base.y) / (2.2 * s), 0.0, 1.0);
  float bend = 0.05 * s * sin(up * 3.0 + seed);
  float trunk = abs(p.x - base.x - bend - 0.03 * s * up) - s * (mix(0.105, 0.035, up) + 0.07 * exp(-up * 14.0));
  trunk = max(trunk, p.y - cc.y);
  float2 fork = base + float2(bend, 1.25 * s);
  float bough = min(min(sdSeg(p, fork, cc + float2(-0.50, 0.05) * s), sdSeg(p, fork, cc + float2(0.48, 0.10) * s)),
                    min(sdSeg(p, fork + float2(0.0, 0.3 * s), cc + float2(-0.25, 0.50) * s), sdSeg(p, fork + float2(0.0, 0.3 * s), cc + float2(0.28, 0.55) * s))) - 0.028 * s;
  float wood = min(trunk, bough);
  float grain = vnoise(float2(p.x * 60.0 / s * 0.3, p.y * 9.0 / s * 0.3 + seed));
  float3 bark = float3(0.060, 0.034, 0.030) * (0.7 + 0.6 * grain);
  bark += float3(0.85, 0.36, 0.12) * 0.45 * smoothstep(0.045 * s, 0.0, -wood) * smoothstep(0.0, 0.06 * s, (p.x - base.x - bend - 0.03 * s * up) * sign(L.x));   // the low sun on its side
  c = mix(c, bark, smoothstep(px, -px, wood));

  // the crown: lumps, a ragged edge, then every leaf its own colour
  float d = 9.0;
  float2 n = float2(0.0, 1.0);
  for (int i = 0; i < 7; i++) {
    float di = length(q - LUMP[i].xy) - LUMP[i].z;
    if (di < d) { d = di; n = (q - LUMP[i].xy) / LUMP[i].z; }
  }
  d += (fbm3(q * 6.0 + seed) - 0.5) * 0.30;
  if (d > 0.14) return c;
  float lit = 0.22 + 0.78 * smoothstep(-0.9, 0.9, dot(n, L) * 0.75 + dot(q, L) * 0.35);
  float rim = smoothstep(-0.22, 0.0, d);                                // the sun is behind: the edge of the crown glows
  float3 deep = float3(0.30, 0.095, 0.025) * (0.45 + 0.9 * fbm3(q * 3.0 + seed)) * (0.35 + 0.85 * lit);
  float inside = smoothstep(0.02, -0.03, d);
  float gap = smoothstep(0.66, 0.80, vnoise(q * 4.5 + seed + 9.0)) * smoothstep(-0.34, -0.05, d);          // sky through the outer boughs
  c = mix(c, deep, inside * (1.0 - gap));
  for (int k = 0; k < 3; k++) {                                         // three layers of leaves, the nearer the bigger
    float fk = float(k);
    float2 g = q * (20.0 - 4.0 * fk) + seed + fk * 7.3;
    float2 id = floor(g);
    float2 h = hash22(id + fk * 13.0);
    float2 f = fract(g) - 0.5 - (h - 0.5) * 0.6;
    float sway = sin(t * 1.9 + h.x * 40.0 + q.x * 3.0);
    float on = leaf(f, 0.58, h.y * 6.28 + 0.25 * sway, 0.60 + 0.40 * h.x, 0.08) * step(0.18, h.y + 0.3 * fk);
    float3 lc = LEAF[int(h.x * 7.99)] * (0.30 + 0.25 * fk + 0.80 * lit + 0.50 * rim * max(L.y + 0.9, 0.0)) * (0.90 + 0.14 * sway);
    float loose = step(0.62, hash21(id + 5.0)) * smoothstep(0.14, 0.02, d);
    c = mix(c, lc, on * max(inside * (1.0 - gap * 0.7), loose));
  }
  return c;
}

static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float fit = min(1.0, u.size.x / u.size.y / 2.0);
  p /= fit;
  float px = 2.0 / (u.size.y * fit);
  float t = u.time, turn = u.second / 60.0 * 6.28318;
  // the dusk: violet above, embers at the horizon
  float sy = clamp((1.0 - p.y) / 1.5, 0.0, 1.0);
  float3 c = mix(float3(0.094, 0.043, 0.133), float3(0.240, 0.090, 0.190), smoothstep(0.0, 0.40, sy));
  c = mix(c, float3(0.510, 0.196, 0.170), smoothstep(0.35, 0.72, sy));
  c = mix(c, float3(0.810, 0.400, 0.170), smoothstep(0.66, 1.0, sy));
  float2 sg = p * 34.0, si = floor(sg);
  float sh = hash21(si);
  c += float3(0.65, 0.50, 0.58) * step(0.965, sh) * smoothstep(0.08, 0.0, length(fract(sg) - 0.5 - (hash22(si + 1.7) - 0.5) * 0.7))
     * smoothstep(0.25, 0.8, p.y) * (0.5 + 0.5 * sin(t * (1.0 + 2.0 * sh) + sh * 40.0));
  float2 sd = p - SUN;
  float sr = length(sd);
  // long thin clouds, lit from below
  float cl = smoothstep(0.56, 0.82, fbm(float2(p.x * 0.9 + t * 0.006, p.y * 6.5 + 3.0))) * smoothstep(-0.25, 0.25, p.y);
  c = mix(c, mix(float3(0.17, 0.07, 0.15), float3(0.95, 0.42, 0.18), smoothstep(0.9, 0.0, p.y) * exp(-sr * 0.9)), cl * 0.50);
  float breathe = 0.90 + 0.10 * sin(turn * 2.0);
  c += float3(1.00, 0.40, 0.14) * (0.50 * exp(-sr * sr / 0.10) + 0.10 * exp(-sr * 1.8)) * breathe;
  c = mix(c, float3(0.95, 0.50, 0.21), smoothstep(0.156 + px, 0.156 - px, sr));
  c = mix(c, float3(1.00, 0.72, 0.32), smoothstep(0.105, 0.060, length(sd - float2(-0.03, 0.03))));

  // far hills, two rows of firs, mist between them; each moves a little, as the panel's do
  float far = 0.09 * sin(turn), mid = 0.06 * sin(turn + 1.8);
  float h1 = -0.20 + 0.10 * fbm3(float2((p.x + far) * 0.9, 1.0)) - 0.03;
  c = mix(c, float3(0.305, 0.153, 0.170) + float3(0.25, 0.10, 0.03) * exp(-abs(p.x - SUN.x) * 1.5), smoothstep(px, -px, p.y - h1));
  float h2 = -0.36 + 0.09 * fbm3(float2((p.x - far * 1.6) * 1.3, 5.0));
  c = mix(c, float3(0.255, 0.137, 0.122), smoothstep(px, -px, p.y - h2));
  c = mix(c, float3(0.243, 0.153, 0.137), firs(float2(p.x + far, p.y), -0.47, 0.135, 0.14, 0.40, 3.0, px));
  c = mix(c, float3(0.243, 0.153, 0.137), smoothstep(px, -px, p.y + 0.465));
  float fog1 = fbm3(float2(p.x * 1.4 + t * 0.020, p.y * 5.0)) * exp(-pow((p.y + 0.40) / 0.085, 2.0));
  c = mix(c, float3(0.72, 0.40, 0.30), 0.26 * fog1);
  float h3 = -0.545 + 0.035 * fbm3(float2((p.x + mid) * 1.8, 9.0));
  c = mix(c, float3(0.188, 0.122, 0.098), smoothstep(px, -px, p.y - h3));
  float tree = firs(float2(p.x + mid, p.y), -0.66, 0.21, 0.24, 0.58, 7.0, px);
  c = mix(c, float3(0.150, 0.105, 0.080) + float3(0.30, 0.12, 0.04) * exp(-abs(p.x - SUN.x) * 2.2), tree);

  // the ground, with the last light across it in long bands and the maples' shadows towards us
  float gy = -0.60 + 0.012 * sin(p.x * 5.0 + turn);
  if (p.y < gy) {
    float depth = gy - p.y;
    float3 g = mix(float3(0.150, 0.110, 0.086), float3(0.060, 0.042, 0.036), smoothstep(0.0, 0.42, depth));
    g *= 0.80 + 0.40 * vnoise(float2(p.x * 40.0 / (0.3 + depth * 2.0), depth * 160.0));
    float path = exp(-pow((p.x - SUN.x) / (0.28 + depth * 2.2), 2.0));
    float band = smoothstep(0.42, 0.62, vnoise(float2(p.x * 1.3 + 0.3 * sin(turn * 2.0 + depth * 30.0), depth * 46.0)));
    g += mix(float3(0.435, 0.227, 0.120), float3(0.616, 0.306, 0.137), band) * path * band * (0.25 + 0.55 * exp(-depth * 3.0));
    // fallen leaves, bigger towards us
    float gs = 0.25 + depth * 1.6;
    float2 lg = float2(p.x / gs, log(depth + 0.04)) * float2(34.0, 13.0);
    float2 li = floor(lg);
    float2 lh = hash22(li);
    float near = 0.35 + 0.65 * max(exp(-pow((p.x + 1.44) / 0.75, 2.0)), exp(-pow((p.x - 1.72) / 0.55, 2.0)));
    float fallen = step(1.0 - 0.42 * near, lh.x) * leaf(fract(lg) - 0.5 - (lh - 0.5) * 0.4, 0.40, lh.y * 6.28, 0.45, 0.12);
    g = mix(g, LEAF[int(lh.y * 7.99)] * (0.30 + 0.50 * path), fallen * 0.9);
    float sh1 = sdSeg(p, float2(-1.44, -0.97), float2(-2.60, -1.30)), sh2 = sdSeg(p, float2(1.72, -0.97), float2(2.30, -1.25));
    g *= 1.0 - 0.45 * smoothstep(0.10, 0.02, min(sh1, sh2));
    c = mix(g, c, smoothstep(-px, px, p.y - gy));
  }
  float fog2 = fbm3(float2(p.x * 1.1 - t * 0.015, p.y * 4.0 + 7.0)) * exp(-pow((p.y + 0.56) / 0.07, 2.0));
  c = mix(c, float3(0.62, 0.34, 0.25), 0.18 * fog2);

  c = maple(c, p, float2(1.72, -0.97), 0.375, t, 4.0, px);
  c = maple(c, p, float2(-1.44, -0.97), 0.50, t, 0.0, px);

  // the leaves coming down: each sways and tumbles in its own time, and comes round again with the minute
  for (int i = 0; i < 48; i++) {
    float fi = float(i);
    float2 h = hash22(float2(fi, 3.0)), h2 = hash22(float2(fi, 11.0));
    float depth = h.x;
    float size = mix(0.013, 0.036, depth * depth);
    float fall = fract(u.second / 60.0 * (1.0 + floor(h.y * 3.0)) + h2.x);
    float y = 1.12 - fall * (1.80 + 0.45 * depth);
    if (abs(p.y - y) > size * 1.6) continue;
    float flut = 2.0 + floor(h2.y * 5.0);
    float x = (hash21(float2(fi, 23.0)) * 4.6 - 2.3) + (0.06 + 0.22 * h.y) * sin(turn * flut + h2.x * 6.28) - 0.30 * fall;
    float2 d = p - float2(x, y);
    if (abs(d.x) > size * 1.6) continue;
    float tumble = abs(cos(turn * flut * 1.5 + fi));
    float on = leaf(d, size, sin(turn * flut + fi) * 1.3 + fi, 0.25 + 0.75 * tumble, 0.06 + 0.30 * (1.0 - depth));
    float land = smoothstep(0.0, 0.04, fall) * smoothstep(1.0, 0.94, fall);
    c = mix(c, LEAF[i % 8] * (0.40 + 0.75 * tumble) * (0.55 + 0.45 * depth), on * land * (0.55 + 0.45 * depth));
  }
  return c;
}