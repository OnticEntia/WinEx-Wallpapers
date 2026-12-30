// Matrix: crisp falling rain built from a 128-character glyph atlas
// (`glyphs.png`: 48 Japanese katakana, 48 horizontally mirrored katakana,
// 16 digits and terminal symbols, and 16 kanji/cyber symbols), with
// optional 3D depth layers, subtle CRT scanlines, and live machine
// reactivity. All randomness uses a 32-bit integer hash so glyphs stay
// richly varied even after weeks of uptime with zero float32 sin() collapse.
// Each individual drop gets its own skewed length (short bursts, medium
// trails, and long curtains) wrapped cleanly by wave index so streams never
// pile up along the bottom at any glyph size, density, or monitor height.
//
// `reads=audio,cpu,network,windows,volume` heats columns by logical CPU
// core (`cores=`), flashes white-tipped network packet bursts, catches
// tight splash sparks along open window top edges with soft shadow gaps
// underneath, ripples with bass, sparks rogue flips on treble, scales glow
// with master volume, and ghosts the rain when muted.

uint uhash_u(uint x, uint y, uint z)
{
    uint h = x * 374761393u + y * 668265263u + z * 2147483647u;
    h = (h ^ (h >> 13)) * 1274126177u;
    return h ^ (h >> 16);
}

float uhash(uint x, uint y, uint z)
{
    return (float)(uhash_u(x, y, z) & 0x00ffffffu) * (1.0 / 16777216.0);
}

// Samples one glyph from the 16x8 128-character atlas (`glyphs.png`).
float glyph_alpha(float2 cell_uv, uint glyph_idx)
{
    if (cell_uv.x < 0.04 || cell_uv.x > 0.96 || cell_uv.y < 0.04 || cell_uv.y > 0.96)
        return 0.0;
    uint gx = glyph_idx & 15u;
    uint gy = (glyph_idx >> 4) & 7u;
    float2 inset = lerp(float2(0.06, 0.06), float2(0.94, 0.94), cell_uv);
    float2 atlas_uv = (float2((float)gx, (float)gy) + inset) / float2(16.0, 8.0);
    return wallpaper.SampleLevel(wallpaper_sampler, atlas_uv, 0).r;
}

