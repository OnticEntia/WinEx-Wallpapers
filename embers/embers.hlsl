// Rising embers: sparks drifting upward through slow smoke. A worked
// example of a WinEx background module.

// One layer of sparks on a grid; each cell holds at most one spark, which
// drifts up and sideways and flickers on its own rhythm.
float sparks(float2 p, float cells, float speed, float seed)
{
    p.y += time * speed;
    p.x += sin(p.y * 1.7 + seed) * 0.06;
    float2 cell = floor(p * cells);
    float2 inside = frac(p * cells) - 0.5;
    float pick = hash(cell + seed);
    float2 where = float2(hash(cell + seed + 3.1), hash(cell + seed + 7.7)) - 0.5;
    float d = length(inside - where * 0.6);
    float flicker = 0.6 + 0.4 * sin(time * (2.0 + pick * 5.0) + pick * 40.0);
    return step(0.72, pick) * exp(-d * d * 220.0) * flicker;
}

float3 effect(float2 uv, float2 px)
{
    float2 p = px / resolution.y;

    // Smoke: darker at the top, glowing faintly from below.
    float smoke = fbm(p * 2.2 + float2(time * 0.02, time * 0.05));
    float rise = sq(uv.y);
    float3 color = accent * (0.04 + 0.22 * rise) * (0.4 + smoke);

    // Three layers of sparks at different depths.
    float glow = sparks(p, 9.0, 0.05, 1.0) + sparks(p, 16.0, 0.08, 5.0) * 0.7 + sparks(p, 28.0, 0.12, 9.0) * 0.45;
    color += lerp(accent, highlight, 0.35) * glow * (0.35 + 0.65 * rise);

    // The mouse stirs up a little warmth.
    color += accent * exp(-length(px - mouse) / (resolution.y * 0.10)) * 0.10;
    return color;
}
