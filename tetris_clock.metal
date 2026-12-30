// @id tetris_clock
// @level 3
// @name.en Tetris clock
// @name.ru Тетрис-часы
// @clock none
constant int GLY[120] = { 30,63,51,51,51,51,51,51,51,51,63,30,12,28,60,12,12,12,12,12,12,12,63,63,30,63,51,3,3,7,14,28,56,48,63,63,30,63,51,3,3,14,15,3,3,51,63,30,7,15,27,51,51,51,63,63,3,3,3,3,63,63,48,48,62,63,3,3,3,51,63,30,30,63,48,48,62,63,51,51,51,51,63,30,63,63,3,3,6,6,12,12,12,12,12,12,30,63,51,51,51,30,30,51,51,51,63,30,30,63,51,51,51,63,31,3,3,3,63,30 };                              // a digit's rows, bit 5 the left cell
constant int XS[4] = { 1, 8, 18, 25 };                                 // each digit's left column in the well
static bool inGlyph(int d, int cx, int rr) { return cx >= 0 && cx < 6 && rr >= 0 && rr < 12 && ((GLY[d * 12 + rr] >> (5 - cx)) & 1) == 1; }
// One block: f is 0..1 across its cell (y down). Bevelled as a brick of a falling-blocks game: light on the upper and
// left edge, dark on the lower and right, a shine in the face.
static float3 brick(float3 under, float2 f, float3 col, float aa, float alpha) {
  float2 d = f - 0.5;
  float2 b = abs(d) - 0.47 + 0.07;
  float sd = length(max(b, 0.0)) + min(max(b.x, b.y), 0.0) - 0.07;
  float e = max(abs(d.x), abs(d.y));
  float side = abs(d.x) > abs(d.y) ? (d.x < 0.0 ? 1.18 : 0.62) : (d.y < 0.0 ? 1.42 : 0.44);
  float3 c = col * mix(0.92, side, smoothstep(0.30, 0.36, e));
  c += float3(1.0) * 0.20 * smoothstep(0.26, 0.0, length(d - float2(-0.10, -0.12)));
  return mix(under, c, smoothstep(aa, -aa, sd) * alpha);
}
// The well: black, the faintest net of cells; and the colon, which never moves.
static float3 well(float2 g, float aa, float blink) {
  float2 f = fract(g);
  float net = smoothstep(0.03 + aa, 0.03, min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)));
  float3 c = float3(0.0035, 0.0040, 0.0060) + float3(0.010, 0.011, 0.016) * net;
  int col = int(floor(g.x)), row = int(floor(g.y));
  if ((col == 15 || col == 16) && (row == 5 || row == 6 || row == 9 || row == 10)) c = brick(c, f, float3(0.92, 0.92, 1.0) * blink, aa, 1.0);
  return c;
}constant int PIECE[720] = { 0,12,14,14,14,0,12,12,12,11,11,13,10,10,0,0,11,11,10,10,0,0,9,9,8,8,0,0,9,9,8,8,0,0,7,7,6,6,0,0,7,7,6,6,0,0,5,5,4,4,0,0,5,5,4,4,0,0,3,3,2,2,2,2,3,3,0,1,1,1,1,0,0,0,10,11,0,0,0,10,10,10,0,0,9,8,8,8,0,0,0,0,7,8,0,0,0,0,7,7,0,0,0,0,6,7,0,0,0,0,6,6,0,0,0,0,5,6,0,0,0,0,5,5,0,0,0,0,3,5,0,0,3,3,3,2,2,4,1,1,1,1,2,2,0,11,11,13,13,0,10,10,11,11,9,12,10,10,0,0,9,9,0,0,0,0,8,9,0,0,0,0,8,8,0,0,0,7,7,8,0,0,6,7,7,0,0,6,6,6,0,0,5,5,5,0,0,0,3,5,0,0,0,0,3,3,3,2,2,4,1,1,1,1,2,2,0,11,11,11,12,0,9,9,11,10,10,10,9,9,0,0,8,10,0,0,0,0,8,8,0,0,0,0,7,8,0,0,7,7,7,0,0,0,6,6,6,6,0,0,0,0,5,5,0,0,0,0,5,5,4,4,0,0,3,3,2,2,2,2,3,3,0,1,1,1,1,0,0,0,0,11,11,11,0,0,9,10,10,10,0,9,9,0,8,10,7,9,0,0,8,8,7,7,0,0,6,8,5,7,0,0,6,6,5,5,5,4,4,6,3,3,3,3,4,4,0,0,0,0,2,2,0,0,0,0,2,2,0,0,0,0,1,1,0,0,0,0,1,1,13,13,13,12,12,14,11,11,11,11,12,12,10,10,0,0,0,0,10,10,0,0,0,0,7,9,9,9,9,0,7,7,7,6,6,8,0,0,0,0,6,6,0,0,0,0,5,5,0,0,0,0,5,5,4,4,0,0,3,3,2,2,2,2,3,3,0,1,1,1,1,0,0,14,14,13,13,0,12,12,12,12,13,13,11,11,0,0,0,0,11,11,0,0,0,0,8,10,10,10,10,0,8,8,8,7,7,9,6,6,0,0,7,7,6,6,0,0,5,5,4,4,0,0,5,5,4,4,0,0,3,3,2,2,2,2,3,3,0,1,1,1,1,0,8,8,8,7,7,9,6,6,6,6,7,7,0,0,0,0,5,5,0,0,0,0,5,5,0,0,0,4,4,0,0,0,0,4,4,0,0,0,3,3,0,0,0,0,3,3,0,0,0,0,2,2,0,0,0,0,2,2,0,0,0,0,1,1,0,0,0,0,1,1,0,0,0,12,14,14,14,0,10,12,12,12,11,13,10,10,0,0,11,11,8,10,0,0,9,11,8,8,0,0,9,9,0,8,7,7,9,0,0,6,6,7,7,0,6,6,0,0,5,5,4,4,0,0,5,5,4,4,0,0,3,3,2,2,2,2,3,3,0,1,1,1,1,0,0,13,13,13,13,0,10,10,10,11,11,12,8,10,0,0,11,11,8,8,0,0,9,9,7,8,0,0,9,9,7,7,7,6,6,6,0,5,5,5,5,6,0,0,0,0,4,4,0,0,0,0,4,4,0,0,0,0,3,3,2,2,2,2,3,3,0,1,1,1,1,0 };
constant float3 TINT[7] = { float3(0.00, 0.83, 1.00), float3(1.00, 0.68, 0.00), float3(0.43, 0.045, 1.00), float3(0.02, 0.79, 0.045),
                            float3(1.00, 0.02, 0.02), float3(0.02, 0.16, 1.00), float3(1.00, 0.26, 0.00) };

