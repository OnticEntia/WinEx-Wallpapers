// Snowfall: snow coming down at night past a line of spruce, in three
// depths, with a pale bank of it along the ground.

// One depth of snow. The canvas is cut into `cells` squares per screen
// height that slide downward; a square holds at most one flake, which
// sways a little inside it.
float snow(float2 p, float cells, float speed, float seed)
{
    p.x -= opt_wind * (0.35 * p.y + time * speed * 0.6);
    p.y -= time * speed;
    float2 g = p * cells;
    float2 cell = floor(g);
    float pick = hash(cell + seed);
    float2 at = 0.5 + 0.25 * (float2(hash(cell + seed + 3.3), hash(cell + seed + 6.1)) - 0.5);
    at.x += 0.15 * sin(time * (0.4 + 0.5 * pick) + pick * 40.0);
    float radius = 0.05 + 0.10 * pick;
    float present = step(1.0 - opt_amount * 0.75, hash(cell + seed + 9.9));
    return present * smoothstep(radius, radius * 0.25, length(g - cell - at)) * (0.5 + 0.5 * pick);
}

// A row of spruce: `trees` per screen height along x, `tall` high, standing
// on y = `ground`. Returns 1 inside a tree.
float spruce(float2 p, float trees, float tall, float ground, float seed)
{
    float g = p.x * trees;
    float tree = floor(g);
    float pick = hash(float2(tree, seed));
    float across = abs(frac(g) - 0.5 - (hash(float2(tree, seed + 4.0)) - 0.5) * 0.3);
    float up = (ground - p.y) / (tall * (0.45 + 0.55 * pick));
    if (up < 0.0 || up > 1.0)
    {
        return up < 0.0 ? 1.0 : 0.0;
    }
    // Tiers of branches: each widens downward, then steps back in.
    float tier = frac(up * (5.0 + 3.0 * pick));
    float reach = (1.0 - up) * (0.34 - 0.16 * tier) + 0.012;
    return step(across, reach);
}

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float2 p = px / height_px;

    // Night sky, a little lighter towards the ground, with slow cloud.
    float3 color = lerp(float3(0.005, 0.005, 0.009), float3(0.014, 0.013, 0.019), sq(uv.y));
    float cloud = fbm(float2(p.x * 1.1 + time * 0.008, p.y * 2.2));
    color += accent * sq(cloud) * 0.07 * (1.0 - uv.y * 0.5);

    // A glow low in the sky, so the trees stand out against it.
    color += accent * exp(-abs(0.80 - p.y) * 7.0) * 0.085;

    color += float3(0.75, 0.78, 0.85) * snow(p, 34.0, 0.030, 1.0) * 0.16;

    if (opt_trees > 0.5)
    {
        // Far trees are paler, as if seen through the falling snow.
        float far = spruce(p, 13.0, 0.26, 0.91, 2.0);
        color = lerp(color, float3(0.013, 0.013, 0.018) + accent * 0.030, far);
        color += float3(0.75, 0.78, 0.85) * snow(p, 21.0, 0.045, 5.0) * 0.26;
        float near = spruce(p + float2(0.37, 0.0), 7.0, 0.40, 0.96, 7.0);
        color = lerp(color, float3(0.004, 0.004, 0.006), near);
    }
    else
    {
        color += float3(0.75, 0.78, 0.85) * snow(p, 21.0, 0.045, 5.0) * 0.26;
    }

    // The snow on the ground: a low uneven bank, lit faintly by the theme.
    float bank = 0.935 + 0.035 * noise(float2(p.x * 1.7, 2.0)) + 0.008 * noise(float2(p.x * 7.0, 9.0));
    float ground = smoothstep(bank - 0.003, bank + 0.003, p.y);
    color = lerp(color, (float3(0.034, 0.035, 0.043) + accent * 0.035) * (1.0 - 5.0 * (p.y - bank)), ground);

    color += lerp(float3(0.80, 0.82, 0.88), highlight, 0.15) * snow(p, 11.0, 0.070, 9.0) * 0.34;
    return color;
}
