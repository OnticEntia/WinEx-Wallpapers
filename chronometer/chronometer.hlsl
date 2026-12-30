// Chronometer: an architectural desktop instrument surface etched directly
// into dark midnight obsidian with zero boxes or card borders. Responsive %
// coordinates align the shader dials and frameless `wx_graph` ribbons with
// native DirectWrite `text=` readouts across both 16:9 and dual-4K 32:9.
//
// Left dial: precision horological chronometer with outer master-volume arc,
// optional 64-band audio corona, sweeping hands, and center jewel cap.
// Right cluster: total CPU arc, per-core radial petal ring (`cores=`), three
// frameless satellite sub-dials (GPU/temp, memory, disk/network), and four
// borderless rolling `wx_graph` history ribbons.
//
// `reads=cpu,memory,gpu,network,disk,audio,volume` drives every instrument.

static const float3 AMBER = float3(1.00, 0.62, 0.24);

float3 load_color(float load, float3 base_col, float3 hot_col)
{
    return lerp(base_col, hot_col, smoothstep(0.75, 0.92, load));
}

float3 draw_subdial(float3 color, float2 q, float2 centre, float r, float val,
                    float3 arc_col, float3 dim_col, float glow, float soft)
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

    return color;
}

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float width_px = max(resolution.x, 1.0);
    float unit = 1080.0 / height_px;
    float2 q = px * unit;
    float2 canvas = resolution * unit;
    float soft = max(1.15, unit * 1.15);
    float glow = clamp(opt_glow, 0.4, 1.8);
    bool show_grid = (opt_grid > 0.5);

    // Live machine readings (safe defaults if unavailable).
    float cpu_v = (sys_cpu.w > 0.5) ? saturate(sys_cpu.y) : saturate(stats.x);
    float mem_v = (sys_mem.w > 0.5) ? saturate(sys_mem.y) : saturate(stats.y);
    float gpu_v = (sys_gpu.w > 0.5) ? saturate(sys_gpu.y) : 0.0;
    float gtemp_c = (sys_gtemp.w > 0.5) ? sys_gtemp.x : 0.0;
    float disk_v = (sys_disk.w > 0.5) ? saturate(sys_disk.y) : 0.0;
    float down_v = (sys_down.w > 0.5) ? saturate(sys_down.y) : 0.0;
    float up_v = (sys_up.w > 0.5) ? saturate(sys_up.y) : 0.0;
    float vol_v = (sys_vol.w > 0.5) ? saturate(sys_vol.y) : 0.55;
    float muted = (sys_muted.w > 0.5 && sys_muted.x > 0.5) ? 1.0 : 0.0;

    float3 bg = float3(0.006, 0.007, 0.012);
    float3 hair_col = lerp(float3(0.28, 0.34, 0.44), accent, 0.35);
    float3 main_col = accent;
    float3 bright_col = lerp(accent, highlight, 0.72);
    float3 cool_col = lerp(accent, float3(0.42, 0.72, 0.96), 0.45);
    float3 gpu_col = (gtemp_c > 75.0)
        ? lerp(main_col, AMBER, saturate((gtemp_c - 75.0) / 15.0))
        : load_color(gpu_v, bright_col, AMBER);
    float3 cpu_col = load_color(cpu_v, main_col, AMBER);

    // Unified responsive % layout aligned identically with module.txt `text=`.
    float2 c1     = float2(canvas.x * 0.25, canvas.y * 0.43);
    float  R      = 215.0;
    float2 c2     = float2(canvas.x * 0.75, canvas.y * 0.36);
    float  RT     = 148.0;
    float2 s_gpu  = float2(canvas.x * 0.62, canvas.y * 0.62);
    float2 s_mem  = float2(canvas.x * 0.75, canvas.y * 0.62);
    float2 s_disk = float2(canvas.x * 0.88, canvas.y * 0.62);
    float  RS     = 56.0;

    float3 color = bg;
    float d_pool1 = length(q - c1) / R;
    float d_pool2 = length(q - c2) / RT;
    color += accent * exp(-d_pool1 * d_pool1 * 1.45) * 0.048 * glow;
    color += accent * exp(-d_pool2 * d_pool2 * 1.35) * 0.044 * glow;

    // Subtle architectural drafting hairlines & edge compass ticks.
    if (show_grid)
    {
        float h_line = wx_fill(abs(q.y - c1.y) - 0.4, soft);
        float c_cross = (wx_fill(abs(q.x - c1.x) - 0.4, soft) * step(abs(q.y - c1.y), R * 1.45))
                      + (wx_fill(abs(q.x - c2.x) - 0.4, soft) * step(abs(q.y - c2.y), RT * 1.45));
        float edge_x = min(q.x, canvas.x - q.x);
        float edge_y = min(q.y, canvas.y - q.y);
        float corner = step(edge_x, 42.0) * wx_fill(abs(edge_y - 26.0) - 0.65, soft)
                     + step(edge_y, 42.0) * wx_fill(abs(edge_x - 26.0) - 0.65, soft);
        color += hair_col * (h_line * 0.085 + c_cross * 0.075 + corner * 0.28) * glow;
    }

    // LEFT DIAL: Chronometer + Volume Arc + 64-Band Audio Corona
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

    // Concentric outer master volume arc (dims cleanly when muted).
    float r_vol = R + 20.0;
    color += hair_col * wx_fill(abs(r1 - r_vol) - 0.5, soft) * 0.20 * glow;
    if (vol_v > 0.002)
    {
        float d_vol = wx_arc(q, c1, r_vol, vol_v);
        float3 v_col = (muted > 0.5) ? hair_col * 0.5 : bright_col;
        float v_alpha = (muted > 0.5) ? 0.35 : 0.78;
        color += v_col * wx_fill(d_vol - 1.8, soft) * v_alpha * glow;
        color += v_col * exp(-max(d_vol, 0.0) / 8.0) * (muted > 0.5 ? 0.02 : 0.11) * glow;
    }

    // Optional mirrored 64-band Audio Corona (stays cleanly inside VOLUME label).
    if (opt_sound > 0.5 && muted < 0.5)
    {
        float r_cbase = R + 32.0;
        if (r1 >= r_cbase - 2.0 && r1 <= r_cbase + 54.0)
        {
            float band_turn = frac(t1 * 64.0 + 0.5) - 0.5;
            float d_ray = abs(band_turn) * (WX_TAU * r_cbase / 64.0);
            float ray_idx = floor(t1 * 64.0) / 64.0;
            float sym_x = abs(ray_idx * 2.0 - 1.0);
            float amp_s = saturate(wx_spectrum(sym_x));
            float len_s = 2.0 + amp_s * 46.0;
            float ray = wx_fill(d_ray - 1.05, soft)
                      * step(r_cbase, r1)
                      * smoothstep(r_cbase + len_s + 2.0, r_cbase + len_s - 2.0, r1);
            float3 ray_col = lerp(main_col, bright_col, amp_s);
            color += ray_col * ray * (0.14 + 0.68 * amp_s) * glow;
        }
    }

    // Sweeping hour, minute, and seconds hands + center jewel cap.
    float sec_turn = frac(clock.z / 60.0);
    float min_turn = frac(clock.y / 60.0);
    float hr_turn  = frac(fmod(clock.x, 12.0) / 12.0);

    float d_hr  = wx_segment(q, wx_hand(c1, hr_turn, -16.0),  wx_hand(c1, hr_turn, R * 0.52));
    float d_min = wx_segment(q, wx_hand(c1, min_turn, -22.0), wx_hand(c1, min_turn, R * 0.76));
    float d_sec = wx_segment(q, wx_hand(c1, sec_turn, -30.0), wx_hand(c1, sec_turn, R * 0.88));

    color += lerp(main_col, float3(0.95, 0.96, 1.0), 0.45) * wx_fill(d_hr - 2.6, soft) * 0.90 * glow;
    color += lerp(main_col, float3(0.96, 0.97, 1.0), 0.65) * wx_fill(d_min - 1.85, soft) * 0.92 * glow;
    color += bright_col * wx_fill(d_sec - 0.95, soft) * 0.95 * glow;
    color += bright_col * exp(-max(d_sec, 0.0) / 6.0) * 0.14 * glow;

    float d_cap = wx_circle(q, c1, 5.5);
    color = lerp(color, bg, wx_fill(d_cap, soft));
    color += bright_col * wx_fill(abs(d_cap) - 1.4, soft) * 0.95 * glow;

    // RIGHT TELEMETRY CLUSTER: CPU Arc + Per-Core Petals + 3 Satellite Sub-Dials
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
            float spoke_w = clamp((WX_TAU * r_in / n_cores) * 0.19, 1.4, 5.0);
            float len_c = 5.0 + cl * r_span;
            float petal = wx_fill(d_spoke - spoke_w, soft)
                        * step(r_in, r2)
                        * smoothstep(r_in + len_c + 1.5, r_in + len_c - 1.5, r2);
            float3 p_col = load_color(cl, main_col, AMBER);
            color += p_col * petal * (0.28 + 0.68 * cl) * glow;
            float track = wx_fill(d_spoke - 0.6, soft) * step(r_in, r2) * step(r2, r_in + r_span);
            color += hair_col * track * 0.16 * glow;
        }
    }

    // Three frameless satellite sub-dials (GPU, Memory, Disk + dual Network arcs).
    color = draw_subdial(color, q, s_gpu,  RS, gpu_v,  gpu_col,    hair_col, glow, soft);
    color = draw_subdial(color, q, s_mem,  RS, mem_v,  cool_col,   hair_col, glow, soft);
    color = draw_subdial(color, q, s_disk, RS, disk_v, bright_col, hair_col, glow, soft);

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

    // Frameless rolling history ribbons (`wx_graph`, zero enclosing boxes).
    if (opt_graphs > 0.5)
    {
        float4 col4 = float4(color, 1.0);
        float gy = canvas.y * 0.81;
        float gh = canvas.y * 0.11;
        float4 b_mem  = float4(canvas.x * 0.08, gy, canvas.x * 0.34, gh);
        float4 b_cpu  = float4(canvas.x * 0.56, gy, canvas.x * 0.11, gh);
        float4 b_gpu  = float4(canvas.x * 0.69, gy, canvas.x * 0.11, gh);
        float4 b_down = float4(canvas.x * 0.82, gy, canvas.x * 0.11, gh);

        col4 = wx_graph(col4, q, b_mem,  past_mem,  float2(0.0, 100.0),   0.0, cool_col * glow, soft);
        col4 = wx_graph(col4, q, b_cpu,  past_cpu,  float2(0.0, 100.0),   0.0, cpu_col * glow, soft);
        col4 = wx_graph(col4, q, b_gpu,  past_gpu,  float2(0.0, 100.0),   0.0, gpu_col * glow, soft);
        col4 = wx_graph(col4, q, b_down, past_down, float2(0.01, 1000.0), 1.0, bright_col * glow, soft);

        float base_l = step(b_mem.x, q.x)  * step(q.x, b_mem.x + b_mem.z)   * wx_fill(abs(q.y - (b_mem.y + b_mem.w)) - 0.55, soft)
                     + step(b_cpu.x, q.x)  * step(q.x, b_cpu.x + b_cpu.z)   * wx_fill(abs(q.y - (b_cpu.y + b_cpu.w)) - 0.55, soft)
                     + step(b_gpu.x, q.x)  * step(q.x, b_gpu.x + b_gpu.z)   * wx_fill(abs(q.y - (b_gpu.y + b_gpu.w)) - 0.55, soft)
                     + step(b_down.x, q.x) * step(q.x, b_down.x + b_down.z) * wx_fill(abs(q.y - (b_down.y + b_down.w)) - 0.55, soft);
        color = col4.rgb + hair_col * base_l * 0.34 * glow;
    }

    float2 c = uv - 0.5;
    color *= 1.0 - 0.36 * dot(c, c);
    return color;
}
