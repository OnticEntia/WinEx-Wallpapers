// Chronometer: an architectural desktop instrument surface etched directly
// into dark midnight obsidian with zero boxes or card borders. The left dial
// is a precision horological chronometer with an outer master-volume arc,
// optional 64-band audio corona, sweeping hands, and crisp digital HH:MM
// (24-hour or 12-hour with AM/PM). The right telemetry cluster displays total
// CPU load, a per-core radial petal ring (`cores=`), three frameless
// satellite sub-dials (GPU load & temperature, memory, and disk/network), and
// sleek borderless rolling `wx_graph` history ribbons, all tagged with crisp
// hairline vector micro-labels. On dual-monitor spans (32:9), the center seam
// stays open and serene.
//
// `reads=cpu,memory,gpu,network,disk,audio,volume` drives every instrument;
// motion remains strictly monotonic on `time`.

static const float3 AMBER = float3(1.00, 0.62, 0.24);

// Letter IDs for hairline architectural micro-labels inside [0, 1] x [0, 1.5].
static const int CH_A = 0;
static const int CH_C = 1;
static const int CH_D = 2;
static const int CH_E = 3;
static const int CH_G = 4;
static const int CH_K = 5;
static const int CH_L = 6;
static const int CH_M = 7;
static const int CH_N = 8;
static const int CH_O = 9;
static const int CH_P = 10;
static const int CH_S = 11;
static const int CH_T = 12;
static const int CH_U = 13;
static const int CH_V = 14;