// Evaluates one rain layer returning float2(glyph_intensity, head_flash).
float2 matrix_layer(float2 q, float width_q, float scale, float speed_mult, uint seed_u,
                    float bass, float treble, float net_load, float chaos,
                    float win_shadow)
{
    float glyph_size = clamp(opt_size, 0.5, 2.0);
    float dens = clamp(opt_density, 0.25, 2.0);
    float2 cell_sz = float2(20.0, 24.0) * glyph_size / scale;
    float2 gq = q / cell_sz;
    float col = floor(gq.x);
    float row = floor(gq.y);
    float2 cell_uv = frac(gq);

    uint col_u = (uint)(col + 10000.0);
    uint row_u = (uint)(row + 10000.0);

    // Density gate: sparse dramatic rain at 0.25, dense downpour at 2.0.
    float col_on = step(saturate(0.55 - dens * 0.42), uhash(col_u, 0u, seed_u + 31u));
    if (col_on < 0.5)
        return float2(0.0, 0.0);

    // Map horizontal column to a logical CPU core for live per-column heat.
    float col_x_uv = frac((col + 0.5) * cell_sz.x / max(width_q, 1.0));
    float core_n = wx_core_count();
    float core_load = (core_n > 0.5) ? saturate(wx_core(floor(col_x_uv * core_n))) : 0.0;

    float col_s1 = uhash(col_u, 1u, seed_u);
    float col_s2 = uhash(col_u, 5u, seed_u + 7u);
    float col_s3 = uhash(col_u, 13u, seed_u + 11u);

    // Wave-indexed wrap on strictly monotonic time: zero negative trails ever.
    float speed = (3.6 + 7.4 * col_s1) * speed_mult * opt_speed;
    float period_base = lerp(120.0, 44.0, saturate(dens * 0.5));
    float period = period_base * (0.58 + 1.28 * col_s2);
    float pos = time * speed + col_s3 * 120.0;
    float raw_wave = floor((pos - row) / max(period, 1.0));
    float trail = max(pos - row - raw_wave * period, 0.0);
    uint wave_u = (uint)(raw_wave + 1000000.0);

    // Skewed per-drop length: short 4-10 char drops, medium trails, long curtains.
    float u_len = uhash(col_u, wave_u, seed_u + 21u);
    float base_len = lerp(4.0, 40.0, u_len * u_len * 0.65 + u_len * 0.35);
    float len = clamp(base_len * (0.80 + 0.55 * core_load) * clamp(opt_length, 0.4, 2.5),
                      3.0, period * 0.85);
    float head_mask = smoothstep(1.25, 0.0, trail);
    float tail_mask = exp(-trail / max(len * 0.44, 1.0)) * step(trail, len);

    // Network burst streak: fast white-tipped packet using the same safe wrap.
    float burst_mask = 0.0;
    if (net_load > 0.02)
    {
        float b_period = 58.0 + 34.0 * col_s3;
        float b_speed = (12.0 + 14.0 * col_s2) * speed_mult * opt_speed;
        float b_pos = time * b_speed + col_s1 * 90.0;
        float b_wave = floor((b_pos - row) / max(b_period, 1.0));
        float b_trail = max(b_pos - row - b_wave * b_period, 0.0);
        float b_active = step(1.0 - net_load * 0.65, uhash(col_u, (uint)(b_wave + 1000000.0), seed_u + 89u));
        burst_mask = b_active * smoothstep(5.5, 0.0, b_trail) * 0.85;
    }

    // Early out for dark empty cells before sampling the glyph atlas.
    float heat = 0.72 + 0.58 * core_load;
    float cell_lum = (tail_mask * (0.38 + 0.42 * heat) + head_mask * 1.15 + burst_mask)
                   * win_shadow;
    if (cell_lum < 0.015)
        return float2(0.0, 0.0);

    // Long-uptime safe flip tick & 128-glyph integer hash selection.
    float flip_rate = ((trail < 1.3) ? 9.0 : (0.9 + 1.9 * uhash(col_u, row_u, seed_u + 53u)))
                    * clamp(opt_flip, 0.0, 2.5);
    float phase = uhash(col_u, row_u, seed_u + 67u);
    uint tick_u = (uint)floor(fmod(time * flip_rate, 65536.0) + phase * 4096.0);
    uint glyph_idx = uhash_u(col_u + tick_u * 13u, row_u + wave_u * 7u, seed_u + tick_u * 3u) & 127u;
    float g = glyph_alpha(cell_uv, glyph_idx);

    // Rogue bright glyph flicker sparked by treble or chaos.
    float rogue_r = uhash(col_u * 3u + tick_u, row_u * 5u, seed_u + 97u);
    float rogue_trig = smoothstep(0.96 - 0.10 * saturate(treble + chaos * 0.45), 0.995, rogue_r);
    float rogue = rogue_trig * (treble * 0.85 + chaos * 0.35) * tail_mask;

    // Subtle horizontal bass shock-wave gliding through the rain.
    float shock = 1.0 + bass * 0.45 * (0.5 + 0.5 * sin(q.y * 0.022 - fmod(time * 4.2, WX_TAU)));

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

    // Open-window rain deflection: DWM-inset top-edge splash lip + soft shadow underneath.
    float win_shadow = 1.0;
    float win_splash = 0.0;
    if (opt_windows > 0.5 && window_count > 0.5)
    {
        uint sp_tick = (uint)floor(fmod(time * 14.0, 65536.0));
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
                float d_top = wy0 - q.y;
                if (d_top >= 0.0 && d_top <= 8.5)
                {
                    uint sp_x = (uint)max(floor(q.x * 0.25), 0.0);
                    float spark = uhash(sp_x, sp_tick, (uint)(i + 1) * 7u);
                    float band = exp(-sq((d_top - 1.5) / 2.8)) * (0.45 + 0.55 * spark);
                    win_splash = max(win_splash, h_in * band);
                }
                float d_bot = q.y - wy1;
                if (d_bot >= 0.0 && d_bot <= 120.0)
                {
                    float shade = exp(-d_bot / 58.0) * 0.72;
                    win_shadow = min(win_shadow, 1.0 - h_in * shade);
                }
            }
        }
    }

    // Subtle horizontal scan-tear offset driven by chaos & bass (integer hash, monotonic time).
    uint tear_band = (uint)max(floor(q.y / 14.0), 0.0);
    uint tear_tick = (uint)floor(fmod(time * 12.0, 65536.0));
    float tear_trig = step(0.965 - 0.06 * saturate(chaos * 0.5 + bass * 0.5),
                           uhash(tear_band, tear_tick, 19u));
    float tear_x = (uhash(tear_band + 3u, tear_tick, 29u) - 0.5) * 18.0 * chaos * tear_trig;
    float2 q_fg = q + float2(tear_x, 0.0);

    // Optional soft slower background depth layer.
    float3 color = bg_col;
    if (opt_depth > 0.5)
    {
        float2 bg = matrix_layer(q + float2(13.0, 7.0), width_q, 0.65, 0.42, 41u,
                                 bass, treble, net_load * 0.6, chaos * 0.5,
                                 lerp(1.0, win_shadow, 0.6));
        color += body_col * bg.x * 0.24 * glow_scale;
        color += head_col * bg.y * 0.14 * glow_scale;
    }

    // Sharp foreground rain layer with subtle RGB split on high chaos / bass hits.
    float split = (chaos * 0.9 + bass * 1.1) * tear_trig * 3.2;
    float2 fg = matrix_layer(q_fg, width_q, 1.0, 1.0, 7u,
                             bass, treble, net_load, chaos, win_shadow);
    if (split > 0.25)
    {
        float2 fg_r = matrix_layer(q_fg + float2(split, 0.0), width_q, 1.0, 1.0, 7u,
                                   bass, treble, net_load, chaos, win_shadow);
        float2 fg_b = matrix_layer(q_fg - float2(split, 0.0), width_q, 1.0, 1.0, 7u,
                                   bass, treble, net_load, chaos, win_shadow);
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
