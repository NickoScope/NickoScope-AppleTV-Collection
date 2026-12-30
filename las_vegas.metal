// @id las_vegas
// @level 2
// @name.en Las Vegas
// @name.ru Лас-Вегас
// @clock none
static float rbox(float2 p, float2 c, float2 h, float r) {
  float2 d = abs(p - c) - h + r;
  return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - r;
}
// A row of lamps along a line: how near the nearest one is, and which it is.
static float lamps(float along, float across, float pitch, thread float &index) {
  index = floor(along / pitch + 0.5);
  return length(float2(along - index * pitch, across));
}

static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float fit = min(1.0, u.size.x / u.size.y / 2.0);
  p /= fit;
  float px = 2.0 / (u.size.y * fit);
  float t = u.time, sec = u.second;
  int hh = int(floor(u.hour)), mm = int(floor(u.minute));
  int nextT = (hh * 60 + mm + 1) % 1440;
  int year = int(u.cal.x + 0.5), month = int(u.cal.y + 0.5), day = int(u.cal.z + 0.5);
  int vTime[4] = { hh / 10, hh % 10, mm / 10, mm % 10 };
  int vNext[4] = { nextT / 600, (nextT / 60) % 10, (nextT % 60) / 10, nextT % 10 };
  int vDate[4] = { day / 10, day % 10, month / 10, month % 10 };
  int vYear[4] = { year / 1000, (year / 100) % 10, (year / 10) % 10, year % 10 };
  // what the reels are going to, what they come from, and when the lever was pulled
  int to[4], from[4];
  float pull = -100.0;
  bool showTime = true;
  for (int i = 0; i < 4; i++) { to[i] = vTime[i]; from[i] = vTime[i]; }
  if (sec >= 57.0) { pull = 57.0; for (int i = 0; i < 4; i++) { to[i] = vNext[i]; from[i] = vTime[i]; } }
  else if (sec >= 39.5) { pull = 39.5; for (int i = 0; i < 4; i++) { from[i] = vYear[i]; } }
  else if (sec >= 33.0) { pull = 33.0; showTime = sec < 34.0; for (int i = 0; i < 4; i++) { to[i] = vYear[i]; } }
  else if (sec >= 19.5) { pull = 19.5; for (int i = 0; i < 4; i++) { from[i] = vDate[i]; } }
  else if (sec >= 13.0) { pull = 13.0; showTime = sec < 14.0; for (int i = 0; i < 4; i++) { to[i] = vDate[i]; } }
  // OK on the remote pulls the lever too: the reels go three times round and stop on what they showed.
  float pressed = u.ctl.w < 0.5 ? u.ctl.x : 999.0;
  if (pressed < 3.4 && sec - pressed > pull + 2.6) { pull = sec - pressed; for (int i = 0; i < 4; i++) { from[i] = to[i]; } }
  bool jackpot = (mm == 0 || hh == mm) && sec < 12.0;

  // the hall behind: dark, lights far off
  float3 c = float3(0.012, 0.004, 0.016) + float3(0.05, 0.01, 0.03) * exp(-dot(p * float2(0.4, 0.8), p * float2(0.4, 0.8)));
  {
    float2 g = p * 3.2 + float2(t * 0.01, 0.0);
    float2 id = floor(g);
    float h = hash21(id + 2.0);
    float d = length(fract(g) - 0.5 - (hash22(id + 6.0) - 0.5) * 0.5);
    c += pal(h, float3(0.6), float3(0.4), float3(1.0), float3(0.0, 0.33, 0.67)) * smoothstep(0.20, 0.14, d) * step(0.55, h) * 0.035 * (0.6 + 0.4 * sin(t * (0.5 + h) + h * 30.0));
  }

  // the cabinet: red lacquer, a gold edge
  float cab = rbox(p, float2(-0.25, -0.02), float2(1.68, 0.94), 0.06);
  float3 body = mix(float3(0.16, 0.006, 0.012), float3(0.42, 0.020, 0.035), smoothstep(-1.0, 1.0, p.y)) * (0.85 + 0.25 * vnoise(p * float2(3.0, 60.0)));
  body += float3(0.9, 0.35, 0.25) * 0.10 * smoothstep(0.30, 0.0, abs(p.x * 0.4 + p.y - 0.55));
  c = mix(c * (1.0 - 0.5 * smoothstep(0.12, 0.0, cab)), body, smoothstep(px, -px, cab));
  float3 gold = float3(0.95, 0.66, 0.18) * (0.55 + 0.6 * pow(abs(sin(p.x * 2.6 + p.y * 3.4 + 0.6)), 2.0));
  c = mix(c, gold, smoothstep(px, -px, abs(cab + 0.022) - 0.012));

  // The stele that stands by the road into the town, on top of the machine: a white lit field in the shape of a long
  // diamond on two posts, yellow lamps round it; across its upper edge seven white discs with WELCOME in red, over them
  // a red star; on the field "to Fabulous" in a blue hand, LAS VEGAS in red, NEVADA in blue. When the jackpot is won,
  // LAS VEGAS gives way to JACKPOT and the lamps run fast.
  {
    const float W = 1.00, H = 0.270;
    float2 sd = p - float2(-0.25, 0.610);
    for (int i = 0; i < 2; i++) {                                       // the two posts, white, down into the machine
      float post = max(abs(sd.x - (i == 0 ? -0.42 : 0.42)) - 0.030, abs(sd.y + 0.22) - 0.16);
      c = mix(c, float3(0.86, 0.86, 0.84) * (0.55 + 0.5 * smoothstep(0.03, -0.03, sd.x - (i == 0 ? -0.42 : 0.42))), smoothstep(px, -px, post));
    }
    float shape = pow(abs(sd.x) / W, 1.22) + pow(abs(sd.y) / H, 1.22);
    float edge = (shape - 1.0) * 0.15;                                  // near enough a distance, close to the edge
    c *= 1.0 - 0.5 * smoothstep(0.07, 0.0, edge) * step(0.0, edge);
    float hum = 0.94 + 0.06 * sin(t * 31.0) * sin(t * 4.3);
    float3 board = float3(0.94, 0.93, 0.87) * (0.82 + 0.18 * smoothstep(1.0, 0.2, shape)) * hum;
    board = mix(board, float3(0.03, 0.10, 0.50), smoothstep(px, -px, abs(edge + 0.046) - 0.004));
    // the lamps round the edge
    float ang = atan2(sd.y / H, sd.x / W);
    float n = floor(ang / 6.28318 * 44.0 + 0.5);
    float la = n / 44.0 * 6.28318;
    float2 lp = float2(W * sign(cos(la)) * pow(abs(cos(la)), 2.0 / 1.22), H * sign(sin(la)) * pow(abs(sin(la)), 2.0 / 1.22)) * 0.935;
    float ld = length(sd - lp);
    float run = fmod(n + floor(t * (jackpot ? 12.0 : 4.0)) + 440.0, 3.0) < 0.5 ? 1.0 : 0.30;
    // to Fabulous / LAS VEGAS or JACKPOT / NEVADA
    board = mix(board, float3(0.03, 0.12, 0.62), banner(font, 3, (sd - float2(0.0, 0.085)) / 0.110, 0.0));
    float2 lq = (sd - float2(0.0, -0.030)) / 0.168;
    float word = jackpot ? banner(font, 1, lq, 0.0) : banner(font, 0, lq, 0.0);
    float3 red = jackpot ? mix(float3(0.80, 0.03, 0.04), float3(1.0, 0.70, 0.05), step(0.5, fract(t * 2.5))) : float3(0.80, 0.03, 0.04);
    board = mix(board, red, word);
    board = mix(board, float3(0.03, 0.12, 0.62), banner(font, 4, (sd - float2(0.0, -0.150)) / 0.060, 0.0));
    c = mix(c, board, smoothstep(px, -px, edge));
    c = mix(c, float3(1.0, 0.85, 0.30) * (0.30 + 1.1 * run), smoothstep(0.017 + px, 0.017 - px, ld));
    c += float3(1.0, 0.75, 0.25) * run * 0.0004 / (ld * ld + 0.0010) * exp(-ld * ld * 120.0);
    // WELCOME: seven discs across the upper edge
    float wk = clamp(floor(sd.x / 0.122 + 0.5), -3.0, 3.0);
    float2 wd = float2(sd.x - wk * 0.122, sd.y - 0.205);
    float disc = length(wd) - 0.054;
    c = mix(c * (1.0 - 0.35 * smoothstep(0.03, 0.0, disc)), float3(0.97, 0.97, 0.94) * hum, smoothstep(px, -px, disc));
    c = mix(c, float3(0.30, 0.30, 0.34), smoothstep(px, -px, abs(disc) - 0.003));
    c = mix(c, float3(0.80, 0.03, 0.04), banner(font, 2, float2(sd.x, sd.y - 0.205) / 0.122, 0.0) * step(disc, 0.0));
    // the star over them: eight points, red, a white edge, and it flickers
    float2 st = sd - float2(0.0, 0.325);
    float sa = atan2(st.y, st.x), sr = length(st);
    float sdist = sr - 0.072 * (0.46 + 0.54 * pow(abs(cos(sa * 4.0)), 1.6));
    c = mix(c, float3(1.0), smoothstep(px, -px, sdist - 0.010));
    c = mix(c, float3(0.85, 0.03, 0.04) * (0.8 + 0.4 * sin(t * 3.0)), smoothstep(px, -px, sdist));
    c += float3(1.0, 0.25, 0.15) * 0.0008 / (sr * sr + 0.004) * exp(-sr * sr * 30.0);
  }

  // the window and its four reels
  const float winTop = 0.20, winBot = -0.52;
  float win = rbox(p, float2(-0.25, -0.16), float2(1.60, 0.39), 0.035);
  c = mix(c, gold * 0.9, smoothstep(px, -px, abs(win) - 0.020));
  c = mix(c, float3(0.004, 0.002, 0.002), smoothstep(px, -px, win + 0.020));
  float left[4] = { -1.8125, -1.0625, -0.125, 0.625 };
  for (int i = 0; i < 4; i++) {
    float cx = left[i] + 0.34375;
    float ax = (p.x - cx) / 0.34375;
    if (abs(ax) > 1.0 || p.y > winTop || p.y < winBot) continue;
    // where this reel is: a place on its strip of ten digits
    float stop = pull + 1.0 + 0.45 * float(i);
    float tau = stop - sec;
    float span = stop - pull;
    float turns = 30.0 + fmod(float(to[i] - from[i]) + 20.0, 10.0);                    // three times round, and on to the digit
    float pos = float(to[i]), speed = 0.0;
    if (tau > 0.0) {
      float k = pow(clamp(tau / span, 0.0, 1.0), 1.7);
      pos = float(to[i]) - turns * k;
      speed = turns * 1.7 * pow(clamp(tau / span, 0.0, 1.0), 0.7) / span;               // digits a second
    } else {
      pos += 0.10 * exp(tau * 9.0) * sin(-tau * 30.0) * step(-1.0, tau);                // it strikes its stop and rocks
    }
    // the reel is a drum: the strip bends away above and below
    float v = (p.y - (winTop + winBot) * 0.5) / ((winTop - winBot) * 0.5);
    float phi = asin(clamp(v * 0.94, -1.0, 1.0));
    float strip = pos - phi / 1.45;                                                    // a digit takes about 83 degrees of the drum
    float n = floor(strip + 0.5), f = strip - n;
    int digit = int(fmod(n + 100.0, 10.0));
    float em = 0.52;
    float2 q = float2(ax * 0.34375, -f * 0.555) / em;
    float blur = min(speed * 0.10, 3.6);
    float ink = glyph(font, digit, q, blur);
    float smear = min(speed * 0.012, 0.16);                                             // a turning reel smears its digits up and down
    ink = (ink + glyph(font, digit, q + float2(0.0, smear), blur) + glyph(font, digit, q - float2(0.0, smear), blur)) / 3.0;
    float edge = glyph(font, digit, q, 2.2) * (1.0 - smoothstep(1.0, 4.0, speed));
    float3 ivory = float3(0.90, 0.86, 0.74) * (0.90 + 0.10 * vnoise(float2(ax * 30.0, strip * 40.0)));
    ivory *= 1.0 - 0.35 * smoothstep(0.42, 0.50, abs(f));                               // the line between two digits
    float3 reel = mix(ivory, float3(0.82, 0.55, 0.10), smoothstep(0.10, 0.40, edge) * (1.0 - smoothstep(0.35, 0.65, ink)));      // a gold rim to the digit
    reel = mix(reel, float3(0.70, 0.020, 0.030), smoothstep(0.35, 0.65, ink));
    reel *= pow(max(cos(phi), 0.0), 0.75) * (0.86 + 0.20 * smoothstep(1.0, -1.0, ax));  // the drum's own shade
    reel += float3(1.0) * 0.10 * exp(-pow((v - 0.55) * 5.0, 2.0));                      // the glass in front
    c = mix(c, reel, smoothstep(1.0, 0.97, abs(ax)));
  }
  // the pay line, and the lamps between the hours and the minutes
  float line = abs(p.y + 0.16) - 0.006;
  c = mix(c, float3(0.9, 0.05, 0.03), smoothstep(px, -px, line) * step(abs(p.x + 0.25), 1.60) * 0.55);
  float arrow = max(abs(p.y + 0.16) - (0.06 - (abs(p.x + 0.25) - 1.52) * 1.2), 1.52 - abs(p.x + 0.25));
  c = mix(c, float3(1.0, 0.75, 0.15), smoothstep(px, -px, arrow) * step(abs(p.x + 0.25), 1.60));
  float colon = length(float2(p.x + 0.25, abs(p.y + 0.16) - 0.13)) - 0.045;
  float cOn = showTime ? 0.55 + 0.45 * cos(fract(sec) * 6.28318) : 0.15;
  c = mix(c, float3(1.0, 0.60, 0.10) * (0.25 + 1.1 * cOn), smoothstep(px, -px, colon));
  c += float3(1.0, 0.50, 0.05) * 0.0010 * cOn / (colon * colon + 0.004) * step(abs(p.x + 0.25), 0.16);

  // the running lamps round the sign and the window
  float idx;
  float top1 = lamps(p.x + 0.25, p.y - 5.0, 0.115, idx);              // the sign has its own lamps now; this row is out of sight
  float chase = fmod(idx + floor(t * (jackpot ? 12.0 : 5.0)) + 300.0, 3.0) < 0.5 ? 1.0 : 0.22;
  float l1 = top1, k1 = chase;
  float d2 = lamps(p.x + 0.25, p.y - 0.290, 0.115, idx);
  float k2 = fmod(idx - floor(t * (jackpot ? 12.0 : 5.0)) + 300.0, 3.0) < 0.5 ? 1.0 : 0.22;
  float d3 = lamps(p.x + 0.25, p.y + 0.635, 0.115, idx);
  float k3 = fmod(idx + floor(t * (jackpot ? 12.0 : 5.0)) + 301.0, 3.0) < 0.5 ? 1.0 : 0.22;
  float inRow = step(abs(p.x + 0.25), 1.62);
  float3 warm = float3(1.0, 0.72, 0.22);
  c = mix(c, warm * (0.25 + 1.2 * k1), smoothstep(0.024 + px, 0.024 - px, l1) * inRow);
  c = mix(c, warm * (0.25 + 1.2 * k2), smoothstep(0.024 + px, 0.024 - px, d2) * inRow);
  c = mix(c, warm * (0.25 + 1.2 * k3), smoothstep(0.024 + px, 0.024 - px, d3) * inRow);
  c += warm * inRow * (k1 * 0.0007 / (l1 * l1 + 0.0015) * exp(-l1 * l1 * 90.0) + k2 * 0.0007 / (d2 * d2 + 0.0015) * exp(-d2 * d2 * 90.0) + k3 * 0.0007 / (d3 * d3 + 0.0015) * exp(-d3 * d3 * 90.0));

  // below: the day and the date in amber, and a lamp for every five seconds
  float tray = rbox(p, float2(-0.25, -0.80), float2(1.56, 0.115), 0.025);
  c = mix(c, float3(0.006, 0.003, 0.004), smoothstep(px, -px, tray));
  c = mix(c, gold * 0.8, smoothstep(px, -px, abs(tray) - 0.008));
  // WED 30 DEC, as on the panel
  float words = flapWord(font, 1, (p - float2(-1.42, -0.80)) / 0.118) + flapWord(font, 0, (p - float2(-0.66, -0.80)) / 0.118);
  float2 nq = (p - float2(-1.04, -0.80)) / 0.150;
  words += glyph(font, day / 10, nq + float2(0.30, 0.0), 0.0) + glyph(font, day % 10, nq - float2(0.30, 0.0), 0.0);
  c += float3(1.0, 0.36, 0.05) * clamp(words, 0.0, 1.0) * 1.25 * step(p.x, -0.42);
  float li;
  float ld = lamps(p.x + 0.20 - 0.0575, p.y + 0.80, 0.115, li);
  if (li >= 0.0 && li < 12.0) {
    float lit = li < floor(sec / 5.0) + 1.0 ? 1.0 : 0.0;
    float3 lc = float3(0.10, 1.0, 0.22) * (0.10 + 1.15 * lit);
    c = mix(c, lc, smoothstep(0.032 + px, 0.032 - px, max(abs(p.x + 0.20 - 0.0575 - li * 0.115), abs(p.y + 0.80)) - 0.004));
    c += float3(0.10, 1.0, 0.22) * lit * 0.0006 / (ld * ld + 0.002);
  }

  // the lever: it goes down a little before a spin and springs back
  float since = sec - pull;
  float down = smoothstep(-0.65, -0.05, since) * (1.0 - smoothstep(0.05, 0.55, since)) + 0.10 * sin(since * 22.0) * exp(-max(since - 0.55, 0.0) * 6.0) * step(0.55, since) * step(since, 1.6);
  float2 pivot = float2(1.62, -0.30);
  float ang = mix(0.22, 1.75, clamp(down, 0.0, 1.0));                                   // from nearly upright to down
  float2 tip = pivot + 0.78 * float2(sin(ang) * 0.35 + 0.10, cos(ang));
  float housing = rbox(p, pivot + float2(-0.02, -0.02), float2(0.13, 0.22), 0.04);
  c = mix(c, float3(0.40, 0.42, 0.46) * (0.45 + 0.7 * smoothstep(0.10, -0.10, p.x - pivot.x)), smoothstep(px, -px, housing));
  float arm = sdSeg(p, pivot, tip) - 0.030;
  float along = clamp(dot(p - pivot, tip - pivot) / dot(tip - pivot, tip - pivot), 0.0, 1.0);
  float2 across = p - (pivot + (tip - pivot) * along);
  c = mix(c, float3(0.78, 0.80, 0.84) * (0.35 + 0.85 * smoothstep(0.030, -0.030, across.x - across.y)), smoothstep(px, -px, arm));
  float2 bd = p - tip;
  float ball = length(bd) - 0.115;
  float3 red = float3(0.80, 0.02, 0.03) * (0.35 + 0.80 * smoothstep(0.14, -0.10, bd.x - bd.y)) + float3(1.0) * 0.55 * smoothstep(0.045, 0.0, length(bd - float2(-0.040, 0.045)));
  c = mix(c * (1.0 - 0.4 * smoothstep(0.16, 0.10, length(bd - float2(0.03, -0.04)))), red, smoothstep(px, -px, ball));

  // coins: after every pull, and all through a jackpot
  float rain = max(smoothstep(0.0, 0.3, since) * (1.0 - smoothstep(1.6, 2.6, since)), jackpot ? 1.0 : 0.0);
  if (rain > 0.01) {
    for (int k = 0; k < 3; k++) {
      float fk = float(k);
      float sc = 8.0 + 3.0 * fk;
      float2 g = float2(p.x * sc + fk * 3.3, (p.y + t * (1.5 + 0.5 * fk)) * sc * 0.7);
      float2 id = floor(g);
      float h = hash21(id + fk * 9.0);
      if (h < (jackpot ? 0.72 : 0.90)) continue;
      float2 d = fract(g) - 0.5 - (hash22(id + 3.0) - 0.5) * 0.5;
      float spin = cos(t * (5.0 + 6.0 * h) + h * 40.0);
      float coin = length(float2(d.x / max(abs(spin), 0.12), d.y * 0.7)) - 0.22;
      float3 cc = float3(1.0, 0.72, 0.16) * (0.45 + 0.75 * abs(spin)) + float3(1.0) * 0.4 * smoothstep(0.08, 0.0, length(d - float2(-0.05, 0.08)));
      cc = mix(cc, float3(0.60, 0.36, 0.05), smoothstep(0.02, -0.02, abs(coin + 0.06) - 0.012));
      c = mix(c, cc, smoothstep(0.03, -0.03, coin) * rain);
    }
  }
  c *= 1.0 - 0.22 * dot(p * float2(0.42, 0.75), p * float2(0.42, 0.75));
  return c;
}