float vec_glyph(float2 p, int ch)
{
    float d = 1e3;
    if (ch == CH_A)
    {
        d = min(d, wx_segment(p, float2(0.08, 1.50), float2(0.50, 0.00)));
        d = min(d, wx_segment(p, float2(0.50, 0.00), float2(0.92, 1.50)));
        d = min(d, wx_segment(p, float2(0.24, 0.98), float2(0.76, 0.98)));
    }
    else if (ch == CH_C)
    {
        d = min(d, wx_segment(p, float2(0.88, 0.20), float2(0.64, 0.00)));
        d = min(d, wx_segment(p, float2(0.64, 0.00), float2(0.28, 0.00)));
        d = min(d, wx_segment(p, float2(0.28, 0.00), float2(0.10, 0.26)));
        d = min(d, wx_segment(p, float2(0.10, 0.26), float2(0.10, 1.24)));
        d = min(d, wx_segment(p, float2(0.10, 1.24), float2(0.28, 1.50)));
        d = min(d, wx_segment(p, float2(0.28, 1.50), float2(0.64, 1.50)));
        d = min(d, wx_segment(p, float2(0.64, 1.50), float2(0.88, 1.30)));
    }
    else if (ch == CH_D)
    {
        d = min(d, wx_segment(p, float2(0.12, 0.00), float2(0.12, 1.50)));
        d = min(d, wx_segment(p, float2(0.12, 0.00), float2(0.56, 0.00)));
        d = min(d, wx_segment(p, float2(0.56, 0.00), float2(0.88, 0.34)));
        d = min(d, wx_segment(p, float2(0.88, 0.34), float2(0.88, 1.16)));
        d = min(d, wx_segment(p, float2(0.88, 1.16), float2(0.56, 1.50)));
        d = min(d, wx_segment(p, float2(0.56, 1.50), float2(0.12, 1.50)));
    }
    else if (ch == CH_E)
    {
        d = min(d, wx_segment(p, float2(0.12, 0.00), float2(0.12, 1.50)));
        d = min(d, wx_segment(p, float2(0.12, 0.00), float2(0.84, 0.00)));
        d = min(d, wx_segment(p, float2(0.12, 0.74), float2(0.68, 0.74)));
        d = min(d, wx_segment(p, float2(0.12, 1.50), float2(0.84, 1.50)));
    }
    else if (ch == CH_G)
    {
        d = min(d, wx_segment(p, float2(0.88, 0.20), float2(0.64, 0.00)));
        d = min(d, wx_segment(p, float2(0.64, 0.00), float2(0.26, 0.00)));
        d = min(d, wx_segment(p, float2(0.26, 0.00), float2(0.10, 0.26)));
        d = min(d, wx_segment(p, float2(0.10, 0.26), float2(0.10, 1.24)));
        d = min(d, wx_segment(p, float2(0.10, 1.24), float2(0.26, 1.50)));
        d = min(d, wx_segment(p, float2(0.26, 1.50), float2(0.68, 1.50)));
        d = min(d, wx_segment(p, float2(0.68, 1.50), float2(0.88, 1.26)));
        d = min(d, wx_segment(p, float2(0.88, 1.26), float2(0.88, 0.80)));
        d = min(d, wx_segment(p, float2(0.88, 0.80), float2(0.52, 0.80)));
    }
    else if (ch == CH_K)
    {
        d = min(d, wx_segment(p, float2(0.12, 0.00), float2(0.12, 1.50)));
        d = min(d, wx_segment(p, float2(0.86, 0.00), float2(0.12, 0.82)));
        d = min(d, wx_segment(p, float2(0.42, 0.50), float2(0.88, 1.50)));
    }
    else if (ch == CH_L)
    {
        d = min(d, wx_segment(p, float2(0.12, 0.00), float2(0.12, 1.50)));
        d = min(d, wx_segment(p, float2(0.12, 1.50), float2(0.86, 1.50)));
    }
    else if (ch == CH_M)
    {
        d = min(d, wx_segment(p, float2(0.08, 1.50), float2(0.08, 0.00)));
        d = min(d, wx_segment(p, float2(0.08, 0.00), float2(0.50, 0.90)));
        d = min(d, wx_segment(p, float2(0.50, 0.90), float2(0.92, 0.00)));
        d = min(d, wx_segment(p, float2(0.92, 0.00), float2(0.92, 1.50)));
    }
    else if (ch == CH_N)
    {
        d = min(d, wx_segment(p, float2(0.12, 1.50), float2(0.12, 0.00)));
        d = min(d, wx_segment(p, float2(0.12, 0.00), float2(0.88, 1.50)));
        d = min(d, wx_segment(p, float2(0.88, 1.50), float2(0.88, 0.00)));
    }
    else if (ch == CH_O)
    {
        d = min(d, wx_segment(p, float2(0.30, 0.00), float2(0.70, 0.00)));
        d = min(d, wx_segment(p, float2(0.70, 0.00), float2(0.90, 0.28)));
        d = min(d, wx_segment(p, float2(0.90, 0.28), float2(0.90, 1.22)));
        d = min(d, wx_segment(p, float2(0.90, 1.22), float2(0.70, 1.50)));
        d = min(d, wx_segment(p, float2(0.70, 1.50), float2(0.30, 1.50)));
        d = min(d, wx_segment(p, float2(0.30, 1.50), float2(0.10, 1.22)));
        d = min(d, wx_segment(p, float2(0.10, 1.22), float2(0.10, 0.28)));
        d = min(d, wx_segment(p, float2(0.10, 0.28), float2(0.30, 0.00)));
    }
    else if (ch == CH_P)
    {
        d = min(d, wx_segment(p, float2(0.12, 1.50), float2(0.12, 0.00)));
        d = min(d, wx_segment(p, float2(0.12, 0.00), float2(0.68, 0.00)));
        d = min(d, wx_segment(p, float2(0.68, 0.00), float2(0.88, 0.22)));
        d = min(d, wx_segment(p, float2(0.88, 0.22), float2(0.88, 0.58)));
        d = min(d, wx_segment(p, float2(0.88, 0.58), float2(0.68, 0.80)));
        d = min(d, wx_segment(p, float2(0.68, 0.80), float2(0.12, 0.80)));
    }
    else if (ch == CH_S)
    {
        d = min(d, wx_segment(p, float2(0.86, 0.20), float2(0.68, 0.00)));
        d = min(d, wx_segment(p, float2(0.68, 0.00), float2(0.30, 0.00)));
        d = min(d, wx_segment(p, float2(0.30, 0.00), float2(0.12, 0.20)));
        d = min(d, wx_segment(p, float2(0.12, 0.20), float2(0.12, 0.52)));
        d = min(d, wx_segment(p, float2(0.12, 0.52), float2(0.30, 0.72)));
        d = min(d, wx_segment(p, float2(0.30, 0.72), float2(0.70, 0.78)));
        d = min(d, wx_segment(p, float2(0.70, 0.78), float2(0.88, 0.98)));
        d = min(d, wx_segment(p, float2(0.88, 0.98), float2(0.88, 1.30)));
        d = min(d, wx_segment(p, float2(0.88, 1.30), float2(0.70, 1.50)));
        d = min(d, wx_segment(p, float2(0.70, 1.50), float2(0.30, 1.50)));
        d = min(d, wx_segment(p, float2(0.30, 1.50), float2(0.12, 1.30)));
    }
    else if (ch == CH_T)
    {
        d = min(d, wx_segment(p, float2(0.04, 0.00), float2(0.96, 0.00)));
        d = min(d, wx_segment(p, float2(0.50, 0.00), float2(0.50, 1.50)));
    }
    else if (ch == CH_U)
    {
        d = min(d, wx_segment(p, float2(0.12, 0.00), float2(0.12, 1.22)));
        d = min(d, wx_segment(p, float2(0.12, 1.22), float2(0.32, 1.50)));
        d = min(d, wx_segment(p, float2(0.32, 1.50), float2(0.68, 1.50)));
        d = min(d, wx_segment(p, float2(0.68, 1.50), float2(0.88, 1.22)));
        d = min(d, wx_segment(p, float2(0.88, 1.22), float2(0.88, 0.00)));
    }
    else if (ch == CH_V)
    {
        d = min(d, wx_segment(p, float2(0.06, 0.00), float2(0.50, 1.50)));
        d = min(d, wx_segment(p, float2(0.50, 1.50), float2(0.94, 0.00)));
    }
    return d;
}

