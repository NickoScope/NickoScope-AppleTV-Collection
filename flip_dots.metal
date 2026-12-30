// @id flip_dots
// @level 3
// @name.en Flip-dot clock
// @name.ru Часы из флип-точек
// @clock none
constant int DOT[70] = {
  14, 17, 19, 21, 25, 17, 14,   4, 12, 4, 4, 4, 4, 14,   14, 17, 1, 2, 4, 8, 31,   30, 1, 1, 14, 1, 1, 30,   2, 6, 10, 18, 31, 2, 2,
  31, 16, 16, 30, 1, 1, 30,   14, 16, 16, 30, 17, 17, 14,   31, 1, 2, 4, 8, 8, 8,   14, 17, 17, 14, 17, 17, 14,   14, 17, 17, 15, 1, 1, 14 };
constant int START[4] = { 0, 6, 14, 20 };

// 1: the disc shows amber. slot: which digit it belongs to (4 the colon, -1 none).
static float litAt(int col, int row, int h, int m, int s, thread int &slot, thread int &cx) {
  slot = -1; cx = 0;
  if (row >= 2 && row <= 8) {
    int dg[4] = { h / 10, h % 10, m / 10, m % 10 };
    for (int i = 0; i < 4; i++) {
      int k = col - START[i];
      if (k >= 0 && k < 5) { slot = i; cx = k; return float((DOT[dg[i] * 7 + row - 2] >> (4 - k)) & 1); }
    }
  }
  if (col == 12 && (row == 4 || row == 6)) { slot = 4; return s % 2 == 0 ? 1.0 : 0.0; }
  return 0.0;
}

