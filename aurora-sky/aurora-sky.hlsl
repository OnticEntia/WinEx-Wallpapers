// Slow aurora ribbons over a dark sky.

float3 effect(float2 uv, float2 px)
{
    float aspect = resolution.x / max(resolution.y, 1.0);
    float2 p = float2(uv.x * aspect, uv.y);
    float t = time * 0.05;

    float3 col = lerp(float3(0.02, 0.03, 0.08), float3(0.05, 0.02, 0.10), uv.y);

    static const float3 tints[3] = {
        float3(0.10, 0.90, 0.70),
        float3(0.30, 0.50, 1.00),
        float3(0.70, 0.30, 0.90),
    };

    for (int k = 0; k < 3; k++)
    {
        float fk = (float)k;
        float warp = fbm(float2(p.x * 1.2 + fk * 3.7 + t * (1.0 + fk * 0.4), t * 0.7 + fk));
        float center = 0.35 + 0.15 * fk + (warp - 0.5) * 0.45;
        float d = uv.y - center;
        float band = exp(-d * d * 60.0);
        float streak = 0.6 + 0.4 * fbm(float2(p.x * 6.0 + fk * 10.0, uv.y * 1.5 - t * 2.0));
        col += tints[k] * band * streak * 0.35;
    }

    float2 q = uv - 0.5;
    col *= 1.0 - dot(q, q) * 0.8;
    return col;
}