float vec_label2_w(float h) { return (h / 1.5) * 2.48; }
float vec_label3_w(float h) { return (h / 1.5) * 3.96; }

float vec_label2(float2 q, float2 orig, float h, int c0, int c1, float stroke, float soft)
{
    float w = h / 1.5;
    float total_w = w * 2.48;
    float pad = stroke + soft + 1.5;
    if (q.x < orig.x - pad || q.x > orig.x + total_w + pad ||
        q.y < orig.y - pad || q.y > orig.y + h + pad)
        return 0.0;
    float d0 = vec_glyph((q - orig) / w, c0) * w;
    float d1 = vec_glyph((q - orig - float2(w * 1.48, 0.0)) / w, c1) * w;
    return wx_fill(min(d0, d1) - stroke, soft);
}

float vec_label3(float2 q, float2 orig, float h, int c0, int c1, int c2, float stroke, float soft)
{
    float w = h / 1.5;
    float total_w = w * 3.96;
    float pad = stroke + soft + 1.5;
    if (q.x < orig.x - pad || q.x > orig.x + total_w + pad ||
        q.y < orig.y - pad || q.y > orig.y + h + pad)
        return 0.0;
    float d0 = vec_glyph((q - orig) / w, c0) * w;
    float d1 = vec_glyph((q - orig - float2(w * 1.48, 0.0)) / w, c1) * w;
    float d2 = vec_glyph((q - orig - float2(w * 2.96, 0.0)) / w, c2) * w;
    return wx_fill(min(min(d0, d1), d2) - stroke, soft);
}

float3 load_color(float load, float3 base_col, float3 hot_col)
{
    return lerp(base_col, hot_col, smoothstep(0.75, 0.92, load));
}

