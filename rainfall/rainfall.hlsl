// Slow rain: thin streaks falling at a slight slant, in three depths, with
// mist near the ground.

// One depth of rain. The canvas is cut into `columns` per screen height;
// each column carries drops of its own speed, one after another.
float rain(float2 p, float columns, float speed, float seed)
{
    p.x += p.y * 0.10;
    float g = p.x * columns;
    float column = floor(g);
    float pick = hash(float2(column, seed));
    float across = frac(g) - 0.5 - (hash(float2(column, seed + 2.7)) - 0.5) * 0.6;

    // `along` rises down the screen and falls with time, so the pattern
    // moves downward. Each whole number of it is one drop's slot.
    float along = p.y * (1.2 + pick) - time * speed * (0.6 + 0.8 * pick) + pick * 37.0;
    float slot = floor(along);
    float f = frac(along);
    float present = step(0.5, hash(float2(column + seed * 13.0, slot)));
    // The head is at the bottom of the slot, the tail fades out above it.
    float streak = sq(smoothstep(0.55, 1.0, f)) * smoothstep(1.0, 0.985, f);
    return present * streak * exp(-across * across * 420.0);
}

float3 effect(float2 uv, float2 px)
{
    float2 p = px / max(resolution.y, 1.0);
    float3 color = lerp(float3(0.006, 0.006, 0.010), float3(0.012, 0.012, 0.018), uv.y);

    // Mist drifting sideways, thicker towards the ground.
    float mist = fbm(float2(p.x * 1.3 + time * 0.015, p.y * 2.6 - time * 0.006));
    color += accent * sq(mist) * (0.03 + 0.20 * sq(uv.y));

    float far = rain(p, 95.0, 0.16, 1.0);
    float mid = rain(p, 60.0, 0.24, 5.0);
    float near = rain(p, 34.0, 0.34, 9.0);
    color += accent * far * 0.30;
    color += lerp(accent, highlight, 0.35) * mid * 0.42;
    color += lerp(accent, highlight, 0.65) * near * 0.50;
    return color;
}
