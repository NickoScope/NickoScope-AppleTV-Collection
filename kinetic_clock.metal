// @id kinetic_clock
// @level 2
// @name.en Kinetic digits
// @name.ru Кинетические цифры
// @clock none
constant int K[240] = { 1,5,5,2,6,1,2,6,6,6,6,6,6,6,6,6,6,3,4,6,3,5,5,4,1,5,2,0,3,2,6,0,0,6,6,0,0,6,6,0,1,4,3,2,3,5,5,4,1,5,5,2,3,5,2,6,1,5,4,6,6,1,5,4,6,3,5,2,3,5,5,4,1,5,5,2,3,5,2,6,1,5,4,6,3,5,2,6,1,5,4,6,3,5,5,4,1,2,1,2,6,6,6,6,6,3,4,6,3,5,2,6,0,0,6,6,0,0,3,4,1,5,5,2,6,1,5,4,6,3,5,2,3,5,2,6,1,5,4,6,3,5,5,4,1,5,5,2,6,1,5,4,6,3,5,2,6,1,2,6,6,3,4,6,3,5,5,4,1,5,5,2,3,5,2,6,0,0,6,6,0,0,6,6,0,0,6,6,0,0,3,4,1,5,5,2,6,1,2,6,6,3,4,6,6,1,2,6,6,3,4,6,3,5,5,4,1,5,5,2,6,1,2,6,6,3,4,6,3,5,2,6,1,5,4,6,3,5,5,4 };
constant int COLS[504] = { 0,0,0,0,6,15,31,30,31,15,6,0,0,0,0,0,0,0,0,0,8,12,14,31,14,12,8,0,0,0,0,0,0,0,0,0,0,28,30,7,30,28,0,0,0,0,0,0,0,0,0,4,14,31,31,31,14,4,14,31,0,0,0,0,0,0,0,0,8,28,30,31,24,24,24,8,0,0,0,0,0,0,0,0,14,21,23,21,23,21,14,0,0,0,0,0,0,0,0,0,31,30,28,31,28,30,31,0,0,0,0,0,0,0,0,0,15,17,17,17,17,15,10,14,0,0,0,0,0,0,0,0,4,4,4,4,4,4,31,14,0,0,0,0,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,31,0,31,0,31,0,31,0,31,0,31,0,31,0,31,0,31,17,21,21,21,21,21,21,21,21,21,21,21,21,17,31,0,0,0,0,0,21,14,31,14,21,0,0,0,0,0,0,0,0,0,24,13,26,14,14,14,26,13,24,0,0,0,0,31,4,31,0,30,5,30,0,31,5,7,0,31,5,7,0,3,28,3,0,0,0,0,31,2,4,31,0,31,21,17,0,31,8,4,8,31,0,0,0,0,3,28,3,0,31,21,17,0,30,5,30,0,31,5,26,31,4,31,0,31,21,17,0,31,16,16,0,31,16,16,0,31,17,31,1,31,1,0,17,31,17,0,31,2,4,2,31,0,31,21,17,0,0,0,0,31,5,1,0,31,16,16,0,17,31,17,0,31,21,17,0,23,21,29,31,17,17,0,30,5,30,0,31,2,4,31,0,31,2,4,31,0,31,21,17,0,23,21,29,0,0,0,0,29,21,23,0,31,17,31,0,29,21,23,0,1,1,31,31,17,17,0,30,5,30,0,31,5,26,0,31,5,7,0,31,21,17,0,0,0,0,31,17,14,0,17,31,17,0,31,21,17,0,31,2,4,2,31,1,31,1,0,17,31,17,0,31,17,17,0,0,0,0,1,31,1,0,30,5,30,0,31,17,17,31,16,16,0,31,17,31,0,15,16,15,0,31,21,17,31,2,4,31,0,17,31,17,0,31,17,17,0,31,4,27,0,31,17,31,0,23,21,29,0,31,17,17,0,31,17,31,0,31,5,7,0,31,21,17 };
constant int ASTART[14] = { 0,16,32,48,64,80,96,112,128,144,160,176,192,208 };
constant int TSTART[8] = { 224,280,299,339,383,423,449,464 };
constant int TLEN[8] = { 56,19,40,44,40,26,15,40 };
constant float H1[7] = { 2.5, 0.0, 2.0, 0.0, 2.0, 2.0, 1.0 };     // the two hands of each shape, in quarter turns from "right"
constant float H2[7] = { 2.5, 3.0, 3.0, 1.0, 1.0, 0.0, 3.0 };