// Draws a crisp minimal frameless satellite dial with hairline ring, active arc, and optional number.
float3 draw_subdial(float3 color, float2 q, float2 centre, float r, float val,
                    float val_pct, float3 arc_col, float3 dim_col, float glow,
                    float soft, bool show_num, int digits)
{
    float d_ring = abs(wx_circle(q, centre, r));
    color += dim_col * wx_fill(d_ring - 0.65, soft) * 0.42 * glow;

    float turn = wx_turn(q, centre);
    float tick_f = abs(frac(turn * 12.0 + 0.5) - 0.5) * (WX_TAU * r / 12.0);
    float r_diff = length(q - centre) - r;
    float tick = wx_fill(tick_f - 0.45, soft) * step(-4.0, r_diff) * step(r_diff, 1.0);
    color += dim_col * tick * 0.36 * glow;

    float amt = saturate(val);
    if (amt > 0.002)
    {
        float d_arc = wx_arc(q, centre, r, amt);
        color += arc_col * wx_fill(d_arc - 2.1, soft) * 0.88 * glow;
        color += arc_col * exp(-max(d_arc, 0.0) / 7.5) * 0.14 * glow;
    }

    if (show_num)
    {
        float h = r * 0.46;
        float w = wx_number_width(h, digits);
        float2 orig = centre - float2(w * 0.5, h * 0.5);
        float d_n = wx_number(q, orig, h, clamp(val_pct, 0.0, 99.0), digits);
        color += lerp(arc_col, float3(0.95, 0.96, 1.0), 0.45) * wx_fill(d_n - 1.15, soft) * 0.82 * glow;
    }

    return color;
}

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float width_px = max(resolution.x, 1.0);
    float aspect = width_px / height_px;
    // Normalize coordinate space to 1080p height so instruments match across 16:9, 32:9, and previews.
    float unit = 1080.0 / height_px;
    float2 q = px * unit;
    float2 canvas = resolution * unit;
    float soft = max(1.15, unit * 1.15);
    float glow = clamp(opt_glow, 0.4, 1.8);

    bool twin = (opt_layout > 0.5 && opt_layout < 1.5) || (opt_layout < 0.5 && aspect > 2.2);
    bool show_num = (opt_numbers > 0.5);
    bool show_grid = (opt_grid > 0.5);
    bool is_12h = (opt_clock24 >= 0.5);

    // Live machine readings (safe defaults if unavailable).
    float cpu_v = (sys_cpu.w > 0.5) ? saturate(sys_cpu.y) : saturate(stats.x);
    float cpu_pct = (sys_cpu.w > 0.5) ? sys_cpu.x : stats.x * 100.0;
    float mem_v = (sys_mem.w > 0.5) ? saturate(sys_mem.y) : saturate(stats.y);
    float mem_pct = (sys_mem.w > 0.5) ? sys_mem.x : stats.y * 100.0;
    float gpu_v = (sys_gpu.w > 0.5) ? saturate(sys_gpu.y) : 0.0;
    float gpu_pct = (sys_gpu.w > 0.5) ? sys_gpu.x : 0.0;
    float gtemp_c = (sys_gtemp.w > 0.5) ? sys_gtemp.x : 0.0;
    float disk_v = (sys_disk.w > 0.5) ? saturate(sys_disk.y) : 0.0;
    float disk_pct = (sys_disk.w > 0.5) ? sys_disk.x : 0.0;
    float down_v = (sys_down.w > 0.5) ? saturate(sys_down.y) : 0.0;
    float up_v = (sys_up.w > 0.5) ? saturate(sys_up.y) : 0.0;
    float vol_v = (sys_vol.w > 0.5) ? saturate(sys_vol.y) : 0.55;
    float muted = (sys_muted.w > 0.5 && sys_muted.x > 0.5) ? 1.0 : 0.0;

    // Color palette anchored to WinEx accent/highlight with amber heat warnings.
    float3 bg = float3(0.006, 0.007, 0.012);
    float3 hair_col = lerp(float3(0.28, 0.34, 0.44), accent, 0.35);
    float3 label_col = lerp(float3(0.46, 0.52, 0.62), accent, 0.42);
    float3 main_col = accent;
    float3 bright_col = lerp(accent, highlight, 0.72);
    float3 cool_col = lerp(accent, float3(0.42, 0.72, 0.96), 0.45);
    float3 gpu_col = (gtemp_c > 75.0)
        ? lerp(main_col, AMBER, saturate((gtemp_c - 75.0) / 15.0))
        : load_color(gpu_v, bright_col, AMBER);
    float3 cpu_col = load_color(cpu_v, main_col, AMBER);

    // Layout geometry keeping the center bezel seam completely open on 32:9.
    float2 c1, c2, s_gpu, s_mem, s_disk;
    float R, RT, RS;
    if (twin)
    {
        c1 = float2(canvas.x * 0.25, 455.0);
        R  = 248.0;
        c2 = float2(canvas.x * 0.75, 360.0);
        RT = 185.0;
        RS = 72.0;
        s_gpu  = float2(c2.x - 405.0, 415.0);
        s_mem  = float2(c2.x + 405.0, 415.0);
        s_disk = float2(c2.x, 635.0);
    }
    else
    {
        c1 = float2(520.0, 420.0);
        R  = 205.0;
        c2 = float2(1380.0, 345.0);
        RT = 152.0;
        RS = 58.0;
        s_gpu  = float2(1175.0, 625.0);
        s_mem  = float2(1380.0, 625.0);
        s_disk = float2(1585.0, 625.0);
    }

    float3 color = bg;
    float d_pool1 = length(q - c1) / R;
    float d_pool2 = length(q - c2) / RT;
    color += accent * exp(-d_pool1 * d_pool1 * 1.45) * 0.048 * glow;
    color += accent * exp(-d_pool2 * d_pool2 * 1.35) * 0.044 * glow;

    // Subtle architectural drafting hairlines & edge compass ticks.
    if (show_grid)
    {
        float datum_y = twin ? 455.0 : 420.0;
        float h_line = wx_fill(abs(q.y - datum_y) - 0.4, soft);
        float c_cross = (wx_fill(abs(q.x - c1.x) - 0.4, soft) * step(abs(q.y - c1.y), R * 1.45))
                      + (wx_fill(abs(q.x - c2.x) - 0.4, soft) * step(abs(q.y - c2.y), RT * 1.45));
        float edge_x = min(q.x, canvas.x - q.x);
        float edge_y = min(q.y, canvas.y - q.y);
        float corner = step(edge_x, 42.0) * wx_fill(abs(edge_y - 26.0) - 0.65, soft)
                     + step(edge_y, 42.0) * wx_fill(abs(edge_x - 26.0) - 0.65, soft);
        color += hair_col * (h_line * 0.085 + c_cross * 0.075 + corner * 0.28) * glow;
    }

    // ========================================================================
    // LEFT DIAL: Precision Horological Chronometer + Volume Arc + Audio Corona
    // ========================================================================
    float r1 = length(q - c1);
    float t1 = wx_turn(q, c1);

    color += hair_col * wx_fill(abs(r1 - R) - 0.85, soft) * 0.55 * glow;
    color += hair_col * wx_fill(abs(r1 - (R - 14.0)) - 0.5, soft) * 0.24 * glow;

    if (abs(r1 - (R - 6.0)) < 18.0)
    {
        float d60 = abs(frac(t1 * 60.0 + 0.5) - 0.5) * (WX_TAU * R / 60.0);
        float d12 = abs(frac(t1 * 12.0 + 0.5) - 0.5) * (WX_TAU * R / 12.0);
        float m_tick = wx_fill(d60 - 0.5, soft) * step(R - 10.0, r1) * step(r1, R - 1.0);
        float h_tick = wx_fill(d12 - 1.25, soft) * step(R - 22.0, r1) * step(r1, R - 1.0);
        color += hair_col * m_tick * 0.40 * glow;
        color += bright_col * h_tick * 0.72 * glow;
    }

    // Concentric outer master volume arc (dims cleanly when muted) + subtle VOL label.
    float r_vol = R + 22.0;
    color += hair_col * wx_fill(abs(r1 - r_vol) - 0.5, soft) * 0.20 * glow;
    if (vol_v > 0.002)
    {
        float d_vol = wx_arc(q, c1, r_vol, vol_v);
        float3 v_col = (muted > 0.5) ? hair_col * 0.5 : bright_col;
        float v_alpha = (muted > 0.5) ? 0.35 : 0.78;
        color += v_col * wx_fill(d_vol - 1.8, soft) * v_alpha * glow;
        color += v_col * exp(-max(d_vol, 0.0) / 8.0) * (muted > 0.5 ? 0.02 : 0.11) * glow;
    }
    {
        float vh = 10.5;
        float vw = vec_label3_w(vh);
        float2 vo = float2(c1.x - vw * 0.5, c1.y - r_vol - 18.0);
        color += label_col * vec_label3(q, vo, vh, CH_V, CH_O, CH_L, 0.7, soft) * 0.52 * glow;
    }

    // Optional 64-band Audio Corona radiating outside the volume arc.
    if (opt_sound > 0.5 && muted < 0.5)
    {
        float r_cbase = R + 36.0;
        if (r1 >= r_cbase - 2.0 && r1 <= r_cbase + 66.0)
        {
            float band_turn = frac(t1 * 64.0 + 0.5) - 0.5;
            float d_ray = abs(band_turn) * (WX_TAU * r_cbase / 64.0);
            float ray_idx = floor(t1 * 64.0) / 64.0;
            float sym_x = abs(ray_idx * 2.0 - 1.0);
            float amp_s = saturate(wx_spectrum(sym_x));
            float len_s = 2.0 + amp_s * 58.0;
            float ray = wx_fill(d_ray - 1.05, soft)
                      * step(r_cbase, r1)
                      * smoothstep(r_cbase + len_s + 2.0, r_cbase + len_s - 2.0, r1);
            float3 ray_col = lerp(main_col, bright_col, amp_s);
            color += ray_col * ray * (0.14 + 0.68 * amp_s) * glow;
        }
    }

    // Crisp digital HH : MM (24-hour or 12-hour with tiny AM/PM indicator).
    if (show_num)
    {
        float h_24 = floor(fmod(clock.x, 24.0));
        float mm = floor(fmod(clock.y, 60.0));
        float h_disp = h_24;
        bool is_pm = (h_24 >= 12.0);
        if (is_12h)
        {
            h_disp = fmod(h_24, 12.0);
            if (h_disp < 0.5)
                h_disp = 12.0;
        }

        float dh = R * 0.20;
        float nw = wx_number_width(dh, 2);
        float gap = dh * 0.34;
        float y_num = c1.y + R * 0.28;
        float2 o_h = float2(c1.x - nw - gap * 0.5, y_num);
        float2 o_m = float2(c1.x + gap * 0.5, y_num);
        float d_hh = wx_number(q, o_h, dh, h_disp, 2);
        float d_mm = wx_number(q, o_m, dh, mm, 2);
        float blink = 0.35 + 0.65 * smoothstep(0.0, 0.35, sin(time * WX_PI) * 0.5 + 0.5);
        float d_col = min(length(q - float2(c1.x, y_num + dh * 0.30)),
                          length(q - float2(c1.x, y_num + dh * 0.70))) - dh * 0.055;
        color += lerp(main_col, float3(0.95, 0.96, 1.0), 0.55) * wx_fill(min(d_hh, d_mm) - 1.35, soft) * 0.85 * glow;
        color += bright_col * wx_fill(d_col, soft) * blink * 0.72 * glow;

        if (is_12h)
        {
            float ah = dh * 0.26;
            float aw = vec_label2_w(ah);
            float2 ao = float2(c1.x - aw * 0.5, y_num + dh + 10.0);
            color += label_col * vec_label2(q, ao, ah, is_pm ? CH_P : CH_A, CH_M, 0.72, soft) * 0.70 * glow;
        }
    }

    // Sweeping hour, minute, and seconds hands + center jewel cap.
    float sec_turn = frac(clock.z / 60.0);
    float min_turn = frac(clock.y / 60.0);
    float hr_turn  = frac(fmod(clock.x, 12.0) / 12.0);

    float d_hr  = wx_segment(q, wx_hand(c1, hr_turn, -18.0),  wx_hand(c1, hr_turn, R * 0.52));
    float d_min = wx_segment(q, wx_hand(c1, min_turn, -24.0), wx_hand(c1, min_turn, R * 0.76));
    float d_sec = wx_segment(q, wx_hand(c1, sec_turn, -34.0), wx_hand(c1, sec_turn, R * 0.88));

    color += lerp(main_col, float3(0.95, 0.96, 1.0), 0.45) * wx_fill(d_hr - 2.6, soft) * 0.90 * glow;
    color += lerp(main_col, float3(0.96, 0.97, 1.0), 0.65) * wx_fill(d_min - 1.85, soft) * 0.92 * glow;
    color += bright_col * wx_fill(d_sec - 0.95, soft) * 0.95 * glow;
    color += bright_col * exp(-max(d_sec, 0.0) / 6.0) * 0.14 * glow;

    float d_cap = wx_circle(q, c1, 5.5);
    color = lerp(color, bg, wx_fill(d_cap, soft));
    color += bright_col * wx_fill(abs(d_cap) - 1.4, soft) * 0.95 * glow;

    // ========================================================================
    // RIGHT TELEMETRY CLUSTER: CPU Arc + Per-Core Radial Petals + 3 Sub-Dials
    // ========================================================================
    float r2 = length(q - c2);
    float t2 = wx_turn(q, c2);

    color += hair_col * wx_fill(abs(r2 - RT) - 0.65, soft) * 0.36 * glow;
    color += hair_col * wx_fill(abs(r2 - RT * 0.68) - 0.60, soft) * 0.30 * glow;

    if (cpu_v > 0.002)
    {
        float d_cpu = wx_arc(q, c2, RT * 0.68, cpu_v);
        color += cpu_col * wx_fill(d_cpu - 3.0, soft) * 0.92 * glow;
        color += cpu_col * exp(-max(d_cpu, 0.0) / 9.0) * 0.16 * glow;
    }
    if (show_num)
    {
        float ch = RT * 0.42;
        float cw = wx_number_width(ch, 2);
        float d_cn = wx_number(q, c2 - float2(cw * 0.5, ch * 0.58), ch, clamp(cpu_pct, 0.0, 99.0), 2);
        color += lerp(cpu_col, float3(0.96, 0.97, 1.0), 0.55) * wx_fill(d_cn - 1.8, soft) * 0.88 * glow;
    }
    // Crisp CPU label tucked cleanly inside the main dial below the digits.
    {
        float lh = twin ? 13.5 : 11.5;
        float lw = vec_label3_w(lh);
        float2 lo = float2(c2.x - lw * 0.5, c2.y + RT * 0.30);
        color += label_col * vec_label3(q, lo, lh, CH_C, CH_P, CH_U, 0.78, soft) * 0.68 * glow;
    }

    // Per-core radial petal ring (`wx_core`).
    float n_cores = max(wx_core_count(), 0.0);
    if (n_cores > 0.5)
    {
        float r_in = RT * 0.80;
        float r_span = RT * 0.32;
        if (r2 >= r_in - 2.0 && r2 <= r_in + r_span + 6.0)
        {
            float ci = floor(t2 * n_cores);
            float local_t = frac(t2 * n_cores) - 0.5;
            float d_spoke = abs(local_t) * (WX_TAU * r_in / n_cores);
            float cl = saturate(wx_core(ci));
            float spoke_w = clamp((WX_TAU * r_in / n_cores) * 0.19, 1.6, 5.5);
            float len_c = 6.0 + cl * r_span;
            float petal = wx_fill(d_spoke - spoke_w, soft)
                        * step(r_in, r2)
                        * smoothstep(r_in + len_c + 1.5, r_in + len_c - 1.5, r2);
            float3 p_col = load_color(cl, main_col, AMBER);
            color += p_col * petal * (0.28 + 0.68 * cl) * glow;
            float track = wx_fill(d_spoke - 0.6, soft) * step(r_in, r2) * step(r2, r_in + r_span);
            color += hair_col * track * 0.16 * glow;
        }
    }

    // Three frameless satellite sub-dials: GPU + temp, Memory, Disk + Network.
    color = draw_subdial(color, q, s_gpu, RS, gpu_v, gpu_pct, gpu_col, hair_col, glow, soft, show_num, 2);
    if (show_num && gtemp_c > 1.0)
    {
        float th = RS * 0.25;
        float tw = wx_number_width(th, 2);
        float d_gt = wx_number(q, s_gpu + float2(-tw * 0.5, RS * 0.42), th, clamp(gtemp_c, 0.0, 99.0), 2);
        color += lerp(gpu_col, AMBER, step(75.0, gtemp_c)) * wx_fill(d_gt - 0.75, soft) * 0.62 * glow;
    }

    color = draw_subdial(color, q, s_mem, RS, mem_v, mem_pct, cool_col, hair_col, glow, soft, show_num, 2);
    color = draw_subdial(color, q, s_disk, RS, disk_v, disk_pct, bright_col, hair_col, glow, soft, show_num, 2);
    float r_net = RS - 9.0;
    if (down_v > 0.002)
    {
        float d_dn = wx_arc(q, s_disk, r_net, down_v * 0.48);
        color += cool_col * wx_fill(d_dn - 1.3, soft) * 0.80 * glow;
    }
    if (up_v > 0.002)
    {
        float2 p_flip = s_disk + float2(-(q.x - s_disk.x), -(q.y - s_disk.y));
        float d_up = wx_arc(p_flip, s_disk, r_net, up_v * 0.48);
        color += AMBER * wx_fill(d_up - 1.3, soft) * 0.72 * glow;
    }

    // Crisp hairline labels directly beneath each satellite sub-dial.
    {
        float sh = 11.0;
        float sw = vec_label3_w(sh);
        float y_sub = RS + 11.0;
        color += label_col * vec_label3(q, s_gpu  + float2(-sw * 0.5, y_sub), sh, CH_G, CH_P, CH_U, 0.70, soft) * 0.62 * glow;
        color += label_col * vec_label3(q, s_mem  + float2(-sw * 0.5, y_sub), sh, CH_M, CH_E, CH_M, 0.70, soft) * 0.62 * glow;
        color += label_col * vec_label3(q, s_disk + float2(-sw * 0.5, y_sub), sh, CH_D, CH_S, CH_K, 0.70, soft) * 0.62 * glow;
    }

    // ========================================================================
    // FRAMELESS ROLLING HISTORY RIBBONS (`wx_graph`, zero enclosing boxes)
    // ========================================================================
    if (opt_graphs > 0.5)
    {
        float4 col4 = float4(color, 1.0);
        float gh = 11.5;
        if (twin)
        {
            float4 b_mem  = float4(canvas.x * 0.08, 855.0, canvas.x * 0.34, 80.0);
            float4 b_cpu  = float4(2112.0, 780.0, 480.0, 145.0);
            float4 b_gpu  = float4(2640.0, 780.0, 480.0, 145.0);
            float4 b_down = float4(3168.0, 780.0, 480.0, 145.0);

            col4 = wx_graph(col4, q, b_mem,  past_mem,  float2(0.0, 100.0),    0.0, cool_col * glow, soft);
            col4 = wx_graph(col4, q, b_cpu,  past_cpu,  float2(0.0, 100.0),    0.0, cpu_col * glow, soft);
            col4 = wx_graph(col4, q, b_gpu,  past_gpu,  float2(0.0, 100.0),    0.0, gpu_col * glow, soft);
            col4 = wx_graph(col4, q, b_down, past_down, float2(0.01, 1000.0),  1.0, bright_col * glow, soft);

            float base_l = step(b_mem.x, q.x)  * step(q.x, b_mem.x + b_mem.z)   * wx_fill(abs(q.y - (b_mem.y + b_mem.w)) - 0.55, soft)
                         + step(b_cpu.x, q.x)  * step(q.x, b_cpu.x + b_cpu.z)   * wx_fill(abs(q.y - (b_cpu.y + b_cpu.w)) - 0.55, soft)
                         + step(b_gpu.x, q.x)  * step(q.x, b_gpu.x + b_gpu.z)   * wx_fill(abs(q.y - (b_gpu.y + b_gpu.w)) - 0.55, soft)
                         + step(b_down.x, q.x) * step(q.x, b_down.x + b_down.z) * wx_fill(abs(q.y - (b_down.y + b_down.w)) - 0.55, soft);
            color = col4.rgb + hair_col * base_l * 0.34 * glow;

            // Crisp micro-labels above the left edge of each frameless ribbon.
            color += label_col * vec_label3(q, float2(b_mem.x,  b_mem.y  - 18.0), gh, CH_M, CH_E, CH_M, 0.72, soft) * 0.60 * glow;
            color += label_col * vec_label3(q, float2(b_cpu.x,  b_cpu.y  - 18.0), gh, CH_C, CH_P, CH_U, 0.72, soft) * 0.60 * glow;
            color += label_col * vec_label3(q, float2(b_gpu.x,  b_gpu.y  - 18.0), gh, CH_G, CH_P, CH_U, 0.72, soft) * 0.60 * glow;
            color += label_col * vec_label3(q, float2(b_down.x, b_down.y - 18.0), gh, CH_N, CH_E, CH_T, 0.72, soft) * 0.60 * glow;
        }
        else
        {
            float4 b_cpu  = float4(140.0,  795.0, 516.0, 145.0);
            float4 b_gpu  = float4(702.0,  795.0, 516.0, 145.0);
            float4 b_down = float4(1264.0, 795.0, 516.0, 145.0);

            col4 = wx_graph(col4, q, b_cpu,  past_cpu,  float2(0.0, 100.0),    0.0, cpu_col * glow, soft);
            col4 = wx_graph(col4, q, b_gpu,  past_gpu,  float2(0.0, 100.0),    0.0, gpu_col * glow, soft);
            col4 = wx_graph(col4, q, b_down, past_down, float2(0.01, 1000.0),  1.0, bright_col * glow, soft);

            float base_l = step(b_cpu.x, q.x)  * step(q.x, b_cpu.x + b_cpu.z)   * wx_fill(abs(q.y - (b_cpu.y + b_cpu.w)) - 0.55, soft)
                         + step(b_gpu.x, q.x)  * step(q.x, b_gpu.x + b_gpu.z)   * wx_fill(abs(q.y - (b_gpu.y + b_gpu.w)) - 0.55, soft)
                         + step(b_down.x, q.x) * step(q.x, b_down.x + b_down.z) * wx_fill(abs(q.y - (b_down.y + b_down.w)) - 0.55, soft);
            color = col4.rgb + hair_col * base_l * 0.34 * glow;

            color += label_col * vec_label3(q, float2(b_cpu.x,  b_cpu.y  - 18.0), gh, CH_C, CH_P, CH_U, 0.72, soft) * 0.60 * glow;
            color += label_col * vec_label3(q, float2(b_gpu.x,  b_gpu.y  - 18.0), gh, CH_G, CH_P, CH_U, 0.72, soft) * 0.60 * glow;
            color += label_col * vec_label3(q, float2(b_down.x, b_down.y - 18.0), gh, CH_N, CH_E, CH_T, 0.72, soft) * 0.60 * glow;
        }
    }

    // Soft corner vignette.
    float2 c = uv - 0.5;
    color *= 1.0 - 0.36 * dot(c, c);
    return color;
}
