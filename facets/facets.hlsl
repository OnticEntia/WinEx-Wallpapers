// Facets: a sheet of triangles, each tilted a little differently and lit
// flat, so the whole reads as cut stone. The corners of the triangles rise
// and sink slowly, which turns the facets towards and away from the light.

// How high the sheet is at one corner of the triangle grid, 0..1.
float corner_height(float2 corner, float t)
{
    float pick = hash(corner * 0.731 + 0.17);
    return 0.5 + 0.5 * sin(pick * 6.2832 + t * (0.4 + hash(corner * 1.37 + 5.7)));
}

// Where a grid corner sits on the screen (the grid is sheared so that its
// triangles come out equilateral).
float2 corner_at(float2 corner)
{
    return corner - (corner.x + corner.y) * 0.2113249;
}

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float scale = 7.0 / opt_size;
    float2 p = px / height_px * scale;
    float t = time * 0.25 * opt_speed;

    // Find the triangle this pixel is in.
    float2 base = floor(p + (p.x + p.y) * 0.3660254);
    float2 local = p - corner_at(base);
    float2 second = local.x > local.y ? float2(1.0, 0.0) : float2(0.0, 1.0);
    float2 v0 = corner_at(base);
    float2 v1 = corner_at(base + second);
    float2 v2 = corner_at(base + float2(1.0, 1.0));
    float h0 = corner_height(base, t);
    float h1 = corner_height(base + second, t);
    float h2 = corner_height(base + float2(1.0, 1.0), t);

    // The way the facet faces.
    float3 normal = cross(float3(v1 - v0, (h1 - h0) * 0.55), float3(v2 - v0, (h2 - h0) * 0.55));
    normal = normalize(normal * sign(normal.z));

    // One light circles slowly overhead; a second sits at the pointer.
    float2 middle = (v0 + v1 + v2) / 3.0;
    float3 sun = normalize(float3(cos(t * 0.3), sin(t * 0.3), 0.55));
    float lit = saturate(dot(normal, sun));
    float2 to_mouse = mouse / height_px * scale - middle;
    float3 lamp = normalize(float3(to_mouse, 1.6));
    float near = exp(-dot(to_mouse, to_mouse) * 0.10) * opt_pointer;
    float glint = pow(saturate(dot(normal, lamp)), 6.0) * near;

    float pick = hash(base + second * 3.0 + 1.3);
    float3 color = float3(0.007, 0.007, 0.011);
    color += accent * (0.015 + 0.20 * sq(lit)) * (0.7 + 0.3 * pick);
    color += highlight * pow(lit, 8.0) * 0.10;
    color += lerp(accent, highlight, 0.5) * glint * 0.30;

    // A hairline along the edges, from how close the pixel is to each side.
    float2 e0 = v1 - v0;
    float2 e1 = v2 - v1;
    float2 e2 = v0 - v2;
    float to_edge = min(min(abs(e0.x * (p.y - v0.y) - e0.y * (p.x - v0.x)) / length(e0),
                            abs(e1.x * (p.y - v1.y) - e1.y * (p.x - v1.x)) / length(e1)),
                        abs(e2.x * (p.y - v2.y) - e2.y * (p.x - v2.x)) / length(e2));
    float soft = 1.5 * scale / height_px;
    color += accent * wx_fill(to_edge - soft * 0.4, soft) * (0.05 + 0.25 * glint) * opt_edges;

    float2 c = uv - 0.5;
    return color * (1.0 - 0.8 * dot(c, c));
}
