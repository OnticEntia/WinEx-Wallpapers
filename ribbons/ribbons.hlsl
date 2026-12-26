// Silk ribbons: wide translucent bands that drift across the screen. Each
// ribbon is the space between two slow waves; where the waves cross, the
// ribbon narrows to nothing and shows its other side, as if it twisted.

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float aspect = resolution.x / height_px;
    // Units of screen height, x measured from the middle.
    float2 p = float2((uv.x - 0.5) * aspect, uv.y);
    float t = time * 0.05 * opt_speed;
    float soft = 1.5 / height_px;

    float3 color = float3(0.006, 0.006, 0.010);
    for (int i = 0; i < 6; i++)
    {
        float k = float(i);
        float s = hash(float2(k, 3.1));
        float r = hash(float2(k, 9.4));

        // The ribbon's own slow path, then its two edges around it. The
        // paths are spread over the screen however many ribbons are shown.
        float path = 0.5 + (frac(k * 0.618 + 0.25) - 0.5) * 0.74
                   + 0.10 * sin(p.x * 0.9 + t * (0.7 + s) + k * 1.7)
                   + 0.04 * sin(p.x * 2.3 - t * 0.9 + k * 5.1);
        float a = path + 0.11 * sin(p.x * (1.2 + r) + t * 1.3 + k * 2.3);
        float b = path + 0.11 * sin(p.x * (1.0 + s) - t * 1.1 + k * 4.1 + 1.5) + 0.02;
        float low = min(a, b);
        float high = max(a, b);
        float width = max(high - low, 1e-4);

        // Where the pixel is across the ribbon, 0 at one edge to 1 at the other.
        float across = (p.y - low) / width;
        float inside = smoothstep(0.0, soft, p.y - low) * smoothstep(0.0, soft, high - p.y);
        float face = step(a, b);

        // Silk: bright along the edges, dim in the middle, with fine
        // strands that crowd together as the ribbon narrows.
        float edge = pow(abs(across - 0.5) * 2.0, 3.0);
        float strands = lerp(1.0, 0.72 + 0.28 * sin(across * 46.0 + k * 3.0), opt_strands);
        float sheen = 0.5 + 0.5 * sin(p.x * 1.7 + t * 2.0 + k * 2.9);
        float3 tint = lerp(accent, highlight, face * 0.30 + (1.0 - face) * 0.04);
        float light = (0.10 + 0.36 * edge + 0.12 * sheen) * strands * (0.55 + 0.45 * r);
        float shown = saturate(opt_count - k);
        // A wide ribbon is thinner cloth: it lets more of the dark through.
        color += tint * inside * light * shown * (1.0 - 0.45 * saturate(width * 5.0)) * (0.6 + 0.4 * face);
    }

    // Darker towards the corners.
    float2 c = uv - 0.5;
    return color * (1.0 - 0.8 * dot(c, c));
}
