// A glowing grid floor running to the horizon, in the accent colour.

float3 effect(float2 uv, float2 px)
{
    float aspect = resolution.x / max(resolution.y, 1.0);
    const float horizon = 0.50;
    float3 col = float3(0.010, 0.010, 0.014);

    // Sky: a band of light on the horizon and a few faint stars above it.
    float above = horizon - uv.y;
    col += accent * exp(-abs(above) * 16.0) * 0.45;
    if (above > 0.0)
    {
        float2 g = px / max(resolution.y, 1.0) * 70.0;
        float2 cell = floor(g);
        float star = smoothstep(0.10, 0.0, length(frac(g) - 0.5)) * step(0.95, hash(cell));
        col += highlight * star * saturate(above * 4.0) * 0.6;
    }
    else
    {
        // Floor: project the pixel onto a plane and draw lines at whole
        // numbers. Lines thicken with distance so they do not shimmer.
        float depth = 1.0 / (-above + 0.015);
        float2 floor_at = float2((uv.x - 0.5) * aspect * depth * 0.9, depth + time * 0.5);
        float2 to_line = abs(frac(floor_at) - 0.5);
        float width = 0.025 + depth * 0.006;
        float lines = max(smoothstep(0.5 - width, 0.5, to_line.x), smoothstep(0.5 - width, 0.5, to_line.y));
        float fade = exp(-depth * 0.10);
        col += accent * lines * fade * 0.9;
        col += highlight * pow(lines, 6.0) * fade * 0.25;
    }
    return col;
}