static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float fit = min(1.0, u.size.x / u.size.y / 2.0);
  p /= fit;
  const float pitch = 0.15625;
  float2 g = float2((p.x + 1.90625) / pitch + 0.5, (0.875 - p.y) / pitch + 0.5);
  int col = int(floor(g.x)), row = int(floor(g.y));
  float2 l = fract(g) - 0.5;
  l.y = -l.y;
  float aa = 2.0 / (u.size.y * fit) / pitch;
  float rnd = hash21(float2(float(col), float(row)) + 3.0), rnd2 = hash21(float2(float(row), float(col)) + 11.0);

  // the board: black plastic, a round well for every disc
  float3 c = float3(0.0055, 0.0055, 0.0065) * (0.75 + 0.5 * vnoise(p * 220.0));
  float lr = length(l);
  c *= 0.50 + 0.50 * smoothstep(0.455, 0.50, lr);
  c += float3(0.030) * smoothstep(0.012, 0.0, abs(lr - 0.468)) * smoothstep(0.2, -0.7, (l.x - l.y) * 1.2);        // the well's rim, lit at the lower right
  if (col < 0 || col > 24 || row < 0 || row > 11) return c * 0.6;

  int h = int(floor(u.hour)), m = int(floor(u.minute)), s = int(floor(u.second));
  int before = (h * 60 + m + 1439) % 1440;
  int slot, cx, slot0, cx0;
  float cur = litAt(col, row, h, m, s, slot, cx);
  float prv = slot == 4 ? 1.0 - cur : litAt(col, row, before / 60, before % 60, s, slot0, cx0);
  // The board is written as a real one is: column after column from the left, in each column from the top down,
  // 45 ms a column and 10 ms a dot, and only the dots that differ move. The colon's two dots go one after the other.
  float t0 = slot == 4 ? (row == 4 ? 0.0 : 0.07) : 0.10 + float(col) * 0.045 + float(row) * 0.010;
  float since = (slot == 4 ? fract(u.second) : u.second) - t0;
  // Each dot is a round well in two halves cut on its diagonal, the upper left painted black and the lower right amber,
  // and a half-round flap hinged on the line between them, amber on one face and black on the other. Lying on the left it covers the black and
  // shows its amber face: the dot is lit. Thrown over to the right it covers the amber and shows its black back.
  // phi: 0 the flap lies on the left, pi on the right.
  const float FLIP = 0.14;
  float phi = cur > 0.5 ? 0.0 : 3.14159;
  if (cur != prv) {
    float x = clamp(since / FLIP, 0.0, 1.0);
    x = x * x * (3.0 - 2.0 * x);
    phi = mix(prv > 0.5 ? 0.0 : 3.14159, phi, x);
    float landed = max(since - FLIP, 0.0);
    phi += (cur > 0.5 ? 1.0 : -1.0) * 0.42 * exp(-landed * 15.0) * abs(sin(landed * 38.0)) * step(FLIP, since);    // it strikes and springs back
  } else {
    float again = u.second - 30.0 - float(col) * 0.030 - float(row) * 0.006;     // at the half minute the board is written again: every flap stirs
    if (again > 0.0 && again < 0.22) phi += (cur > 0.5 ? 1.0 : -1.0) * 0.26 * pow(sin(again / 0.22 * 3.14159), 2.0);
  }
  float cphi = cos(phi), raise = sin(phi);
  bool left = cphi > 0.0;
  const float R = 0.435;
  float lr2 = length(l);
  float lampSide = (-l.x + l.y) * 0.9;
  float3 amber = float3(0.955, 0.400, 0.016) * (0.80 + 0.14 * rnd + 0.26 * lampSide) * (0.92 + 0.12 * vnoise(l * 34.0 + rnd * 9.0));
  amber += float3(1.0, 0.75, 0.40) * 0.16 * smoothstep(0.30, 0.0, length(l - float2(-0.13, 0.15)));                 // the paint's soft shine
  float3 dark = float3(0.016, 0.016, 0.018) * (0.75 + 0.5 * rnd2 + 0.9 * lampSide) + float3(0.045, 0.045, 0.050) * smoothstep(0.26, 0.0, length(l - float2(-0.13, 0.15)));
  // The hinge lies on the dot's diagonal, from the lower left to the upper right, as on a real board: hq.x is across it
  // (below 0 on the upper left half), hq.y along it.
  float2 hq = float2(dot(l, float2(0.70711, -0.70711)), dot(l, float2(0.70711, 0.70711)));
  // the two painted halves of the well, and the flap's shadow on the half it leans over
  float3 well2 = hq.x < 0.0 ? dark : amber;
  float wide = max(abs(cphi), 0.035);
  float onSide = left ? step(hq.x, 0.0) : step(0.0, hq.x);
  float dFlap = length(float2(hq.x / wide, hq.y)) - R - 0.012;                             // the flap as it is seen, foreshortened
  float reach = length(float2(hq.x / min(wide + 0.55 * raise, 1.0), hq.y)) - R;
  well2 *= 1.0 - 0.62 * raise * onSide * smoothstep(0.02, -0.06, reach);
  // the flap itself: the face that looks up while it is on the left, its back once it is over
  float3 face = left ? amber * (1.0 + 0.30 * raise) : dark * (1.0 + 2.2 * raise) + float3(0.02) * raise;
  float flapA = smoothstep(aa / wide, -aa / wide, dFlap) * onSide;
  well2 = mix(well2, face, flapA);
  well2 = mix(well2, float3(0.30, 0.30, 0.32), smoothstep(0.028, 0.0, abs(dFlap)) * onSide * raise * 0.9 * step(dFlap, 0.02));       // its free edge, seen while it stands
  // the hinge: a seam down the middle, a knuckle at each end
  well2 = mix(well2, float3(0.004), smoothstep(0.022 + aa, 0.022 - aa, abs(hq.x)) * 0.85);
  well2 = mix(well2, float3(0.10, 0.105, 0.115) * (0.7 + 0.8 * lampSide), smoothstep(0.040 + aa, 0.040 - aa, length(float2(hq.x, abs(hq.y) - 0.40))));
  well2 *= 1.0 - 0.40 * smoothstep(R - 0.05, R, lr2);                              // the well's wall shades its rim
  c = mix(c, well2, smoothstep(R + aa, R - aa, lr2));

  float2 v = p * float2(0.42, 0.75);
  c *= 0.70 + 0.42 * exp(-dot(v - float2(-0.10, 0.12), v - float2(-0.10, 0.12)));                // the lamp's pool on the board
  return c;
}