// Slow clouds of gas in the accent colour over a field of twinkling stars.

float3 effect(float2 uv, float2 px)
{
    float height = max(resolution.y, 1.0);
    float2 p = px / height;
    float t = time * 0.015;

    float2 w = p * 1.3 + 0.9 * float2(fbm(p * 0.9 + t), fbm(p * 0.9 - t + 9.0));
    float cloud = fbm(w * 1.4 + t);
    float wisps = fbm(w * 2.3 - t * 1.5 + 5.0);

    float3 col = float3(0.008, 0.008, 0.016);
    col += accent * pow(cloud, 3.0) * 0.8;
    col += lerp(accent, highlight, 0.35) * pow(cloud * wisps * 2.0, 4.0) * 0.28;

    // Stars: a few grid cells hold one, dimmed where the gas is thick.
    float2 g = p * 90.0;
    float2 cell = floor(g);
    float seed = hash(cell);
    float2 at = float2(hash(cell + 1.7), hash(cell + 5.3)) - 0.5;
    float star = smoothstep(0.09, 0.0, length(frac(g) - 0.5 - at * 0.8)) * step(0.93, seed);
    star *= 0.6 + 0.4 * sin(time * (0.5 + seed * 2.0) + seed * 50.0);
    col += highlight * star * (1.0 - cloud) * 0.9;
    return col;
}
