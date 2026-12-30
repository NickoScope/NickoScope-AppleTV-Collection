// @id corridor_clock
// @level 3
// @name.en Corridor clock
// @name.ru Часы-коридор
// @clock none
// Is the cell a wall. The way is two cells wide and runs on for ever; here and there a recess opens in a side wall.
static bool solid(float2 cell) {
  if (cell.y == 0.0 || cell.y == -1.0 || cell.y == 8.0 || cell.y == 9.0 || cell.y == -9.0 || cell.y == -10.0) return false;
  float m16 = fmod(cell.x + 16000.0, 16.0);
  if ((m16 == 5.0 || m16 == 6.0) && cell.y > -9.0 && cell.y < 8.0) {     // a cross way: to the north, to the south, or both
    float k = fmod(floor((cell.x + 16000.0) / 16.0) * 5.0 + 1.0, 3.0);
    if (k == 0.0 || (k == 1.0 && cell.y > 0.0) || (k == 2.0 && cell.y < -1.0)) return false;
  }
  // (whole numbers only, so the app can know the same walls: `PanelPlayer.corridorSolid`)
  if (cell.y == 1.0 || cell.y == -2.0) return fmod(cell.x + 8000.0, 8.0) < 4.0 || fmod(cell.x * 3.0 + cell.y + 24002.0, 7.0) >= 2.0;
  return true;
}

