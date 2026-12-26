// Circuit: a board of faint traces with signals running along them.
//
// The board is a grid of squares. Every side shared by two squares either
// carries a trace across it or does not, decided once per side, so traces
// always continue from one square into the next. Inside a square the
// crossings on its sides are joined up: straight through, round a cut
// corner, into a junction, or ending in a pad.

// Whether a trace crosses the left side of `cell`. Some rows are busy
// (long runs), most are sparse.
float crosses_left(float2 cell)
{
    float busy = step(0.66, hash(float2(cell.y, 7.3)));
    return step(lerp(0.70, 0.10, busy), hash(cell + 13.7));
}

// The same for the top side, with busy columns.
float crosses_top(float2 cell)
{
    float busy = step(0.72, hash(float2(3.9, cell.x)));
    return step(lerp(0.72, 0.12, busy), hash(cell + 41.3));
}

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float2 g = px / height_px * opt_density;
    float2 cell = floor(g);
    float2 f = g - cell;
    float soft = 1.5 * opt_density / height_px;
    const float2 centre = float2(0.5, 0.5);

    float left = crosses_left(cell);
    float right = crosses_left(cell + float2(1.0, 0.0));
    float top = crosses_top(cell);
    float bottom = crosses_top(cell + float2(0.0, 1.0));
    float count = left + right + top + bottom;

    // Distance to the traces lying along each direction.
    float across = min(lerp(9.0, wx_segment(f, float2(0.0, 0.5), centre), left),
                       lerp(9.0, wx_segment(f, float2(1.0, 0.5), centre), right));
    float down = min(lerp(9.0, wx_segment(f, float2(0.5, 0.0), centre), top),
                     lerp(9.0, wx_segment(f, float2(0.5, 1.0), centre), bottom));

    // Exactly two sides that meet at a corner: cut the corner instead.
    float corner = step(abs(count - 2.0), 0.5) * step(abs(left + right - 1.0), 0.5);
    if (corner > 0.5)
    {
        float2 a = float2(1.0 - left, 0.5);
        float2 b = float2(0.5, 1.0 - top);
        across = wx_segment(f, a, b);
        down = 9.0;
    }

    float d = min(across, down);
    float trace = wx_fill(d - 0.035, soft);

    // A trace that ends here ends in a pad: a ring with a dark hole.
    // Three traces meeting get a solid dot.
    float from_centre = length(f - centre);
    float pad = step(abs(count - 1.0), 0.5);
    float joint = step(abs(count - 3.0), 0.5);
    float ring = wx_fill(from_centre - 0.17, soft) * pad;
    float hole = wx_fill(from_centre - 0.075, soft) * pad;
    float dot_ = wx_fill(from_centre - 0.095, soft) * joint;
    float metal = max(max(trace, ring), dot_) * (1.0 - hole);

    // Signals: short bright runs that travel along each row and column,
    // each at its own pace. More of them when the processor is busy.
    float t = time * 0.35 * opt_speed;
    float row_pick = hash(float2(cell.y, 91.0));
    float col_pick = hash(float2(57.0, cell.x));
    float row_way = row_pick < 0.5 ? -1.0 : 1.0;
    float col_way = col_pick < 0.5 ? -1.0 : 1.0;
    float along_row = frac(g.x * 0.045 * row_way - t * (0.25 + 0.5 * row_pick) + row_pick * 17.0);
    float along_col = frac(g.y * 0.045 * col_way - t * (0.25 + 0.5 * col_pick) + col_pick * 29.0);
    float busy = lerp(0.5, saturate(0.25 + stats.x), opt_cpu);
    float row_signal = sq(smoothstep(0.86, 1.0, along_row)) * step(row_pick * 0.9, busy);
    float col_signal = sq(smoothstep(0.86, 1.0, along_col)) * step(col_pick * 0.9, busy);
    float signal = across <= down ? row_signal : col_signal;

    // The board: a faint weave and a dot at every grid corner.
    float2 to_corner = abs(f - 0.5) - 0.5;
    float3 color = float3(0.006, 0.006, 0.010) + accent * 0.022 * fbm(g * 0.12 + 3.0);
    color += accent * wx_fill(length(to_corner) - 0.03, soft) * 0.10;

    color = lerp(color, accent * 0.20, metal);
    color += lerp(accent, highlight, 0.7) * metal * signal * 0.75;
    // A little light spills off a passing signal.
    color += accent * signal * exp(-d * 9.0) * 0.07 * (1.0 - metal);

    float2 c = uv - 0.5;
    return color * (1.0 - 0.8 * dot(c, c));
}
