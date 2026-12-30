// @id matrix_clock
// @level 3
// @name.en Matrix clock
// @name.ru Часы «Матрица»
// @clock none
// How bright the cell is in the rain of its column, and in head whether it is the first of a fall.
static float rain(float2 id, float t, float seed, thread float &head) {
  float b = 0.0;
  head = 0.0;
  for (int k = 0; k < 2; k++) {
    float fk = float(k);
    float h1 = hash21(float2(id.x + seed, 7.0 + fk * 13.0)), h2 = hash21(float2(id.x + 31.0 + seed, 3.0 + fk * 5.0));
    float speed = 6.0 + 15.0 * h1;                                   // cells a second
    float period = 30.0 + 46.0 * h2;                                 // cells from one fall to the next
    float len = 7.0 + 24.0 * hash21(float2(id.x + seed, 21.0 + fk));
    float d = floor(fmod(t * speed + h2 * 97.0, period)) - id.y;     // the fall goes down a cell at a time
    if (d >= 0.0 && d < len) {
      b = max(b, pow(1.0 - d / len, 1.5));
      if (d < 1.0) head = 1.0;
    }
  }
  return b;
}
// Is the cell at cc part of the time's digits. soft: the same, blurred, for the dark round them.
static float timeAt(texture2d<float> font, float2 cc, int h, int m, float lod) {
  const float em = 1.22;
  float xs[4] = { -1.26, -0.50, 0.50, 1.26 };
  int ds[4] = { h / 10, h % 10, m / 10, m % 10 };
  float on = 0.0;
  for (int i = 0; i < 4; i++) on = max(on, glyph(font, ds[i], (cc - float2(xs[i], 0.02)) / em, lod));
  return on;
}

static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float t = u.time;
  const float cw = 0.050, ch = 0.070;
  int hh = int(floor(u.hour)), mm = int(floor(u.minute));
  float3 green = float3(0.030, 1.000, 0.260);
  float3 c = float3(0.000, 0.010, 0.003);

  // far code, smaller and dimmer, behind
  {
    float2 g = float2(p.x / (cw * 0.55) + 3.0, (1.0 - p.y) / (ch * 0.55));
    float2 id = floor(g), q = fract(g) - 0.5;
    float head;
    float b = rain(id, t * 0.6, 50.0, head);
    int n = int(hash21(id + floor(t * 0.7 + hash21(id) * 10.0) * 0.37) * 43.99);
    float ink = rune(font, n, float2(q.x * 1.25, -q.y * 1.05), 1.5);
    c += green * ink * b * 0.20;
  }

  float2 g = float2(p.x / cw, (1.0 - p.y) / ch);
  float2 id = floor(g), q = fract(g) - 0.5;
  float2 cc = float2((id.x + 0.5) * cw, 1.0 - (id.y + 0.5) * ch);
  float head;
  float b = rain(id, t, 0.0, head);
  float cellRnd = hash21(id + 5.0);
  float rate = 0.25 + 3.5 * pow(cellRnd, 3.0);                        // most signs hold, a few keep changing
  float inTime = step(0.42, timeAt(font, cc, hh, mm, 2.2));
  float colon = step(length(float2(cc.x, abs(cc.y - 0.02) - 0.22) * float2(1.0, 0.85)), 0.085) * step(0.5, fract(u.second * 0.5) + 0.25);
  inTime = max(inTime, colon);
  float near = timeAt(font, cc, hh, mm, 4.6);                         // the rain steps back round the time
  float settle = smoothstep(1.3, 0.0, u.second) * inTime;             // a new minute: its signs scramble, then hold
  float tick = floor(t * mix(rate, 28.0, settle) + cellRnd * 10.0);
  int n = int(hash21(id + tick * 0.37) * 43.99);
  float2 rq = float2(q.x * 1.18, -q.y * 1.06);
  float ink = rune(font, n, rq, 0.0), soft = rune(font, n, rq, 2.4);
  float flick = 0.45 + 0.55 * hash21(id + tick * 0.11);
  float lum = b * flick * (1.0 - 0.80 * smoothstep(0.03, 0.35, near) * (1.0 - inTime)) * 0.85;
  c += green * (ink * lum * 1.15 + soft * lum * 0.45) * (1.0 - inTime);
  c += float3(0.72, 1.00, 0.82) * (ink + 0.5 * soft) * head * b * (1.0 - inTime);
  // on the time the same falls run on, but white: a fall that reaches a digit turns white and goes on down it. Between
  // falls the digit's signs glow low, so the time can always be read.
  float white = (0.30 + 0.70 * b * flick) + 0.5 * head + 0.6 * settle;
  c += float3(0.86, 1.00, 0.90) * (ink * white * 1.20 + soft * white * 0.55) * inTime;
  c *= 0.90 + 0.10 * sin(p.y * u.size.y * 0.5 * 3.14159);             // the lines of a tube
  c *= 1.0 - 0.30 * dot(p * float2(0.45, 0.8), p * float2(0.45, 0.8));
  return c;
}