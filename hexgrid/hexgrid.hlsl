// Breathing hexagons: a honeycomb whose cells brighten and fade in slow
// waves that wander across the screen.

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float2 p = px / height_px * 9.0;

    // Find the hexagon this pixel is in: the nearer centre of two offset
    // grids of rectangles.
    const float2 s = float2(1.0, 1.7320508);
    float2 a_cell = floor(p / s) + 0.5;
    float2 b_cell = floor((p - s * 0.5) / s) + 1.0;
    float2 a = p - a_cell * s;
    float2 b = p - b_cell * s;
    bool first = dot(a, a) < dot(b, b);
    float2 local = first ? a : b;
    float2 cell = first ? a_cell : b_cell;

    // 0 at the centre of the hexagon, 0.5 on its edge.
    float2 m = abs(local);
    float edge = max(dot(m, s * 0.5), m.x);

    // Each cell breathes with the slow waves passing under it, and a
    // little on its own.
    float wave = noise(cell * float2(0.22, 0.38) + float2(time * 0.05, -time * 0.03));
    float own = 0.5 + 0.5 * sin(time * 0.35 + hash(cell) * 40.0);
    float breath = smoothstep(0.35, 0.8, wave) * (0.7 + 0.3 * own);

    // Light near the pointer.
    float near = exp(-sq(distance(px, mouse) / (height_px * 0.16)));
    breath = saturate(breath + near * 0.6);

    float rim = smoothstep(0.42, 0.485, edge);
    float gap = smoothstep(0.47, 0.5, edge);
    float3 color = float3(0.007, 0.007, 0.011);
    color += accent * (0.012 + 0.10 * breath) * (1.0 - edge * 1.2);
    color += accent * rim * (0.07 + 0.42 * breath);
    color += highlight * rim * sq(breath) * 0.12;
    return color * (1.0 - 0.75 * gap);
}
