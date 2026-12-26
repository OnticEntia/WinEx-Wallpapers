// Ink in water: clouds of ink folded over themselves by a slow current,
// with brighter threads where the ink is thinnest. The pointer stirs it.

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float2 p = px / height_px;
    float t = time * 0.02 * opt_speed;

    // The pointer turns the water around itself, less with distance.
    float2 from_mouse = p - mouse / height_px;
    float turn = 1.3 * exp(-dot(from_mouse, from_mouse) * 14.0) * opt_stir;
    float sn = sin(turn);
    float cs = cos(turn);
    float2 q = (mouse / height_px + float2(from_mouse.x * cs - from_mouse.y * sn,
                                           from_mouse.x * sn + from_mouse.y * cs)) * 1.35;

    // The current: two fields of noise push the point the ink is read at.
    float2 flow = float2(fbm(q + float2(t, -t * 0.7)),
                         fbm(q + float2(5.2 - t * 0.8, 1.3 + t * 0.6)));
    float n = fbm(q + 2.6 * flow + float2(t * 0.4, 0.0));

    // How much of the water holds ink, and the thin veil at its edge.
    float level = lerp(0.62, 0.38, opt_amount);
    float ink = smoothstep(level - 0.06, level + 0.24, n);
    float veil = exp(-sq((n - level) * 16.0));
    float fold = saturate(length(flow - 0.47) * 3.0);

    float3 color = float3(0.006, 0.006, 0.010);
    color += accent * ink * (0.07 + 0.22 * sq(ink) * (0.4 + 0.6 * fold));
    color += lerp(accent, highlight, 0.6) * veil * (0.05 + 0.16 * fold);

    float2 c = uv - 0.5;
    return color * (1.0 - 0.9 * dot(c, c));
}
