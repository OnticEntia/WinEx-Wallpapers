// Low sun: a banded sun going down behind dark hills, its light broken up
// on the water below, all under faint scanlines.

float3 effect(float2 uv, float2 px)
{
    float aspect = resolution.x / max(resolution.y, 1.0);
    // Units of screen height, with x measured from the middle.
    float2 p = float2((uv.x - 0.5) * aspect, uv.y);
    const float horizon = 0.64;
    const float radius = 0.23;
    float2 sun_at = float2(0.0, horizon - 0.07);
    float above = horizon - p.y;
    float3 color = float3(0.007, 0.007, 0.011);

    if (above > 0.0)
    {
        // Sky: light along the horizon and around the sun, a few stars.
        float d = length(p - sun_at);
        color += accent * (exp(-above * 5.5) * 0.14 + exp(-d * 3.2) * 0.12);
        float2 g = px / max(resolution.y, 1.0) * 60.0;
        float star = smoothstep(0.10, 0.0, length(frac(g) - 0.5)) * step(0.94, hash(floor(g)));
        color += highlight * star * saturate(above * 2.5 - 0.3) * 0.5;

        // The sun: gaps slide down across it and widen towards its foot.
        float disc = smoothstep(radius, radius - 0.004, d);
        float down = saturate((p.y - (sun_at.y - radius)) / (2.0 * radius));
        float band = abs(frac(p.y * 17.0 - time * 0.04) - 0.5) * 2.0;
        float gap = saturate(down * 1.6 - 0.30);
        float lit = smoothstep(gap - 0.06, gap + 0.06, band);
        color = lerp(color, lerp(lerp(accent, highlight, 0.45), accent, saturate(down * 1.4)) * 0.55, disc * lit);

        // Hills in front of it.
        float ridge = 0.014 + 0.050 * noise(float2(p.x * 2.6 + 4.0, 1.0)) + 0.016 * noise(float2(p.x * 11.0, 7.0));
        float hill = smoothstep(ridge + 0.002, ridge - 0.002, above);
        color = lerp(color, float3(0.004, 0.004, 0.007), hill);
    }
    else
    {
        // Water: the sun's light mirrored, stretched towards the viewer
        // and cut into ripples that are finer near the horizon.
        float depth = -above;
        float ripple = sin(52.0 * log(depth + 0.018) - time * 0.5);
        float sway = sin(depth * 85.0 + time * 0.7) * 0.012 * (1.0 + depth * 9.0);
        float2 mirrored = float2(p.x + sway, (horizon + depth * 0.55) - sun_at.y - 0.07);
        float column = smoothstep(radius * 1.15, radius * 0.35, length(mirrored));
        color += lerp(accent, highlight, 0.25) * column * smoothstep(-0.1, 0.7, ripple) * 0.30 * exp(-depth * 1.5);
        color += accent * exp(-depth * 16.0) * 0.16;
        color += accent * smoothstep(0.6, 1.0, ripple) * 0.035 * exp(-depth * 3.0);
    }

    // Scanlines, four pixels apart on a 1080-line screen.
    float scan = sin(px.y * 1080.0 / max(resolution.y, 1.0) * WX_PI * 0.5);
    return color * (0.90 + 0.10 * scan);
}
