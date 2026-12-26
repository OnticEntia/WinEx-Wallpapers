// Orbits: an orrery that tells the time. Three bodies circle a small sun:
// the inner one goes round twice a day, like an hour hand, the middle one
// once an hour and the outer one once a minute. Twelve o'clock is at the top.

// One orbit: a faint ring, a body at `turn` round it and a trail behind
// the body. Returns how bright the pixel is: x for the ring and trail, y
// for the body itself.
float2 orbit(float2 p, float radius, float turn, float body, float soft)
{
    float from_ring = abs(length(p) - radius);
    float ring = wx_fill(from_ring - soft * 0.35, soft);
    // How far behind the body this part of the ring is, 0..1 of a turn.
    float behind = frac(turn - wx_turn(p, float2(0.0, 0.0)));
    float trail = exp(-behind * lerp(40.0, 3.0, opt_trail)) * (1.0 - behind) * wx_fill(from_ring - soft * 0.8, soft);
    float d = length(p - wx_hand(float2(0.0, 0.0), turn, radius));
    float disc = wx_fill(d - body, soft);
    float glow = exp(-d / (body * 2.5)) * 0.5;
    return float2(ring * 0.16 + trail * 0.6, disc + glow);
}

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float aspect = resolution.x / height_px;
    // opt_position is the place of the choice: 0 the middle of the canvas,
    // 1 the middle of its left half, 2 the middle of its right half.
    float middle = opt_position < 0.5 ? 0.5 : (opt_position < 1.5 ? 0.25 : 0.75);
    // Units of screen height from that point, y downward.
    float2 p = float2((uv.x - middle) * aspect, uv.y - 0.5) / opt_size;
    float soft = 1.5 / height_px / opt_size;
    float from_centre = length(p);

    // Space: a faint haze and a few stars that keep clear of the middle.
    float3 color = float3(0.006, 0.006, 0.010) + accent * 0.030 * fbm(p * 1.6 + time * 0.004);
    float2 g = px / height_px * 70.0;
    float star = smoothstep(0.09, 0.0, length(frac(g) - 0.5)) * step(0.95, hash(floor(g)));
    color += highlight * star * 0.35 * (0.6 + 0.4 * sin(time * 0.8 + hash(floor(g) + 1.0) * 40.0));

    // The sun.
    color += accent * (exp(-from_centre * 26.0) * 0.55 + exp(-from_centre * 5.0) * 0.07);
    color += highlight * wx_fill(from_centre - 0.018, soft) * 0.6;

    float2 hours = orbit(p, 0.17, frac(clock.x / 12.0), 0.014, soft);
    float2 minutes = orbit(p, 0.28, clock.y / 60.0, 0.010, soft);
    float2 seconds = orbit(p, 0.39, clock.z / 60.0, 0.006, soft) * opt_seconds;
    color += accent * (hours.x + minutes.x + seconds.x * 0.7);
    color += lerp(accent, highlight, 0.35) * hours.y * 0.85;
    color += lerp(accent, highlight, 0.6) * minutes.y * 0.85;
    color += highlight * seconds.y * 0.8;

    // Hour marks outside the outer orbit, the quarters a little longer.
    float turn = wx_turn(p, float2(0.0, 0.0)) * 12.0;
    float hour = floor(turn + 0.5);
    float quarter = step(frac(hour / 3.0 + 0.01), 0.1);
    float sideways = abs(turn - hour) / 12.0 * WX_TAU * from_centre;
    float mark = wx_fill(sideways - soft * 0.6, soft)
               * wx_fill(abs(from_centre - 0.445 - 0.006 * quarter) - (0.008 + 0.006 * quarter), soft);
    color += accent * mark * (0.30 + 0.25 * quarter) * opt_marks;

    float2 c = uv - 0.5;
    return color * (1.0 - 0.8 * dot(c, c));
}
