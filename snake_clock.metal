// @id snake_clock
// @level 2
// @name.en Snake clock
// @name.ru Часы-змейка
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
}constant int ORDER[720] = { 0,1,2,3,4,0,9,8,7,6,5,40,10,11,0,0,38,39,13,12,0,0,37,41,14,15,0,0,36,42,17,16,0,0,35,43,18,19,0,0,34,44,21,20,0,0,33,45,22,23,0,0,32,46,25,24,0,0,31,47,26,27,28,29,30,48,0,52,51,50,49,0,0,0,1,2,0,0,0,5,4,3,0,0,7,6,8,9,0,0,0,0,11,10,0,0,0,0,12,13,0,0,0,0,15,14,0,0,0,0,16,17,0,0,0,0,19,18,0,0,0,0,20,21,0,0,0,0,23,22,0,0,26,25,24,31,32,33,27,28,29,30,35,34,0,1,2,3,4,0,9,8,7,6,5,14,10,11,0,0,12,13,0,0,0,0,16,15,0,0,0,0,17,18,0,0,0,21,20,19,0,0,23,22,44,0,0,25,24,43,0,0,27,26,42,0,0,0,28,29,0,0,0,0,31,30,35,36,37,38,32,33,34,41,40,39,0,1,2,3,4,0,9,8,7,6,5,14,10,11,0,0,12,13,0,0,0,0,16,15,0,0,0,0,17,18,0,0,21,20,19,0,0,0,22,23,24,25,0,0,0,0,27,26,0,0,0,0,28,29,37,36,0,0,31,30,38,35,34,33,32,43,0,39,40,41,42,0,0,0,0,1,2,3,0,0,7,6,5,4,0,9,8,0,24,25,11,10,0,0,23,26,12,13,0,0,22,27,15,14,0,0,21,28,16,17,18,19,20,29,35,34,33,32,31,30,0,0,0,0,36,37,0,0,0,0,39,38,0,0,0,0,40,41,0,0,0,0,43,42,1,2,3,4,5,6,12,11,10,9,8,7,13,14,0,0,0,0,16,15,0,0,0,0,17,18,19,20,21,0,26,25,24,23,22,41,0,0,0,0,39,40,0,0,0,0,38,42,0,0,0,0,37,43,27,28,0,0,36,44,30,29,33,34,35,45,0,31,32,47,46,0,0,1,2,3,4,0,9,8,7,6,5,51,10,11,0,0,0,0,13,12,0,0,0,0,14,15,16,17,18,0,23,22,21,20,19,42,24,25,0,0,40,41,27,26,0,0,39,43,28,29,0,0,38,44,31,30,0,0,37,45,32,33,34,35,36,46,0,50,49,48,47,0,1,2,3,4,5,6,12,11,10,9,8,7,0,0,0,0,13,14,0,0,0,0,16,15,0,0,0,18,17,0,0,0,0,19,20,0,0,0,22,21,0,0,0,0,23,24,0,0,0,0,26,25,0,0,0,0,27,28,0,0,0,0,30,29,0,0,0,0,31,32,0,0,0,1,2,3,4,0,9,8,7,6,5,24,10,11,0,0,22,23,13,12,0,0,21,25,14,15,0,0,20,26,0,16,17,18,19,0,0,30,29,28,27,0,32,31,0,0,44,45,33,34,0,0,43,46,36,35,0,0,42,47,37,38,39,40,41,48,0,52,51,50,49,0,0,1,2,3,4,0,9,8,7,6,5,27,10,11,0,0,25,26,13,12,0,0,24,28,14,15,0,0,23,29,17,16,20,21,22,30,0,18,19,33,32,31,0,0,0,0,34,35,0,0,0,0,37,36,0,0,0,0,38,39,45,44,43,42,41,40,0,46,47,48,49,0 };
constant int LEN[10] = { 52,35,44,43,43,47,51,32,52,49 };
constant int FC[10] = { 1,2,1,1,3,0,1,0,1,1 };
constant int FR[10] = { 0,0,0,0,0,0,0,0,0,0 };
constant int LC[10] = { 1,4,4,5,4,3,5,3,1,4 };
constant int LR[10] = { 11,11,6,10,11,11,1,11,11,11 };
constant float3 SKIN[4] = { float3(0.00, 0.79, 0.19), float3(1.00, 0.40, 0.00), float3(0.045, 0.22, 1.00), float3(1.00, 0.03, 0.40) };

// A length of the snake in one cell: i its place along the body, head 1 at the cell that leads.
static float3 scale(float3 under, float2 f, float3 col, float i, float head, float aa) {
  float3 colr = col * (0.80 + 0.20 * step(0.5, fract(i * 0.5)));       // every other scale darker
  float3 c = brick(under, f, mix(colr, col * 1.25 + 0.10, head), aa, 1.0);
  if (head > 0.5) {
    float2 d = float2(abs(f.x - 0.5) - 0.20, f.y - 0.42);
    c = mix(c, float3(0.97), smoothstep(aa, -aa, length(d) - 0.13));
    c = mix(c, float3(0.01), smoothstep(aa, -aa, length(d - float2(0.0, 0.04)) - 0.06));
  }
  return c;
}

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
  float2 f = fract(g);
  for (int s = 0; s < 4; s++) {
    int cx = col - XS[s];
    if (cx < 0 || cx > 5) continue;
    int rr = row - 2;
    // the old snake leaves: it moves on along its own walk and down off the well, Q cells so far
    int dp = old[s];
    float Lp = float(LEN[dp]);
    float Q = floor((e - 0.10 * float(s)) * 30.0);
    if (Q < Lp + 16.0 && Q >= 0.0) {
      int o = inGlyph(dp, cx, rr) ? ORDER[dp * 72 + rr * 6 + cx] : 0;
      if (o > 0 && float(o) >= Q + 1.0) c = scale(c, f, SKIN[s], float(o), 0.0, aa);
      float k = float(rr - LR[dp]);                                    // cells below the walk's last cell
      if (cx == LC[dp] && k >= 1.0 && k <= Q && k >= Q - Lp + 1.0) c = scale(c, f, SKIN[s], k, k == Q ? 1.0 : 0.0, aa);
      if (Q < 1.0 && o == LEN[dp]) c = scale(c, f, SKIN[s], Lp, 1.0, aa);
    } else if (Q < 0.0 && inGlyph(dp, cx, rr)) {
      c = scale(c, f, SKIN[s], float(ORDER[dp * 72 + rr * 6 + cx]), 0.0, aa);
    }
    // the new one comes: down a column from above and into its walk, P cells of the walk covered so far
    int dc = cur[s];
    float L = float(LEN[dc]);
    float P = min(floor((e - 1.25 - 0.10 * float(s)) * 32.0), L);
    if (P > -17.0) {
      int o = inGlyph(dc, cx, rr) ? ORDER[dc * 72 + rr * 6 + cx] : 0;
      if (o > 0 && float(o) <= P) c = scale(c, f, SKIN[s], L - float(o), (float(o) == P && P < L) ? 1.0 : 0.0, aa);
      float k = float(FR[dc] - rr);                                    // cells above the walk's first cell
      if (cx == FC[dc] && k >= 1.0 && k <= L - P && k >= 1.0 - P) c = scale(c, f, SKIN[s], L + k, k == 1.0 - P ? 1.0 : 0.0, aa);
    }
  }
  c *= 1.0 - 0.25 * dot(p * float2(0.42, 0.75), p * float2(0.42, 0.75));
  return c;
}