static int sqr(int base, int len, int i, int j) {                  // is square (i, j) of a bitmap filled
  if (i < 0 || i >= len || j < 0 || j > 4) return 0;
  return (COLS[base + i] >> j) & 1;
}
// The shape of the clock at node (c, r) when the bitmap lies shift squares to the left: the outline runs where a
// filled square meets an empty one.
static int nodeCode(int base, int len, int c, int r, int shift) {
  int tl = sqr(base, len, c - 1 + shift, r - 1), tr = sqr(base, len, c + shift, r - 1);
  int bl = sqr(base, len, c - 1 + shift, r), br = sqr(base, len, c + shift, r);
  bool up = tl != tr, dn = bl != br, lf = tl != bl, rt = tr != br;
  if (up && dn && lf && rt) return tl == 1 ? 4 : 3;             // two squares touch at their corners: the corner of the upper one
  if (up && dn) return 6;
  if (lf && rt) return 5;
  if (rt && dn) return 1;
  if (lf && dn) return 2;
  if (rt && up) return 3;
  if (lf && up) return 4;
  return 0;
}

static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  const float cs = 0.205;
  float px = 2.0 / u.size.y;
  float3 c = mix(float3(0.007, 0.008, 0.010), float3(0.034, 0.036, 0.042), exp(-dot(p * float2(0.40, 0.75), p * float2(0.40, 0.75))));
  float2 g = float2(p.x / cs + 8.5, (0.10 - p.y) / cs + 3.0);
  int col = int(floor(g.x)), row = int(floor(g.y));
  if (g.x >= 0.0 && col < 17 && g.y >= 0.0 && row < 6) {
    int hh = int(floor(u.hour)), mm = int(floor(u.minute));
    int T = hh * 60 + mm;
    int Tm = (T + 1439) % 1440, Th = (T + 1380) % 1440;
    // the time's own pose, turning from the minute before
    float a1 = 2.5 * 1.5707963, a2 = a1;
    if (col != 8) {
      int slot = col < 8 ? col / 4 : (col - 9) / 4 + 2;
      int cx = col < 8 ? col % 4 : (col - 9) % 4;
      int dc, dp;
      if (slot == 0) { dc = hh / 10; dp = (Th / 60) / 10; }
      else if (slot == 1) { dc = hh % 10; dp = (Th / 60) % 10; }
      else if (slot == 2) { dc = mm / 10; dp = (Tm % 60) / 10; }
      else { dc = mm % 10; dp = (Tm % 60) % 10; }
      int kc = K[dc * 24 + row * 4 + cx], kp = K[dp * 24 + row * 4 + cx];
      float since = slot < 2 ? u.minute * 60.0 : u.second;
      float e = clamp((since - 0.10 * float(col) - 0.22 * float(row)) / 6.0, 0.0, 1.0);
      e = e * e * (3.0 - 2.0 * e);
      float turn = dc != dp ? 4.0 : 0.0;
      a1 = (H1[kp] + e * (fmod(H1[kc] - H1[kp] + 8.0, 4.0) + turn)) * 1.5707963;
      a2 = (H2[kp] - e * (fmod(H2[kp] - H2[kc] + 8.0, 4.0) + turn)) * 1.5707963;
    } else if (row == 1 || row == 4) {                                           // the colon: two bars that take a quarter turn every second
      float q4 = floor(u.second) + smoothstep(0.0, 0.45, fract(u.second));
      a1 = (1.0 + (row == 1 ? q4 : -q4)) * 1.5707963;
      a2 = a1 + 3.14159265;
    }
    // the show
    bool late = u.second >= 45.0;
    float st = late ? u.second - 45.0 : u.second - 15.0;
    if (st >= 0.0) {
      float wave = 0.045 * float(col) + 0.07 * float(row);                       // the wall answers from the upper left
      float fc = float(col), fr = float(row), tau = st;
      float s1, s2, lasts = 9.0;
      if (late) {                                                                // a picture
        int code = nodeCode(ASTART[mm % 14], 16, col, row, 0);
        s1 = H1[code] + 4.0;                                                     // a whole turn on the way there
        s2 = H2[code] - 4.0;
      } else if (mm % 2 == 0) {                                                  // words, running in from the right
        int w = (mm / 2) % 8;
        float tt = max(st - 1.6, 0.0) / 0.30;
        int off = int(floor(tt));
        float f = smoothstep(0.12, 0.88, fract(tt));
        int ca = nodeCode(TSTART[w], TLEN[w], col, row, off - 16), cb = nodeCode(TSTART[w], TLEN[w], col, row, off - 15);
        s1 = H1[ca] + f * fmod(H1[cb] - H1[ca] + 8.0, 4.0);
        s2 = H2[ca] - f * fmod(H2[ca] - H2[cb] + 8.0, 4.0);
        lasts = 1.6 + float(TLEN[w] + 17) * 0.30;
      } else {                                                                   // a figure that moves
        int m = (mm / 2) % 8;
        float round = atan2(2.5 - fr, fc - 8.0) / 1.5707963;
        if (m == 0) { s1 = 0.85 * sin(fc * 0.55 - tau * 1.5 + fr * 0.35); s2 = s1 + 2.0; }                       // a wave running along
        else if (m == 1) { s1 = round + 1.0 + tau * 0.35; s2 = s1 + 2.0; }                                        // a whirl round the middle
        else if (m == 2) { s1 = (fmod(fc + fr, 2.0) < 0.5 ? 1.0 : -1.0) * tau * 0.55 + fmod(fc, 2.0) * 2.0; s2 = s1 + 1.0; }      // corners, each against its neighbour
        else if (m == 3) { s1 = 0.9 * sin(length(float2(fc - 8.0, (fr - 2.5) * 1.6)) * 0.9 - tau * 1.8); s2 = s1 + 2.0; }      // rings spreading from the middle
        else if (m == 4) { s1 = 1.0 + tau * 0.5 + fr * 0.15; s2 = 1.0 - tau * 0.5 - fr * 0.15; }                 // scissors, all together
        else if (m == 5) { s1 = round + 0.55 * sin(tau * 1.5); s2 = round - 0.55 * sin(tau * 1.5); }             // wings beating away from the middle
        else if (m == 6) { s1 = 1.0 + 2.0 * smoothstep(0.0, 1.0, fract(tau * 0.45 - (fc + fr) * 0.06)); s2 = s1 + 2.0; }      // bars falling over in a row
        else { s1 = 1.0 + 0.7 * sin(tau * 1.4 - fc * 0.5); s2 = s1 + 2.0; }                                       // rain in a gust
      }
      float k = smoothstep(0.0, 1.0, clamp((st - wave) / 2.4, 0.0, 1.0)) * (1.0 - smoothstep(0.0, 1.0, clamp((st - lasts - wave) / 2.4, 0.0, 1.0)));
      a1 = mix(a1, s1 * 1.5707963, k);
      a2 = mix(a2, s2 * 1.5707963, k);
    }
    float2 l = fract(g) - 0.5;
    l.y = -l.y;
    float aa = px / cs;
    float r = length(l);
    float face = smoothstep(0.468 + aa, 0.468 - aa, r);
    float3 fcol = mix(float3(0.030, 0.032, 0.037), float3(0.060, 0.063, 0.071), smoothstep(-0.5, 0.5, l.y + l.x * 0.3));
    fcol += float3(0.05) * smoothstep(0.40, 0.468, r);                                   // a lighter rim
    c = mix(c * (1.0 - 0.5 * smoothstep(0.56, 0.44, length(l - float2(0.02, -0.04)))), fcol, face);
    float d = min(sdSeg(l, float2(0.0), 0.455 * float2(cos(a1), sin(a1))), sdSeg(l, float2(0.0), 0.455 * float2(cos(a2), sin(a2))));
    float ds = min(sdSeg(l - float2(0.015, -0.025), float2(0.0), 0.455 * float2(cos(a1), sin(a1))),
                   sdSeg(l - float2(0.015, -0.025), float2(0.0), 0.455 * float2(cos(a2), sin(a2))));
    c *= 1.0 - 0.55 * face * smoothstep(0.075, 0.040, ds);                               // the hands' shadow on the face
    c = mix(c, float3(1.0, 0.96, 0.88), smoothstep(0.052 + aa, 0.052 - aa, d));
    c += float3(1.0, 0.85, 0.65) * 0.0016 / (d * d + 0.012) * face;
  }
  float em = 0.125;
  c += float3(0.60, 0.60, 0.64) * text(font, u, 2, (p - float2(0.0, -0.80)) / em, 0.0) * 0.85;
  return c;
}