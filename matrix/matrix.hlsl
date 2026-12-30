// Matrix: crisp procedural katakana-inspired vector glyph rain with optional
// 3D depth layers, subtle CRT scanlines, and live reactivity to your whole
// machine. Logical CPU cores (`cores=`) heat individual columns brighter and
// longer, network traffic sends bright white-tipped packet bursts flashing
// downward, open windows catch splashing sparks along their top edges and
// cast soft shadow gaps underneath, bass sends horizontal shock-waves, treble
// sparks rogue glyph flips, volume scales overall glow, and muting ghosts the
// rain into quiet standby. Every animation uses strictly monotonic `time`.

float seg_d(float2 p, float2 a, float2 b)
{
    float2 pa = p - a;
    float2 ba = b - a;
    float h = saturate(dot(pa, ba) / max(dot(ba, ba), 1e-6));
    return length(pa - ba * h);
}

// 24 distinct sleek katakana-inspired & Matrix vector glyphs inside cell uv [0, 1]^2.
float glyph_alpha(float2 uv, float id, float aa)
{
    if (uv.x < 0.10 || uv.x > 0.90 || uv.y < 0.08 || uv.y > 0.92)
        return 0.0;

    int k = (int)clamp(floor(frac(id) * 24.0), 0.0, 23.0);
    float d = 1e5;

    if (k == 0) { // ア
        d = min(d, seg_d(uv, float2(0.20, 0.20), float2(0.82, 0.20)));
        d = min(d, seg_d(uv, float2(0.82, 0.20), float2(0.64, 0.44)));
        d = min(d, seg_d(uv, float2(0.52, 0.34), float2(0.28, 0.84)));
    } else if (k == 1) { // イ
        d = min(d, seg_d(uv, float2(0.76, 0.16), float2(0.20, 0.54)));
        d = min(d, seg_d(uv, float2(0.54, 0.34), float2(0.54, 0.84)));
    } else if (k == 2) { // ウ
        d = min(d, seg_d(uv, float2(0.50, 0.14), float2(0.50, 0.28)));
        d = min(d, seg_d(uv, float2(0.22, 0.28), float2(0.78, 0.28)));
        d = min(d, seg_d(uv, float2(0.22, 0.28), float2(0.22, 0.46)));
        d = min(d, seg_d(uv, float2(0.78, 0.28), float2(0.36, 0.84)));
    } else if (k == 3) { // エ
        d = min(d, seg_d(uv, float2(0.24, 0.20), float2(0.76, 0.20)));
        d = min(d, seg_d(uv, float2(0.50, 0.20), float2(0.50, 0.80)));
        d = min(d, seg_d(uv, float2(0.18, 0.80), float2(0.82, 0.80)));
    } else if (k == 4) { // カ
        d = min(d, seg_d(uv, float2(0.20, 0.34), float2(0.80, 0.34)));
        d = min(d, seg_d(uv, float2(0.80, 0.34), float2(0.72, 0.82)));
        d = min(d, seg_d(uv, float2(0.72, 0.82), float2(0.54, 0.74)));
        d = min(d, seg_d(uv, float2(0.52, 0.16), float2(0.24, 0.82)));
    } else if (k == 5) { // キ
        d = min(d, seg_d(uv, float2(0.22, 0.34), float2(0.78, 0.28)));
        d = min(d, seg_d(uv, float2(0.18, 0.58), float2(0.82, 0.52)));
        d = min(d, seg_d(uv, float2(0.46, 0.16), float2(0.56, 0.84)));
    } else if (k == 6) { // コ
        d = min(d, seg_d(uv, float2(0.22, 0.24), float2(0.78, 0.24)));
        d = min(d, seg_d(uv, float2(0.78, 0.24), float2(0.78, 0.76)));
        d = min(d, seg_d(uv, float2(0.22, 0.76), float2(0.78, 0.76)));
    } else if (k == 7) { // サ
        d = min(d, seg_d(uv, float2(0.18, 0.36), float2(0.82, 0.36)));
        d = min(d, seg_d(uv, float2(0.34, 0.18), float2(0.34, 0.56)));
        d = min(d, seg_d(uv, float2(0.66, 0.16), float2(0.56, 0.84)));
    } else if (k == 8) { // シ
        d = min(d, seg_d(uv, float2(0.24, 0.22), float2(0.40, 0.32)));
        d = min(d, seg_d(uv, float2(0.20, 0.44), float2(0.36, 0.54)));
        d = min(d, seg_d(uv, float2(0.28, 0.82), float2(0.78, 0.34)));
    } else if (k == 9) { // ス
        d = min(d, seg_d(uv, float2(0.22, 0.22), float2(0.78, 0.22)));
        d = min(d, seg_d(uv, float2(0.78, 0.22), float2(0.22, 0.82)));
        d = min(d, seg_d(uv, float2(0.54, 0.52), float2(0.80, 0.82)));
    } else if (k == 10) { // テ
        d = min(d, seg_d(uv, float2(0.28, 0.20), float2(0.72, 0.20)));
        d = min(d, seg_d(uv, float2(0.18, 0.44), float2(0.82, 0.44)));
        d = min(d, seg_d(uv, float2(0.54, 0.44), float2(0.32, 0.84)));
    } else if (k == 11) { // ト
        d = min(d, seg_d(uv, float2(0.36, 0.16), float2(0.36, 0.84)));
        d = min(d, seg_d(uv, float2(0.36, 0.44), float2(0.76, 0.58)));
    } else if (k == 12) { // ナ
        d = min(d, seg_d(uv, float2(0.18, 0.36), float2(0.82, 0.36)));
        d = min(d, seg_d(uv, float2(0.54, 0.16), float2(0.34, 0.84)));
    } else if (k == 13) { // ニ
        d = min(d, seg_d(uv, float2(0.28, 0.34), float2(0.72, 0.34)));
        d = min(d, seg_d(uv, float2(0.18, 0.70), float2(0.82, 0.70)));
    } else if (k == 14) { // ハ
        d = min(d, seg_d(uv, float2(0.40, 0.22), float2(0.20, 0.80)));
        d = min(d, seg_d(uv, float2(0.60, 0.22), float2(0.80, 0.80)));
    } else if (k == 15) { // フ
        d = min(d, seg_d(uv, float2(0.22, 0.24), float2(0.78, 0.24)));
        d = min(d, seg_d(uv, float2(0.78, 0.24), float2(0.32, 0.82)));
    } else if (k == 16) { // ホ
        d = min(d, seg_d(uv, float2(0.18, 0.36), float2(0.82, 0.36)));
        d = min(d, seg_d(uv, float2(0.50, 0.16), float2(0.50, 0.84)));
        d = min(d, seg_d(uv, float2(0.32, 0.54), float2(0.20, 0.76)));
        d = min(d, seg_d(uv, float2(0.68, 0.54), float2(0.80, 0.76)));
    } else if (k == 17) { // ラ
        d = min(d, seg_d(uv, float2(0.28, 0.20), float2(0.72, 0.20)));
        d = min(d, seg_d(uv, float2(0.20, 0.42), float2(0.78, 0.42)));
        d = min(d, seg_d(uv, float2(0.78, 0.42), float2(0.32, 0.84)));
    } else if (k == 18) { // リ
        d = min(d, seg_d(uv, float2(0.30, 0.20), float2(0.30, 0.58)));
        d = min(d, seg_d(uv, float2(0.68, 0.16), float2(0.68, 0.58)));
        d = min(d, seg_d(uv, float2(0.68, 0.58), float2(0.42, 0.84)));
    } else if (k == 19) { // ロ
        d = min(d, seg_d(uv, float2(0.22, 0.22), float2(0.78, 0.22)));
        d = min(d, seg_d(uv, float2(0.22, 0.78), float2(0.78, 0.78)));
        d = min(d, seg_d(uv, float2(0.22, 0.22), float2(0.22, 0.78)));
        d = min(d, seg_d(uv, float2(0.78, 0.22), float2(0.78, 0.78)));
    } else if (k == 20) { // ン
        d = min(d, seg_d(uv, float2(0.24, 0.26), float2(0.40, 0.38)));
        d = min(d, seg_d(uv, float2(0.26, 0.80), float2(0.80, 0.32)));
    } else if (k == 21) { // 0 / slashed zero
        d = min(d, seg_d(uv, float2(0.26, 0.18), float2(0.74, 0.18)));
        d = min(d, seg_d(uv, float2(0.74, 0.18), float2(0.74, 0.82)));
        d = min(d, seg_d(uv, float2(0.26, 0.82), float2(0.74, 0.82)));
        d = min(d, seg_d(uv, float2(0.26, 0.18), float2(0.26, 0.82)));
        d = min(d, seg_d(uv, float2(0.26, 0.76), float2(0.74, 0.24)));
    } else if (k == 22) { // 5
        d = min(d, seg_d(uv, float2(0.24, 0.18), float2(0.76, 0.18)));
        d = min(d, seg_d(uv, float2(0.24, 0.18), float2(0.24, 0.48)));
        d = min(d, seg_d(uv, float2(0.24, 0.48), float2(0.76, 0.48)));
        d = min(d, seg_d(uv, float2(0.76, 0.48), float2(0.76, 0.82)));
        d = min(d, seg_d(uv, float2(0.24, 0.82), float2(0.76, 0.82)));
    } else { // 2
        d = min(d, seg_d(uv, float2(0.24, 0.18), float2(0.76, 0.18)));
        d = min(d, seg_d(uv, float2(0.76, 0.18), float2(0.76, 0.50)));
        d = min(d, seg_d(uv, float2(0.24, 0.50), float2(0.76, 0.50)));
        d = min(d, seg_d(uv, float2(0.24, 0.50), float2(0.24, 0.82)));
        d = min(d, seg_d(uv, float2(0.24, 0.82), float2(0.76, 0.82)));
    }

    float thick = 0.052;
    return smoothstep(thick + aa, max(thick - aa, 0.0), d);
}

