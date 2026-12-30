// Black field with sweeping brush strokes in the accent colour, hot cores
// in the highlight colour, and drifting sparks. The default: black and red.

float ridge(float2 p)
{
    return 1.0 - abs(2.0 * fbm(p) - 1.0);
}

float3 effect(float2 uv, float2 px)
{
    float height = max(resolution.y, 1.0);
    float2 p = px / height;
    float t = time * 0.03;

    // Stretch and bend space so the strokes sweep in long arcs.
    float2 q = p * float2(0.55, 1.6);
    q += 0.35 * float2(fbm(p * 0.7 + t), fbm(p * 0.7 - t + 4.1));

    float r1 = ridge(q * 1.6 + float2(t * 0.8, 0.0));
    float r2 = ridge(q * 3.1 + float2(-t * 1.3, 2.7));
    // Mostly black: only the very crests of the noise become strokes.
    float stroke = smoothstep(0.955, 0.995, r1) + 0.35 * smoothstep(0.965, 0.995, r2);
    float core = smoothstep(0.992, 1.0, r1);

    float3 col = float3(0.012, 0.010, 0.012);
    col += accent * 0.07 * fbm(p * 1.2 - t); // faint smoulder
    col += accent * pow(r1, 14.0) * 0.16;    // soft bloom around the strokes
    col += accent * stroke * 0.85;
    col = lerp(col, highlight, core * 0.9);

    // Sparks: at most one per grid cell, rising and flickering.
    float2 g = p * 26.0;
    g.y += time * 0.35;
    float2 cell = floor(g);
    float2 f = frac(g) - 0.5;
    float seed = hash(cell);
    float2 offset = (float2(hash(cell + 3.1), hash(cell + 7.7)) - 0.5) * 0.7;
    float spark = smoothstep(0.07, 0.0, length(f - offset)) * step(0.86, seed);
    spark *= 0.5 + 0.5 * sin(time * (1.0 + seed * 3.0) + seed * 40.0);
    col += lerp(accent, highlight, 0.3) * spark;

    // Heat near the cursor.
    float d = distance(p, mouse / height);
    col += accent * exp(-d * d * 30.0) * 0.18;
    return col;
}
