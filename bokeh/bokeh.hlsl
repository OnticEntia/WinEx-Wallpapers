// Bokeh: out-of-focus lights of three sizes, wandering slowly.

// One depth of lights on a grid of `cells` per screen height. A light can
// reach into the cells beside its own, so the eight neighbours are checked
// too. `blur` is how soft the edge is, 0..1.
float3 lights(float2 p, float cells, float seed, float blur)
{
    float2 g = p * cells;
    float2 base = floor(g);
    float2 f = g - base;
    float3 sum = float3(0.0, 0.0, 0.0);
    for (int y = -1; y <= 1; y++)
    {
        for (int x = -1; x <= 1; x++)
        {
            float2 cell = base + float2(x, y);
            float pick = hash(cell + seed);
            float2 wander = float2(sin(time * 0.07 * (0.5 + pick) + pick * 40.0),
                                   cos(time * 0.05 * (0.6 + pick) + pick * 23.0));
            float2 centre = float2(x, y) + 0.5 + 0.35 * wander;
            float radius = 0.26 + 0.30 * hash(cell + seed + 4.2);
            float d = length(f - centre);
            // A disc that is a little brighter towards its rim.
            float body = smoothstep(radius, radius * (1.0 - blur), d);
            float rim = 0.55 + 0.45 * smoothstep(radius * 0.5, radius * 0.95, d);
            float3 tint = lerp(accent, highlight, step(0.78, hash(cell + seed + 8.8)) * 0.6);
            float glow = (0.25 + 0.75 * hash(cell + seed + 1.7)) * (0.75 + 0.25 * sin(time * 0.3 + pick * 31.0));
            sum += tint * body * rim * glow * step(0.42, pick);
        }
    }
    return sum;
}

float3 effect(float2 uv, float2 px)
{
    float2 p = px / max(resolution.y, 1.0);
    float3 color = float3(0.007, 0.007, 0.011) + accent * 0.035 * fbm(p * 1.2 + time * 0.01);

    // Far lights are large and very soft; near ones smaller and crisper.
    color += lights(p + float2(time * 0.0020, 0.0), 2.1, 1.0, 0.55) * 0.10;
    color += lights(p + float2(-time * 0.0032, time * 0.0010) + 3.7, 3.7, 5.0, 0.28) * 0.13;
    color += lights(p + float2(time * 0.0050, -time * 0.0016) + 8.3, 6.5, 9.0, 0.14) * 0.16;

    // Darker towards the corners.
    float2 c = uv - 0.5;
    return color * (1.0 - 0.9 * dot(c, c));
}
