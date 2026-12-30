// @id corridor_clock
// @name.en Corridor clock
// @name.ru Часы-коридор
// @clock none
// Is the cell a wall. The way is two cells wide and runs on for ever; here and there a recess opens in a side wall.
static bool solid(float2 cell) {
  if (cell.y == 0.0 || cell.y == -1.0) return false;
  // (whole numbers only, so the app can know the same walls: `PanelPlayer.corridorSolid`)
  if (cell.y == 1.0 || cell.y == -2.0) return fmod(cell.x + 8000.0, 8.0) < 4.0 || fmod(cell.x * 3.0 + cell.y + 24002.0, 7.0) >= 2.0;
  return true;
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
    c *= 1.0 - 0.30 * dot(p * float2(0.40, 0.70), p * float2(0.40, 0.70));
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
        int a = k == 0 ? ss : int(u.cal.z + 0.5);
        for (int j = 0; j < 2; j++) {
          float2 q = (p - float2(cx + (float(j) - 0.5) * 0.19 - (k == 2 ? 0.17 : 0.0), cy)) / em;
          int dgt = j == 0 ? a / 10 : a % 10;
          ink += glyph(font, dgt, q, 0.0); halo += glyph(font, dgt, q, 3.0);
        }
        if (k == 2) ink += flapWord(font, 0, (p - float2(cx + 0.18, cy)) / 0.105) * 0.9;        // the month beside the day
      }
    }
    c += red * (clamp(ink, 0.0, 1.0) * 1.5 + halo * 0.35);
  }
  return c;
}