// Evaluates one rain layer returning float2(glyph_intensity, head_flash).
float2 matrix_layer(float2 q, float width_q, float scale, float speed_mult, float seed,
                    float bass, float treble, float net_load, float chaos,
                    float win_shadow, float aa_px)
{
    float glyph_size = clamp(opt_size, 0.5, 2.0);
    float dens = clamp(opt_density, 0.25, 2.0);
    float2 cell_sz = float2(20.0, 26.0) * glyph_size / scale;
    float2 gq = q / cell_sz;
    float col = floor(gq.x);
    float row = floor(gq.y);
    float2 cell_uv = frac(gq);

    // Density gate: sparse dramatic rain at 0.25, dense downpour at 2.0.
    float col_on = step(saturate(0.55 - dens * 0.42), hash(float2(col, seed + 31.9)));
    if (col_on < 0.5)
        return float2(0.0, 0.0);

    // Map horizontal column to a logical CPU core for live per-column heat.
    float col_x_uv = frac((col + 0.5) * cell_sz.x / max(width_q, 1.0));
    float core_n = wx_core_count();
    float core_load = (core_n > 0.5) ? saturate(wx_core(floor(col_x_uv * core_n))) : 0.0;

    float col_s1 = hash(float2(col, seed));
    float col_s2 = hash(float2(col, seed + 5.7));
    float col_s3 = hash(float2(col, seed + 13.1));

    // Strictly monotonic time drives stream motion; true positive modulo wraps forever.
    float speed = (3.8 + 7.2 * col_s1) * speed_mult * opt_speed;
    float period_base = lerp(112.0, 34.0, saturate(dens * 0.5));
    float period = period_base * (0.78 + 0.52 * col_s2);
    float head = frac((time * speed + col_s3 * 120.0) / max(period, 1.0)) * period;
    float trail = max(frac((head - row) / max(period, 1.0)) * period, 0.0);

    float len = min((10.0 + 18.0 * hash(float2(col, seed + 21.3)))
                  * (0.85 + 0.48 * core_load)
                  * clamp(opt_length, 0.4, 2.5), period * 0.90);
    float head_mask = smoothstep(1.25, 0.0, trail);
    float tail_mask = exp(-trail / max(len * 0.44, 1.0)) * step(trail, len);

    // Network burst streak: occasional fast white-tipped high-priority packet.
    float burst_mask = 0.0;
    if (net_load > 0.02)
    {
        float b_period = 58.0 + 34.0 * col_s3;
        float b_speed = (12.0 + 14.0 * col_s2) * speed_mult * opt_speed;
        float b_head = frac((time * b_speed + col_s1 * 90.0) / max(b_period, 1.0)) * b_period;
        float b_trail = max(frac((b_head - row) / max(b_period, 1.0)) * b_period, 0.0);
        float b_active = step(1.0 - net_load * 0.65, col_s2);
        burst_mask = b_active * smoothstep(5.5, 0.0, b_trail) * 0.85;
    }

    // Glyph brightness before vector sampling (early out for dark empty cells).
    float heat = 0.72 + 0.58 * core_load;
    float cell_lum = (tail_mask * (0.38 + 0.42 * heat) + head_mask * 1.15 + burst_mask)
                   * win_shadow;
    if (cell_lum < 0.015)
        return float2(0.0, 0.0);

    // Flip glyphs faster at the leading edge; opt_flip=0 holds symbols steady.
    float flip_rate = ((trail < 1.3) ? 9.0 : (0.9 + 1.9 * hash(float2(col, row + seed))))
                    * clamp(opt_flip, 0.0, 2.5);
    float tick = floor(time * flip_rate + hash(float2(col * 1.7, row * 3.1 + seed)) * 37.0);
    float id = hash(float2(col + seed * 13.0, row * 7.3 + tick * 1.9));

    float aa = clamp(aa_px / max(cell_sz.y, 1.0), 0.022, 0.14);
    float g = glyph_alpha(cell_uv, id, aa);

    // Rogue bright glyph flicker sparked by treble or chaos.
    float rogue_trig = smoothstep(0.96 - 0.10 * saturate(treble + chaos * 0.45), 0.995,
                                  hash(float2(col * 3.1 + tick * 0.7, row * 2.3 + seed)));
    float rogue = rogue_trig * (treble * 0.85 + chaos * 0.35) * tail_mask;

    // Subtle horizontal bass shock-wave gliding through the rain.
    float shock = 1.0 + bass * 0.45 * (0.5 + 0.5 * sin(q.y * 0.022 - time * 4.2));

    float body = g * cell_lum * shock + g * rogue * 0.95;
    float head_flash = g * (head_mask * (0.85 + 0.35 * core_load) + burst_mask * 0.85 + rogue * 0.65)
                     * win_shadow;
    return float2(body, head_flash);
}

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float width_px = max(resolution.x, 1.0);
    // Normalize coordinates to 1080p height so glyph scale matches across 16:9, 32:9, and previews.
    float unit = 1080.0 / height_px;
    float2 q = px * unit;
    float width_q = width_px * unit;
    float aa_px = max(unit * 1.15, 0.65);

    // Sound, master volume, and mute state.
    float muted = (opt_sound > 0.5 && sys_muted.w > 0.5 && sys_muted.x > 0.5) ? 1.0 : 0.0;
    float vol_level = (sys_vol.w > 0.5) ? saturate(sys_vol.y) : 0.65;
    float sound_on = (opt_sound > 0.5 && muted < 0.5) ? 1.0 : 0.0;
    float bass = saturate(sound.y * sound_on);
    float treble = saturate(sound.w * sound_on);
    float net_load = saturate(max(sys_down.w > 0.5 ? sys_down.y : 0.0,
                                  sys_up.w > 0.5 ? sys_up.y : 0.0));
    float chaos = clamp(opt_chaos, 0.0, 2.0);
    float glow_scale = ((opt_sound > 0.5)
        ? lerp(lerp(0.55, 1.25, vol_level), 0.34, muted)
        : 1.0) * clamp(opt_glow, 0.3, 2.0);

    // Color palettes: 0 green, 1 theme, 2 amber, 3 ice.
    float3 body_col;
    float3 head_col;
    float3 bg_col;
    if (opt_palette < 0.5)
    {
        body_col = float3(0.08, 0.92, 0.32);
        head_col = float3(0.78, 1.00, 0.86);
        bg_col   = float3(0.004, 0.010, 0.006);
    }
    else if (opt_palette < 1.5)
    {
        body_col = accent;
        head_col = lerp(accent, highlight, 0.82);
        bg_col   = float3(0.005, 0.006, 0.010);
    }
    else if (opt_palette < 2.5)
    {
        body_col = float3(1.00, 0.62, 0.14);
        head_col = float3(1.00, 0.93, 0.78);
        bg_col   = float3(0.010, 0.006, 0.003);
    }
    else
    {
        body_col = float3(0.18, 0.82, 1.00);
        head_col = float3(0.84, 0.96, 1.00);
        bg_col   = float3(0.004, 0.009, 0.014);
    }

    // Open-window rain deflection: top-edge spark pool + soft shadow underneath.
    float win_shadow = 1.0;
    float win_splash = 0.0;
    if (opt_windows > 0.5 && window_count > 0.5)
    {
        int count = min((int)window_count, 16);
        for (int i = 0; i < count; i++)
        {
            float4 w = windows[i];
            float wx0 = w.x * unit;
            float wy0 = w.y * unit;
            float wx1 = (w.x + w.z) * unit;
            float wy1 = (w.y + w.w) * unit;

            // Inset strictly inside Windows 11's invisible DWM frame margin.
            float h_in = smoothstep(wx0 + 5.0, wx0 + 14.0, q.x)
                       * smoothstep(wx1 - 5.0, wx1 - 14.0, q.x);
            if (h_in > 0.01)
            {
                // Tight sparkling splash lip hugging the actual window top edge.
                float d_top = wy0 - q.y;
                if (d_top >= 0.0 && d_top <= 8.5)
                {
                    float spark = hash(float2(floor(q.x * 0.25), floor(time * 14.0) + (float)i * 7.1));
                    float band = exp(-sq((d_top - 1.5) / 2.8)) * (0.45 + 0.55 * spark);
                    win_splash = max(win_splash, h_in * band);
                }
                // Soft shadow/parting veil underneath the window bottom edge.
                float d_bot = q.y - wy1;
                if (d_bot >= 0.0 && d_bot <= 120.0)
                {
                    float shade = exp(-d_bot / 58.0) * 0.72;
                    win_shadow = min(win_shadow, 1.0 - h_in * shade);
                }
            }
        }
    }

    // Subtle horizontal scan-tear offset driven by chaos & bass (monotonic time).
    float tear_band = floor(q.y / 14.0);
    float tear_tick = floor(time * 12.0);
    float tear_trig = step(0.965 - 0.06 * saturate(chaos * 0.5 + bass * 0.5),
                           hash(float2(tear_band, tear_tick)));
    float tear_x = (hash(float2(tear_band + 3.1, tear_tick)) - 0.5) * 18.0 * chaos * tear_trig;
    float2 q_fg = q + float2(tear_x, 0.0);

    // Optional soft slower background depth layer.
    float3 color = bg_col;
    if (opt_depth > 0.5)
    {
        float2 bg = matrix_layer(q + float2(13.0, 7.0), width_q, 0.65, 0.42, 41.3,
                                 bass, treble, net_load * 0.6, chaos * 0.5,
                                 lerp(1.0, win_shadow, 0.6), aa_px * 1.4);
        color += body_col * bg.x * 0.24 * glow_scale;
        color += head_col * bg.y * 0.14 * glow_scale;
    }

    // Sharp foreground rain layer with subtle RGB split on high chaos / bass hits.
    float split = (chaos * 0.9 + bass * 1.1) * tear_trig * 3.2;
    float2 fg = matrix_layer(q_fg, width_q, 1.0, 1.0, 7.1,
                             bass, treble, net_load, chaos, win_shadow, aa_px);
    if (split > 0.25)
    {
        float2 fg_r = matrix_layer(q_fg + float2(split, 0.0), width_q, 1.0, 1.0, 7.1,
                                   bass, treble, net_load, chaos, win_shadow, aa_px);
        float2 fg_b = matrix_layer(q_fg - float2(split, 0.0), width_q, 1.0, 1.0, 7.1,
                                   bass, treble, net_load, chaos, win_shadow, aa_px);
        color += float3(body_col.r * fg_r.x, body_col.g * fg.x, body_col.b * fg_b.x) * 0.88 * glow_scale;
    }
    else
    {
        color += body_col * fg.x * 0.88 * glow_scale;
    }

    // Crisp leading head flares & soft phosphor glow halo (splash gated by live streams).
    float splash_gate = win_splash * saturate(fg.x * 2.5 + 0.15);
    color += head_col * fg.y * 0.72 * glow_scale;
    color += body_col * (fg.x * 0.18 + splash_gate * 0.42) * glow_scale;
    color += head_col * splash_gate * 0.32 * glow_scale;

    // Subtle CRT scanlines (normalized softly for previews).
    if (opt_scanlines > 0.5)
    {
        float scan = 0.90 + 0.10 * sin(px.y * WX_PI * 0.85);
        color *= lerp(1.0, scan, saturate(height_px / 600.0));
    }

    // Soft phosphor ambience & corner vignette.
    float2 c = uv - 0.5;
    color *= 1.0 - 0.38 * dot(c, c);
    return color;
}