static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float fit = min(1.0, u.size.x / u.size.y / 2.0);
  p /= fit;
  float2 g = float2((p.x + 2.0) / 0.125, (1.0 - p.y) / 0.125);
  float aa = 2.0 / (u.size.y * fit) / 0.125;
  float e = u.second;
  float3 c = well(g, aa, 0.75 + 0.25 * cos(fract(u.second) * 6.28318));
  int col = int(floor(g.x)), row = int(floor(g.y));
  if (col < 0 || col > 31 || row < 0 || row > 15) return c;
  int hh = int(floor(u.hour)), mm = int(floor(u.minute));
  int was = (hh * 60 + mm + 1439) % 1440;
  int cur[4] = { hh / 10, hh % 10, mm / 10, mm % 10 };
  int old[4] = { was / 600, (was / 60) % 10, (was % 60) / 10, was % 10 };
  for (int s = 0; s < 4; s++) {
    int cx = col - XS[s];
    if (cx < 0 || cx > 5) continue;
    int rr = row - 2;
    if (e < 1.05 && inGlyph(old[s], cx, rr)) {                        // the old digit: its lines flash and go, the lowest first
      float at = 0.06 + float(11 - rr) * 0.055;
      int id = PIECE[old[s] * 72 + rr * 6 + cx];
      float3 colr = mix(TINT[(id + s * 2) % 7], float3(1.0), smoothstep(at, at + 0.10, e));
      c = brick(c, fract(g), colr, aa, 1.0 - smoothstep(at + 0.13, at + 0.24, e));
    }
    for (int r0 = 0; r0 < 12; r0++) {                                 // the new one: every cell of this column, wherever its piece is now
      int id = PIECE[cur[s] * 72 + r0 * 6 + cx];
      if (id == 0) continue;
      float start = 1.05 + float(id - 1) * 0.15 + float(s) * 0.035;   // four pieces at a time, one for each digit
      float land = start + 0.72;
      float above = clamp((land - e) * 23.0, 0.0, 17.0);              // cells still to fall; faster than it could be played
      float y = float(2 + r0) - above;
      if (g.y < y || g.y >= y + 1.0) continue;
      float3 colr = TINT[(id + s * 2) % 7];
      colr += float3(0.9) * exp(-max(e - land, 0.0) * 9.0) * step(land, e) * step(e, land + 0.6);        // a flash as it locks
      c = brick(c, float2(fract(g.x), g.y - y), colr, aa, 1.0);
    }
  }
  c *= 1.0 - 0.25 * dot(p * float2(0.42, 0.75), p * float2(0.42, 0.75));
  return c;
}