// A creature of the station where it stands. q is in metres from the point at eye height straight before it (x across,
// y up; the floor is at -0.5). kind 1 the watcher, 2 the crawler, 3 the sentinel. state 0 or more: seconds since it was
// struck; below 0: how far it has fallen apart. Returns its colour, and in a how much of the point it covers.
static float4 creature(float2 q, int kind, float state, float t, float seed) {
  const float e = 0.006;
  float3 col = float3(0.0);
  float a = 0.0;
  if (kind == 1) {
    float2 b = q - float2(0.0, 0.06 + 0.05 * sin(t * 2.6 + seed));
    float r = length(b);
    a = smoothstep(e, -e, r - 0.19);
    col = float3(0.17, 0.19, 0.23) * (0.40 + 1.0 * smoothstep(0.26, -0.22, b.x * 0.5 - b.y));
    col *= 1.0 - 0.55 * smoothstep(0.012, 0.004, abs(r - 0.140));
    float2 le = b - float2(0.025 * sin(t * 0.9 + seed), -0.01);
    float lens = length(le);
    col = mix(col, float3(0.010), smoothstep(0.098, 0.088, lens));
    col = mix(col, float3(0.15, 0.95, 1.00) * (0.35 + 1.5 * smoothstep(0.078, 0.02, lens)), smoothstep(0.080, 0.072, lens));
    col = mix(col, float3(0.0, 0.02, 0.03), smoothstep(0.030, 0.023, lens));
    col += float3(1.0) * smoothstep(0.014, 0.006, length(le - float2(-0.030, 0.032)));
    float ant = min(sdSeg(b, float2(-0.08, 0.17), float2(-0.15, 0.34)), sdSeg(b, float2(0.08, 0.17), float2(0.15, 0.34))) - 0.008;
    float aa = smoothstep(e, -e, ant) * (1.0 - a);
    col = mix(col, float3(0.10, 0.11, 0.13), aa);
    a = max(a, aa);
    float tip = min(length(b - float2(-0.15, 0.34)), length(b - float2(0.15, 0.34)));
    float blink = step(0.5, fract(t * 1.3 + seed));
    float tg = exp(-tip * tip / 0.0006) * blink;
    col = mix(col, float3(1.00, 0.15, 0.08) * 2.0, tg);
    a = max(a, tg);
    float jet = exp(-(b.x * b.x * 90.0 + pow(b.y + 0.25, 2.0) * 260.0)) * (0.7 + 0.3 * sin(t * 30.0 + seed));
    col = mix(col, float3(0.30, 0.80, 1.00) * 1.6, jet * (1.0 - a));
    a = max(a, jet * 0.8);
  } else if (kind == 2) {
    float gait = t * 7.0 + seed;
    float2 b = q - float2(0.0, -0.355 + 0.012 * sin(gait * 2.0));
    float legs = 9.0;
    for (int k = 0; k < 3; k++) {
      float fk = float(k);
      for (int sgn = -1; sgn <= 1; sgn += 2) {
        float fs = float(sgn);
        float lift = max(sin(gait + fk * 2.1 + (fs > 0.0 ? 3.14 : 0.0)), 0.0);
        float2 hip = float2(fs * 0.10, -0.36 + 0.02 * (1.0 - fk));
        float2 knee = float2(fs * (0.24 + 0.03 * fk), -0.27 + 0.05 * lift + 0.02 * fk);
        float2 foot = float2(fs * (0.33 + 0.02 * fk) + 0.03 * cos(gait + fk * 2.1), -0.495 + 0.05 * lift);
        legs = min(legs, min(sdSeg(q, hip, knee), sdSeg(q, knee, foot)) - 0.012);
      }
    }
    float la = smoothstep(e, -e, legs);
    col = float3(0.060, 0.045, 0.040);
    a = la;
    float body = length(b * float2(1.0, 1.85)) - 0.205;
    float ba = smoothstep(e, -e, body);
    float3 shell = float3(0.34, 0.13, 0.04) * (0.40 + 0.95 * smoothstep(0.12, -0.10, -b.y + b.x * 0.3));
    shell *= 0.72 + 0.28 * step(0.22, fract(b.x * 13.0 + 0.5));                  // the plates of its back
    shell *= 1.0 - 0.5 * smoothstep(-0.03, -0.09, b.y);
    float eyes = min(length(b - float2(-0.07, -0.02)), length(b - float2(0.07, -0.02)));
    shell = mix(shell, float3(1.00, 0.25, 0.05) * (1.4 + 0.6 * sin(t * 9.0 + seed)), smoothstep(0.030, 0.020, eyes));
    col = mix(col, shell, ba);
    a = max(a, ba);
  } else {
    float sway = 0.025 * sin(t * 1.3 + seed);
    float up = clamp((q.y + 0.5) / 0.70, 0.0, 1.0);
    float bx = q.x - sway * up;
    float hem = 0.025 * sin(q.x * 42.0 + t * 3.0) + 0.012 * sin(q.x * 91.0 - t * 5.0);
    float body = max(abs(bx) - mix(0.215, 0.125, up), max(q.y - 0.20, -0.47 - q.y + hem));
    float head = length(float2(bx, q.y - 0.275)) - 0.105;
    float d = min(body, head);
    a = smoothstep(e, -e, d);
    col = float3(0.065, 0.030, 0.115) * (0.55 + 0.45 * sin(bx * 55.0 + 1.0)) * (0.6 + 0.6 * up);
    col *= 0.82 + 0.18 * step(0.5, fract(q.y * 38.0 - t * 2.0));                 // it is not quite solid: lines run up it
    col += float3(0.55, 0.20, 1.00) * 0.9 * smoothstep(-0.030, 0.0, d);          // its edge glows
    float visor = max(abs(bx) - 0.070, abs(q.y - 0.280) - 0.011);
    col = mix(col, float3(1.00, 0.20, 0.70) * (1.6 + 0.6 * sin(t * 5.0 + seed)), smoothstep(0.004, -0.004, visor));
    col += float3(1.00, 0.20, 0.70) * 0.5 * exp(-pow((q.y - 0.28) / 0.05, 2.0) - bx * bx * 60.0) * a;
  }
  if (state >= 0.0) col = mix(col, float3(1.0), 0.85 * exp(-state * 9.0));
  else {
    float k = -state;
    a *= step(k, hash21(floor(q * 34.0) + seed));
    col = mix(col, float3(1.00, 0.75, 0.40), 0.6) * (1.0 + 2.5 * k);
  }
  return float4(col, a);
}

