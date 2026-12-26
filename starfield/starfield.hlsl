// Starfield: three depths of stars that twinkle and drift very slowly
// across a faint band of haze.

// One depth of stars on a grid of `cells` per screen height; a cell holds
// at most one star. Sizes are in units of screen height, so stars keep
// their size in pixels' proportion on any display.
float stars(float2 p, float cells, float seed)
{
    float2 g = p * cells;
    float2 cell = floor(g);
    float2 inside = frac(g) - 0.5;
    float pick = hash(cell + seed);
    float2 where = float2(hash(cell + seed + 3.1), hash(cell + seed + 7.7)) - 0.5;
    // A star keeps a quarter of a cell clear of every edge, and its light
    // (below) fades to nothing within that reach: light that met the edge
    // of its cell would be cut off there and show the grid as squares.
    float d = length(inside - where * 0.5) / cells;
    float reach = 0.25 / cells;
    float size = 0.0009 + 0.0017 * sq(hash(cell + seed + 11.3));
    float twinkle = 0.7 + 0.3 * sin(time * (0.4 + pick * 1.6) + pick * 50.0);
    // A sharp core and a little halo around it.
    float light = exp(-sq(d / size)) + 0.12 * exp(-d / (size * 2.5));
    light *= sq(saturate(1.0 - d / reach));
    return step(0.55, pick) * light * twinkle;
}

float3 effect(float2 uv, float2 px)
{
    float2 p = px / max(resolution.y, 1.0);
    float aspect = resolution.x / max(resolution.y, 1.0);
    float3 color = float3(0.006, 0.006, 0.011);

    // Haze: a tilted band across the sky, slowly churning.
    float across = p.y - 0.5 - (p.x - aspect * 0.5) * 0.22;
    float band = exp(-sq(across * 2.4));
    float haze = fbm(p * 1.4 + float2(time * 0.006, -time * 0.004));
    float dust = fbm(p * 3.1 + 9.0 - float2(time * 0.004, 0.0));
    color += accent * band * sq(haze) * 0.55;
    color += lerp(accent, highlight, 0.5) * band * sq(haze * dust) * 0.70;

    // Near stars drift faster than far ones.
    float2 drift = float2(time, time * 0.3);
    float far = stars(p + drift * 0.0008, 46.0, 1.0);
    float mid = stars(p + drift * 0.0014, 27.0, 5.0);
    float near = stars(p + drift * 0.0024, 13.0, 9.0);
    color += highlight * (far * 0.45 + mid * 0.75);
    color += lerp(highlight, accent, 0.45) * near * 1.1;
    return color;
}
