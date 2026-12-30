// @id laser_clock
// @level 3
// @name.en Laser Clock
// @name.ru Лазерные часы
// @clock none
static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) {
  float t = u.time;
  float aspect = u.size.x / u.size.y;
  float2 b = float2(p.x * 3.2, p.y * 6.4);
  float row = floor(b.y);
  b.x += 0.5 * fmod(row, 2.0);
  float2 bid = float2(floor(b.x), row);
  float2 bf = fract(b);
  float mortar = smoothstep(0.0, 0.045, bf.x) * smoothstep(1.0, 0.955, bf.x) * smoothstep(0.0, 0.09, bf.y) * smoothstep(1.0, 0.91, bf.y);
  float grain = fbm3(p * 28.0 + bid * 3.7);
  float tone = 0.55 + 0.45 * hash21(bid);
  float3 brick = mix(float3(0.030, 0.014, 0.012), float3(0.085, 0.036, 0.026), tone) * (0.65 + 0.7 * grain);
  float3 c = mix(float3(0.010, 0.009, 0.010), brick, mortar);
  float lampY = 0.55 * exp(-pow((p.x + aspect * 0.55) * 0.9, 2.0)) * smoothstep(-1.0, 0.9, p.y);
  c *= 0.55 + 1.2 * lampY;
  float vig = smoothstep(2.1, 0.5, length(p * float2(0.75, 1.0)));
  c *= 0.35 + 0.65 * vig;

  float s = min(aspect * 0.42, 0.56);
  float2 q = p / s;
  q += 0.004 * float2(sin(t * 37.0 + q.y * 9.0), cos(t * 31.0 + q.x * 7.0));          // the hand of the beam is never still
  float colon = 0.5 + 0.5 * cos(u.second * 6.28318);
  float d = sdClock(q, u.hour, u.minute, 0.45 + 0.55 * smoothstep(0.2, 0.8, colon)) * s;
  float sweep = fract(t * 0.9 - (q.x + 2.0) * 0.21);                                  // where the beam is now along the writing
  float fresh = exp(-sweep * 4.0);
  float3 red = float3(1.0, 0.10, 0.08);
  float line = smoothstep(0.011, 0.004, d);
  float glow = 0.00035 / (d * d + 0.00012);
  c += red * (line * (0.75 + 0.9 * fresh) + glow * (0.35 + 0.5 * fresh)) * (0.9 + 0.1 * sin(t * 53.0));
  c += float3(1.0, 0.85, 0.8) * smoothstep(0.0035, 0.0, d) * (0.35 + 0.65 * fresh);
  c += red * 0.10 * exp(-d * 9.0) * (0.5 + 0.5 * grain);                              // the wall lit by it

  float2 e = float2(-aspect + 0.30, -0.86);                                           // the projector on the ground
  float body = smoothstep(0.012, 0.0, max(abs(p.x - e.x) - 0.07, abs(p.y - e.y) - 0.03));
  c = mix(c, float3(0.02, 0.02, 0.025), body);
  c += red * 0.004 / (dot(p - e - float2(0.07, 0.01), p - e - float2(0.07, 0.01)) + 0.0008);
  float secs = floor(u.second);
  float2 sq = (p - float2(0.0, -0.62)) / 0.13;
  float sd2 = min(sdDigit(sq - float2(-0.36, 0.0), int(secs) / 10), sdDigit(sq - float2(0.36, 0.0), int(secs) % 10)) * 0.13;
  c += float3(0.1, 1.0, 0.25) * (smoothstep(0.006, 0.002, sd2) * 0.8 + 0.00010 / (sd2 * sd2 + 0.00006));
  return c;
}