// Contours: the height lines of a landscape that shifts very slowly, with
// every fourth line drawn heavier, as on a map.

// The height of the land at p, 0..1.
float land(float2 p)
{
    float t = time * 0.012;
    return noise(p * 1.1 + float2(t, -t * 0.6)) * 0.62
         + noise(p * 2.3 + float2(-t * 1.3, t) + 11.0) * 0.28
         + noise(p * 4.9 + 23.0 + t) * 0.10;
}

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float2 p = px / height_px;

    // The pointer raises a small hill under itself.
    float h = land(p) + 0.05 * exp(-sq(distance(p, mouse / height_px)) * 30.0);

    // A line wherever the height crosses a step. Dividing by how fast the
    // value changes per pixel keeps every line the same width on screen.
    float v = h * 34.0;
    float per_pixel = max(fwidth(v), 1e-4);
    float off_line = abs(frac(v) - 0.5) / per_pixel;
    float heavy = step(fmod(floor(v), 4.0), 0.5);
    float line_ = 1.0 - smoothstep(0.4 + 0.5 * heavy, 1.4 + 0.5 * heavy, off_line);

    float3 color = float3(0.007, 0.007, 0.011) + accent * sq(h) * 0.10;
    color += accent * line_ * (0.24 + 0.34 * heavy);
    color += highlight * line_ * heavy * sq(h) * 0.30;
    return color;
}