static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float fit = min(1.0, u.size.x / u.size.y / 2.0);
  p /= fit;
  float px = 2.0 / (u.size.y * fit);
  float t = u.time;
  int hh = int(floor(u.hour)), mm = int(floor(u.minute)), ss = int(floor(u.second));
  const float bar = -0.70;                                             // the bar begins here
  float3 c;
  // While the remote has the walk it is a search for the time: a digit shows only once it is found.
  bool play = u.ctl.w > 0.5;
  int found = play ? int(u.ctl.w + 0.5) - 1 : 15;
  int now4[4] = { hh / 10, hh % 10, mm / 10, mm % 10 };
  float3 hue[4] = { float3(1.00, 0.10, 0.10), float3(1.00, 0.62, 0.05), float3(0.10, 0.95, 0.30), float3(0.15, 0.55, 1.00) };

  if (p.y > bar) {
    // the walker: forward at a walking pace, a sway to the step, the head turning a little
    float2 eye = float2(t * 1.35, 0.0 + 0.28 * sin(t * 0.23));
    float look = 0.16 * sin(t * 0.31) + 0.05 * sin(t * 0.83);
    float bob = 0.018 * sin(t * 5.4);
    if (u.ctl.w > 0.5) {                                               // the remote has the walk
      eye = u.ctl.xy;
      look = u.ctl.z;
      bob = 0.018 * sin((eye.x + eye.y) * 4.0);
    }
    float horizon = (bar + 1.0) * 0.5 + bob;
    float sx = p.x / 1.15, sy = (p.y - horizon) / 1.15;
    float2 dir = normalize(float2(cos(look), sin(look)) + float2(-sin(look), cos(look)) * sx);
    // step from cell to cell until a wall
    float2 cell = floor(eye);
    float2 stepv = float2(dir.x < 0.0 ? -1.0 : 1.0, dir.y < 0.0 ? -1.0 : 1.0);
    float2 inv = 1.0 / max(abs(dir), 1e-4);
    float2 side = (stepv * (cell - eye) + 0.5 + stepv * 0.5) * inv;
    float dist = 0.0;
    bool ySide = false, hit = false;
    for (int i = 0; i < 30; i++) {
      if (side.x < side.y) { dist = side.x; side.x += inv.x; cell.x += stepv.x; ySide = false; }
      else { dist = side.y; side.y += inv.y; cell.y += stepv.y; ySide = true; }
      if (solid(cell)) { hit = true; break; }
    }
    float fwd = dot(dir, float2(cos(look), sin(look)));
    float depth = dist * fwd;                                          // straight ahead, so walls stand straight
    float halfH = 0.5 / max(depth, 0.02);
    float fog = exp(-depth * 0.13);
    if (hit && abs(sy) < halfH) {
      // the wall: where on it, and what kind
      float2 at = eye + dir * dist;
      float along = ySide ? at.x : at.y;
      float wu = fract(along), wv = sy / halfH * 0.5 + 0.5;            // 0 the floor, 1 the ceiling
      float kind = hash21(cell + 3.0);
      float3 steel = float3(0.105, 0.115, 0.125) * (0.75 + 0.45 * vnoise(float2(along * 9.0, wv * 9.0))) * (0.85 + 0.3 * vnoise(float2(along * 60.0, wv * 2.0)));
      float seam = min(min(wu, 1.0 - wu), min(abs(wv - 0.5), min(wv, 1.0 - wv)));
      float3 w = steel * (0.55 + 0.45 * smoothstep(0.0, 0.03, seam));
      float2 rv = abs(fract(float2(wu, wv) * float2(4.0, 4.0)) - 0.5);
      w += float3(0.10) * smoothstep(0.09, 0.05, length(rv)) * step(seam, 0.11);                 // rivets along the seams
      if (kind > 0.80) {                                               // a band of black and yellow at the foot
        float band = step(wv, 0.17) * step(0.5, fract((wu + wv) * 6.0));
        w = mix(w, float3(0.75, 0.52, 0.02), band);
      } else if (kind > 0.62) {                                        // a board of small lamps, some of them winking
        float2 g = float2(wu * 10.0, wv * 12.0);
        float2 id = floor(g);
        float on = step(0.55, hash21(id + cell * 7.0)) * step(0.5, fract(t * (0.4 + hash21(id) * 1.3) + hash21(id + 5.0)));
        float lamp = smoothstep(0.30, 0.18, length(fract(g) - 0.5)) * step(0.30, wv) * step(wv, 0.75) * step(0.2, wu) * step(wu, 0.8);
        w = mix(w, float3(0.004), step(0.28, wv) * step(wv, 0.77) * step(0.18, wu) * step(wu, 0.82));
        w += mix(float3(0.05, 0.9, 0.25), float3(0.95, 0.20, 0.05), step(0.7, hash21(id + 9.0))) * lamp * on * 1.2;
      } else if (kind < 0.16) {                                        // a strip of light from floor to ceiling
        float strip = smoothstep(0.10, 0.04, abs(wu - 0.5));
        w += float3(0.35, 0.75, 1.00) * strip * (0.85 + 0.15 * sin(t * 9.0 + cell.x));
      }
      // the time, on the side walls: four cells in every eight carry a digit each
      float slot = fmod(cell.x + 800.0, 8.0);
      if (ySide && slot < 4.0 && (cell.y == 1.0 || cell.y == -2.0)) {
        int which = cell.y == 1.0 ? 3 - int(slot) : int(slot);         // read from left to right on either hand
        float ux = cell.y == 1.0 ? 1.0 - wu : wu;
        int v[4] = { hh / 10, hh % 10, mm / 10, mm % 10 };
        float2 q = float2((ux - 0.5) * 1.0, (wv - 0.52) * 1.0) / 0.62;
        bool have = ((found >> which) & 1) == 1;
        float d = (have ? sdDigit(q, v[which]) : sdSeg(q, float2(-0.16, 0.0), float2(0.16, 0.0))) * 0.62;      // not found yet: a dash
        float plate = step(0.12, wv) * step(wv, 0.92) * step(0.08, ux) * step(ux, 0.92);
        w = mix(w, float3(0.006, 0.004, 0.004), plate);
        float3 glow = have ? float3(1.00, 0.16, 0.03) : float3(0.30, 0.05, 0.02);
        w += glow * (smoothstep(0.045, 0.030, d) * 1.6 + 0.0016 / (d * d + 0.0040)) * plate;
        if (which == 1) w += glow * smoothstep(0.035, 0.022, length(float2(ux - 0.97, abs(wv - 0.52) - 0.12))) * 1.5 * (0.5 + 0.5 * cos(fract(u.second) * 6.28318));
      }
      float lamp = 0.45 + 0.55 * exp(-pow(fract(at.x / 3.0 + 0.5) - 0.5, 2.0) * 30.0);           // the ceiling lamps' pools
      c = w * (ySide ? 1.0 : 0.72) * lamp * 1.6 * fog;
    } else {
      depth = 0.5 / max(abs(sy), 1e-3);                                // how far the floor or ceiling is here, straight ahead
      // the floor or the ceiling, by the row
      float rowDist = 0.5 / max(abs(sy), 1e-3) / max(fwd, 0.2);
      float2 at = eye + dir * rowDist;
      float f = exp(-rowDist * fwd * 0.13);
      float lamp = 0.35 + 0.65 * exp(-pow(fract(at.x / 3.0 + 0.5) - 0.5, 2.0) * 30.0);
      float3 spill = float3(0.0);                                      // a digit not yet found lights the floor and ceiling by its recess
      if (play) for (int i = 0; i < 4; i++) {
        if (((found >> i) & 1) == 1) continue;
        float2 tk = i == 0 ? u.tokA.xy : (i == 1 ? u.tokA.zw : (i == 2 ? u.tokB.xy : u.tokB.zw));
        spill += hue[i] * 0.045 / (dot(at - tk, at - tk) + 0.30) * (0.8 + 0.2 * sin(t * 4.0 + float(i)));
      }
      if (sy < 0.0) {
        float2 tile = abs(fract(at) - 0.5);
        float3 fl = float3(0.075, 0.070, 0.065) * (0.7 + 0.5 * vnoise(at * 14.0)) * (0.55 + 0.45 * smoothstep(0.50, 0.47, max(tile.x, tile.y)));
        fl = mix(fl, float3(0.60, 0.42, 0.02) * 0.5, step(0.5, fract(at.x * 2.0 + at.y * 2.0)) * step(abs(abs(at.y + 0.0) - 0.93), 0.05));       // warning lines by the walls
        c = fl * lamp * 1.7 * f;
        c += float3(1.0, 0.16, 0.03) * 0.02 * f * step(fmod(floor(at.x) + 800.0, 8.0), 3.5);     // the digits' red on the floor
      } else {
        float strip = smoothstep(0.16, 0.10, abs(fract(at.x / 3.0 + 0.5) - 0.5) * 3.0) * step(abs(at.y + 0.0), 0.55);
        float3 ce = float3(0.045, 0.048, 0.055) * (0.7 + 0.5 * vnoise(at * 8.0)) + float3(0.85, 0.92, 1.0) * strip * 1.6;
        c = ce * (0.6 + 0.6 * lamp) * f;
      }
      c += spill * f;
    }
    c += float3(0.010, 0.012, 0.016) * (1.0 - fog);                    // the dark at the far end is not quite black
    // the digits still to be found: each floats in its recess, in its own colour, and turns its light
    if (play) {
      float2 ahead = float2(cos(look), sin(look)), right = float2(-sin(look), cos(look));
      for (int i = 0; i < 4; i++) {
        if (((found >> i) & 1) == 1) continue;
        float2 at = i == 0 ? u.tokA.xy : (i == 1 ? u.tokA.zw : (i == 2 ? u.tokB.xy : u.tokB.zw));
        float2 rel = at - eye;
        float z = dot(rel, ahead);
        if (z < 0.15 || z > depth + 0.05) continue;                    // behind the walker, or behind a wall
        float2 q = float2(sx - dot(rel, right) / z, sy - 0.03 * sin(t * 2.0 + float(i)) / z) * z / 0.30;
        float d = sdDigit(q, now4[i]) * 0.30;
        float ring = abs(length(q) - 0.95) * 0.30;
        float f2 = exp(-z * 0.10);
        c += hue[i] * (smoothstep(0.022, 0.012, d) * 1.8 + 0.0020 / (d * d + 0.0030) + smoothstep(0.012, 0.005, ring) * (0.6 + 0.4 * sin(t * 4.0)) + 0.10 * exp(-dot(q, q) * 1.2)) * f2;
      }
    }
    // the creatures of the station, each where it stands, the walls hiding what is behind them
    if (play) {
      float2 ahead = float2(cos(look), sin(look)), right = float2(-sin(look), cos(look));
      for (int i = 0; i < 4; i++) {
        float4 mob = i == 0 ? u.mobA : (i == 1 ? u.mobB : (i == 2 ? u.mobC : u.mobD));
        int kind = int(mob.z + 0.5);
        if (kind == 0) continue;
        float2 rel = mob.xy - eye;
        float z = dot(rel, ahead);
        if (z < 0.2 || z > depth + 0.05) continue;
        float2 q = float2(sx * z - dot(rel, right), sy * z);
        if (abs(q.x) > 0.52 || abs(q.y) > 0.56) continue;
        c *= 1.0 - 0.55 * exp(-(q.x * q.x * 22.0 + pow(q.y + 0.5, 2.0) * 500.0)) * step(mob.w, 8.9 + 1.0);      // its shadow on the floor
        float4 cr = creature(q, kind, mob.w, t, float(i) * 3.7);
        c = mix(c, cr.rgb * (0.35 + 0.65 * exp(-z * 0.13)) * 1.35, cr.a);
      }
      c += float3(0.20, 0.55, 0.65) * 0.22 * exp(-u.gun.x * 16.0);       // the shot lights the way
    }
    c *= 1.0 - 0.30 * dot(p * float2(0.40, 0.70), p * float2(0.40, 0.70));
    if (play) {
      // the sight, the shot's bolt, and the arc pistol in the walker's hand
      float shot = u.gun.x, kick = exp(-shot * 9.0), charge = 1.0 - exp(-shot * 2.5);
      float2 aim = float2(0.0, horizon);
      float ring = abs(length(p - aim) - 0.022);
      c += float3(0.45, 0.95, 1.00) * 0.55 * (smoothstep(0.004 + px, 0.004 - px, ring) + smoothstep(0.005 + px, 0.005 - px, length(p - aim)));
      float stride = (eye.x + eye.y) * 2.0;
      float2 org = float2(0.78 + 0.030 * sin(stride) + 0.020 * kick, bar - 0.035 + 0.014 * abs(cos(stride)) + 0.050 * kick);
      const float big = 1.55;
      float2 g = (p - org) / big;
      const float top = 0.40, lean = -0.52;
      float2 muzzle = org + float2(lean * (top + 0.02), top + 0.02) * big;
      float bolt = sdSeg(p, muzzle, aim);
      c += float3(0.55, 0.95, 1.00) * (1.6 * exp(-bolt * bolt / 0.00004) + 0.35 * exp(-bolt * bolt / 0.0016)) * exp(-shot * 13.0);
      float up = clamp(g.y / top, 0.0, 1.0);
      float xc = lean * g.y, w = mix(0.330, 0.135, up);
      float ax = (g.x - xc) / w;                                       // -1 its left edge, 1 its right
      // the hand and the grip, under the slide
      float2 hd = (g - float2(0.30, -0.03)) / float2(0.36, 0.21);
      float hand = dot(hd, hd) - 1.0;
      float3 glove = float3(0.050, 0.046, 0.042) * (0.6 + 0.8 * smoothstep(0.6, -0.8, hd.x + hd.y)) * (0.85 + 0.15 * step(0.5, fract(g.x * 26.0 + g.y * 9.0)));
      glove += float3(0.10, 0.30, 0.36) * 0.25 * charge * exp(-pow(length(g - float2(0.0, 0.10)) / 0.20, 2.0));
      c = mix(c, glove, smoothstep(0.03, -0.03, hand));
      float slide = max(abs(g.x - xc) - w, max(-g.y - 0.20, g.y - top));
      float3 metal = float3(0.115, 0.125, 0.145) * (0.55 + 0.75 * smoothstep(1.0, -1.0, ax)) * (0.80 + 0.30 * vnoise(float2(ax * 3.0, g.y * 60.0)));
      metal *= 1.0 - 0.28 * step(abs(ax), 0.86) * step(0.34, abs(ax)) * step(0.45, fract(g.y * 24.0)) * step(0.08, g.y) * step(g.y, 0.38);   // the ribs of its coil
      metal += float3(0.30) * smoothstep(0.10, 0.0, abs(ax + 0.90)) * 0.5;                                 // the lamps along its left edge
      float chan = smoothstep(0.26, 0.20, abs(ax)) * step(0.03, g.y) * step(g.y, top - 0.03);
      float flow = 0.55 + 0.45 * sin(g.y * 70.0 - t * 9.0);
      metal = mix(metal, float3(0.010, 0.020, 0.025) + float3(0.20, 0.90, 1.00) * (0.25 + 1.2 * charge * flow) * smoothstep(0.20, 0.0, abs(ax)), chan);
      float sights = max(abs(abs(ax) - 0.62) - 0.16, abs(g.y - 0.018) - 0.020);
      metal = mix(metal, float3(0.20, 0.21, 0.23), smoothstep(0.004, -0.004, sights));
      metal = mix(metal, float3(0.22, 0.23, 0.25), smoothstep(0.004, -0.004, max(abs(ax) - 0.20, abs(g.y - top + 0.012) - 0.014)));
      c = mix(c, metal, smoothstep(px, -px, slide));
      // its back plate, towards us: two screws and the gauge of its charge
      float2 bd = abs(g - float2(0.0, 0.045)) - float2(0.365, 0.050);
      float back = length(max(bd, 0.0)) + min(max(bd.x, bd.y), 0.0) - 0.012;
      float3 plate = float3(0.075, 0.082, 0.095) * (0.65 + 0.6 * smoothstep(-0.06, 0.06, g.y - 0.045)) * (0.85 + 0.25 * vnoise(g * float2(40.0, 9.0)));
      plate += float3(0.20) * smoothstep(0.020, 0.012, min(length(g - float2(-0.30, 0.045)), length(g - float2(0.30, 0.045))));
      float gauge = max(abs(g.x) - 0.17, abs(g.y - 0.045) - 0.016);
      plate = mix(plate, float3(0.004) + float3(0.20, 0.90, 1.00) * 1.3 * step((g.x + 0.17) / 0.34, charge) * step(0.25, fract(g.x * 30.0)), smoothstep(0.003, -0.003, gauge));
      c = mix(c, plate, smoothstep(px, -px, back));
      float2 md = (p - muzzle + float2(0.0, 0.02) * big) / (float2(0.135, 0.036) * big);
      c = mix(c, float3(0.004) + float3(0.20, 0.90, 1.00) * (0.3 + 0.9 * charge) * smoothstep(0.5, 1.0, length(md)), smoothstep(1.0 + 0.08, 1.0 - 0.08, length(md)) * step(g.y, top + 0.03));
      float mr = length(p - muzzle);
      float spoke = 0.5 + 0.5 * cos(atan2(p.y - muzzle.y, p.x - muzzle.x) * 6.0 + 1.0);
      c += float3(0.70, 0.97, 1.00) * (1.8 * exp(-mr * mr / 0.004) + 0.8 * exp(-mr * mr / 0.030) * spoke) * exp(-shot * 20.0);
      // a creature has reached the walker
      c = mix(c, float3(0.80, 0.03, 0.02), 0.50 * exp(-u.gun.z * 3.0) * (0.30 + 0.25 * dot(p, p)));
    }
  } else {
    // the bar: dark metal, three windows of red figures
    float v = (p.y - bar) / (-1.0 - bar);                              // 0 its upper edge, 1 the bottom
    c = float3(0.070, 0.072, 0.078) * (0.65 + 0.45 * vnoise(float2(p.x * 3.0, p.y * 300.0))) * (0.6 + 0.6 * smoothstep(0.0, 0.10, v) * smoothstep(1.0, 0.85, v));
    c += float3(0.30) * smoothstep(0.03, 0.0, v);
    float3 red = float3(1.00, 0.10, 0.02);
    float cy = (bar - 1.0) * 0.5;
    float ink = 0.0, halo = 0.0;
    for (int k = 0; k < 3; k++) {
      float cx = k == 0 ? -1.30 : (k == 1 ? 0.0 : 1.30);
      float2 hw = float2(k == 1 ? 0.52 : (k == 2 ? 0.40 : 0.30), 0.115);
      float2 d = abs(p - float2(cx, cy)) - hw;
      float win = max(d.x, d.y);
      c = mix(c, float3(0.004, 0.002, 0.002), smoothstep(px, -px, win));
      c += float3(0.22) * smoothstep(px * 2.0, 0.0, abs(win)) * step(p.y, cy);
      float em = 0.24;
      if (k == 1) {
        for (int j = 0; j < 4; j++) {
          float2 q = (p - float2(cx + (float(j) - 1.5) * 0.19 + (j < 2 ? -0.03 : 0.03), cy)) / em;
          if (((found >> j) & 1) == 1) { ink += glyph(font, now4[j], q, 0.0); halo += glyph(font, now4[j], q, 3.0); }
          else { ink += smoothstep(px, -px, max(abs(q.x) - 0.20, abs(q.y) - 0.035) * em) * (0.35 + 0.25 * sin(t * 3.0 + float(j))); }      // a dash where a digit is still to be found
        }
        ink += smoothstep(px, -px, length(float2(p.x - cx, abs(p.y - cy) - 0.045)) - 0.014) * (0.5 + 0.5 * cos(fract(u.second) * 6.28318));
      } else {
        int a = k == 0 ? ss : (play ? int(u.gun.y + 0.5) % 100 : int(u.cal.z + 0.5));      // while it is played: the creatures felled
        for (int j = 0; j < 2; j++) {
          float2 q = (p - float2(cx + (float(j) - 0.5) * 0.19 - (k == 2 ? 0.17 : 0.0), cy)) / em;
          int dgt = j == 0 ? a / 10 : a % 10;
          ink += glyph(font, dgt, q, 0.0); halo += glyph(font, dgt, q, 3.0);
        }
        if (k == 2 && !play) ink += flapWord(font, 0, (p - float2(cx + 0.18, cy)) / 0.105) * 0.9;        // the month beside the day
        if (k == 2 && play) ink += smoothstep(0.007 + px, 0.007 - px, abs(length(p - float2(cx + 0.18, cy)) - 0.045)) + smoothstep(0.012 + px, 0.012 - px, length(p - float2(cx + 0.18, cy)));
      }
    }
    c += red * (clamp(ink, 0.0, 1.0) * 1.5 + halo * 0.35);
  }
  return c;
}