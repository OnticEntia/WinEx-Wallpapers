// Stained glass: irregular panes held in dark lead, each a slightly
// different depth of colour, with a light moving behind the window.

// A pane's own point inside its grid square; it wanders a little.
float2 pane_point(float2 cell)
{
    float a = hash(cell);
    float b = hash(cell + 19.1);
    return 0.5 + 0.34 * float2(sin(time * 0.05 * (0.5 + b) + a * 40.0),
                               cos(time * 0.04 * (0.5 + a) + b * 40.0));
}

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float scale = 5.5 / opt_size;
    float2 g = px / height_px * scale;
    float2 base = floor(g);
    float2 f = g - base;

    // The nearest pane and the one after it. Nine squares: the pixel's own
    // and its eight neighbours.
    float nearest = 9.0;
    float second = 9.0;
    float2 pane = base;
    float2 pane_at = f;
    float2 next_at = f;
    for (int y = -1; y <= 1; y++)
    {
        for (int x = -1; x <= 1; x++)
        {
            float2 cell = base + float2(x, y);
            float2 at = float2(x, y) + pane_point(cell);
            float d = length(f - at);
            if (d < nearest)
            {
                second = nearest;
                next_at = pane_at;
                nearest = d;
                pane = cell;
                pane_at = at;
            }
            else if (d < second)
            {
                second = d;
                next_at = at;
            }
        }
    }

    // The lead runs along the border with the neighbouring pane: the
    // line halfway between the two panes' points. It is a little heavier
    // on larger panes.
    float soft = 1.5 * scale / height_px;
    float2 across = next_at - pane_at;
    float gap = dot((pane_at + next_at) * 0.5 - f, across / max(length(across), 1e-4));
    float width = 0.022 / sqrt(opt_size);
    float lead = 1.0 - smoothstep(width, width + soft * 2.0, gap);

    // The light behind: slow clouds of it, and a lamp at the pointer.
    float2 centre = (base + pane_at) / scale;
    float2 here = g / scale;
    float behind = fbm(centre * 1.3 + float2(time * 0.02, -time * 0.013));
    float lamp = exp(-sq(distance(here, mouse / height_px)) * 9.0) * opt_pointer;
    float light = sq(behind) * 1.5 + lamp * 0.9;

    // Each pane: its colour, how dark its glass is, a little unevenness,
    // and a bevel that is brighter just inside the lead.
    float pick = hash(pane + 2.9);
    float3 tint = lerp(accent, highlight, step(1.0 - opt_mix * 0.6, hash(pane + 7.7)) * 0.7);
    float depth = 0.35 + 0.65 * pick;
    float grain = 0.85 + 0.15 * noise(g * 9.0 + pick * 50.0);
    float bevel = 1.0 + 0.5 * exp(-gap * 22.0);
    float3 glass = tint * (0.02 + 0.24 * light) * depth * grain * bevel;

    float3 color = lerp(glass, float3(0.004, 0.004, 0.006), lead);
    float2 c = uv - 0.5;
    return float3(0.005, 0.005, 0.008) + color * (1.0 - 0.8 * dot(c, c));
}
