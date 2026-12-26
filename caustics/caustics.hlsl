// Caustics: the net of light that ripples make on the floor of shallow
// water, with shafts of light slanting down from the surface.

// One net of light. Points drift about, one to a grid square; the net is
// brightest where a pixel is as far as it can be from all of them, which
// is along the borders between their territories. Nine squares are
// checked: the pixel's own and its eight neighbours.
float net(float2 q, float t, float seed)
{
    float2 base = floor(q);
    float2 f = q - base;
    float nearest = 9.0;
    float second = 9.0;
    for (int y = -1; y <= 1; y++)
    {
        for (int x = -1; x <= 1; x++)
        {
            float2 cell = base + float2(x, y);
            float a = hash(cell + seed);
            float b = hash(cell + seed + 31.7);
            float2 at = float2(x, y) + 0.5
                      + 0.38 * float2(sin(t * (0.6 + a) + b * 40.0), cos(t * (0.6 + b) + a * 40.0));
            float d = length(f - at);
            second = min(second, max(d, nearest));
            nearest = min(nearest, d);
        }
    }
    float border = 1.0 - smoothstep(0.0, 0.30, second - nearest);
    return border * border * (0.35 + nearest);
}

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float2 p = px / height_px;
    float t = time * 0.25 * opt_speed;

    // The water's surface bends the light a little before it lands.
    float2 q = p * 4.2 / opt_scale;
    q += 0.35 * float2(noise(q * 0.8 + float2(t * 0.3, 0.0)), noise(q * 0.8 + float2(7.0, t * 0.3)));

    // Two nets of different sizes moving against each other.
    float web = net(q, t, 1.0) * 0.75 + net(q * 1.7 + 9.0, -t * 1.2, 5.0) * 0.40;

    // Deeper water towards the bottom of the screen.
    float depth = uv.y;
    float3 color = lerp(float3(0.010, 0.010, 0.016), float3(0.004, 0.004, 0.007), depth);
    color += accent * (0.075 - 0.05 * depth);
    color += lerp(accent, highlight, 0.35) * sq(web) * (0.36 - 0.20 * depth);

    // Shafts: slanted beams whose brightness depends only on where they
    // leave the surface, fading with depth.
    float from_surface = p.x + p.y * 0.38;
    float beams = noise(float2(from_surface * 3.2 + t * 0.12, t * 0.25))
                * noise(float2(from_surface * 9.0 - t * 0.2, 4.0));
    color += lerp(accent, highlight, 0.3) * sq(beams) * 0.42 * exp(-depth * 2.4) * opt_shafts;

    float2 c = uv - 0.5;
    return color * (1.0 - 0.9 * dot(c, c));
}
