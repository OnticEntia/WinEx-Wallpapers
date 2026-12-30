// Atmosphere: a live panoramic alpine landscape driven by Open-Meteo weather
// and temperature, designed for single 16:9 and dual-4K 32:9 displays. Native
// DirectWrite readouts float cleanly above the open valley. Temperature shifts
// the atmospheric palette from frost blue (<=0 C) through cool slate (12 C)
// and twilight (20 C) to warm amber (>=30 C), while live WMO codes or the
// "Try a sky" option bring clear night stars, drifting clouds, valley fog,
// rain streaks, falling snow, or sheet-lightning thunderstorms across the
// ridges and wet horizon lake.
//
// All randomness uses a 32-bit integer hash and wrapped monotonic `time` so
// motion stays crisp even after weeks of uptime.

static const float HORIZON_Y = 0.67;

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

float mountain_ridge(float x, float aspect, float base, float amp, float freq, float seed)
{
    float v = noise(float2(x * freq + seed, seed * 0.7)) * 0.58
            + noise(float2(x * freq * 2.15 + seed * 1.9, seed + 4.3)) * 0.29
            + noise(float2(x * freq * 4.6 + seed * 3.1, seed + 11.7)) * 0.13;
    float valley = lerp(0.30, 1.0, smoothstep(0.08, aspect * 0.42, abs(x)));
    return base - v * amp * valley;
}

float pine_row(float2 pt, float count, float max_h, float ground, uint seed_u,
               float aspect, float edge_weight, float aa)
{
    float g = pt.x * count;
    float tree = floor(g);
    uint tu = (uint)(tree + 10000.0);
    float pick = uhash(tu, 0u, seed_u);
    float center_x = (tree + 0.5) / count;

    float valley = smoothstep(aspect * 0.08, aspect * 0.26, abs(center_x));
    float outer = lerp(1.0, smoothstep(aspect * 0.24, aspect * 0.46, abs(center_x)), edge_weight);
    float h_scale = valley * outer;
    if (h_scale < 0.06)
        return 0.0;

    float across = abs(frac(g) - 0.5 - (uhash(tu, 1u, seed_u) - 0.5) * 0.26);
    float h = max_h * (0.48 + 0.52 * pick) * h_scale;
    float up = (ground - pt.y) / max(h, 1e-4);
    if (up > 1.0)
        return 0.0;
    if (up < 0.0)
        return 1.0;

    float tier = frac(up * (5.0 + 3.0 * pick));
    float reach = (1.0 - up) * (0.42 - 0.19 * tier) + 0.015;
    float aa_x = max(aa * count * 1.15, 0.008);
    return smoothstep(reach + aa_x, reach - aa_x, across);
}

// Fast isotropic circular background stars using integer hashing.
float star_field(float2 p, float density, float thresh, uint seed_u, float ui_scale)
{
    float2 g = p * density;
    float2 cell = floor(g);
    float2 f = frac(g) - 0.5;
    uint cx = (uint)(cell.x + 10000.0);
    uint cy = (uint)(cell.y + 10000.0);
    float pick = uhash(cx, cy, seed_u);
    if (pick < thresh)
        return 0.0;

    float2 off = (float2(uhash(cx, cy, seed_u + 13u), uhash(cx, cy, seed_u + 29u)) - 0.5) * 0.65;
    float d_px = length(f - off) * (1080.0 / density);
    float r_s = lerp(0.75, 1.55, frac((pick - thresh) * 23.0)) * ui_scale;
    float twinkle = 0.55 + 0.45 * sin(fmod(time * (0.8 + 1.1 * pick), WX_TAU * 32.0) + pick * 41.0);
    return exp(-sq(d_px / max(r_s, 0.35))) * twinkle;
}

float rain_layer(float2 p, float scale, float speed, float wind, uint seed_u, float aa)
{
    float2 pr = float2(p.x + p.y * wind, p.y - fmod(time * speed, 200.0));
    float2 g = pr * scale;
    float2 cell = floor(g);
    float2 f = frac(g);
    uint cx = (uint)(cell.x + 10000.0);
    uint cy = (uint)(cell.y + 10000.0);
    float pick = uhash(cx, cy, seed_u);
    if (pick < 0.72)
        return 0.0;

    float x_off = 0.25 + 0.50 * uhash(cx, cy, seed_u + 5u);
    float dx = abs(f.x - x_off);
    float streak = smoothstep(0.022 + aa * scale * 0.5, 0.0, dx)
                 * smoothstep(0.05, 0.25, f.y)
                 * smoothstep(0.95, 0.55, f.y);
    return streak * lerp(0.4, 1.0, (pick - 0.72) / 0.28);
}

float snow_layer(float2 p, float scale, float speed, float wind, uint seed_u)
{
    float t_y = fmod(time * speed, 200.0);
    float2 ps = float2(p.x - p.y * wind - t_y * 0.25, p.y - t_y);
    float2 g = ps * scale;
    float2 cell = floor(g);
    float2 f = frac(g) - 0.5;
    uint cx = (uint)(cell.x + 10000.0);
    uint cy = (uint)(cell.y + 10000.0);
    float pick = uhash(cx, cy, seed_u);
    if (pick < 0.68)
        return 0.0;

    float sway = 0.14 * sin(fmod(time * (0.5 + 0.5 * pick), WX_TAU * 32.0) + pick * 29.0);
    float2 off = (float2(uhash(cx, cy, seed_u + 3u), uhash(cx, cy, seed_u + 9u)) - 0.5) * 0.45 + float2(sway, 0.0);
    float d = length(f - off);
    float r = lerp(0.045, 0.095, pick);
    return smoothstep(r, r * 0.2, d) * lerp(0.45, 1.0, pick);
}

float3 temp_palette_horizon(float temp_c)
{
    float3 frost = float3(0.085, 0.155, 0.255); // <= 0 C
    float3 slate = float3(0.095, 0.132, 0.195); // ~12 C
    float3 dusk  = float3(0.135, 0.118, 0.195); // ~20 C
    float3 warm  = float3(0.245, 0.138, 0.082); // >= 30 C

    if (temp_c <= 12.0)
        return lerp(frost, slate, saturate(temp_c / 12.0));
    if (temp_c <= 20.0)
        return lerp(slate, dusk, saturate((temp_c - 12.0) / 8.0));
    return lerp(dusk, warm, saturate((temp_c - 20.0) / 10.0));
}

float3 render_sky_and_land(float2 q, float aspect, float3 zenith, float3 hor_col,
                           float cloud_amt, float fog_amt, float clear_night,
                           float lightning, float wind_s, float aa, float ui_scale)
{
    float sky_t = saturate(q.y / HORIZON_Y);
    float3 col = lerp(zenith, hor_col, pow(sky_t, 1.55));

    // Gentle valley glow opening around x = 0.
    float gap_x = exp(-sq(q.x / max(aspect * 0.36, 0.3)));
    col += hor_col * exp(-sq((q.y - HORIZON_Y) / 0.16)) * (0.28 + 0.38 * gap_x);

    // Clear night stars above the horizon.
    if (clear_night > 0.02 && q.y < HORIZON_Y - 0.05)
    {
        float mask = smoothstep(HORIZON_Y - 0.05, HORIZON_Y - 0.28, q.y) * clear_night;
        float s1 = star_field(q, 38.0, 0.955, 7u, ui_scale) * 0.95;
        float s2 = star_field(q, 76.0, 0.968, 23u, ui_scale) * 0.65;
        col += float3(0.84, 0.90, 1.0) * (s1 + s2) * mask;
    }

    // Layered drifting cloud deck scaled by weather condition.
    float cloud_mask = smoothstep(0.02, 0.22, q.y) * smoothstep(HORIZON_Y - 0.01, HORIZON_Y - 0.22, q.y);
    if (cloud_amt > 0.02 && cloud_mask > 0.01)
    {
        float drift = fmod(time * (0.008 + 0.018 * wind_s), 500.0);
        float c1 = fbm(float2(q.x * 1.15 - drift, q.y * 3.1 + 1.2));
        float c2 = fbm(float2(q.x * 2.35 - drift * 1.45 + 7.4, q.y * 4.8 + 3.1));
        float density = smoothstep(lerp(0.62, 0.24, cloud_amt), 0.86, c1 * 0.65 + c2 * 0.35) * cloud_mask;
        float3 c_col = lerp(hor_col * 0.95 + 0.02, zenith * 0.65 + float3(0.04, 0.05, 0.08), 0.45);
        c_col += float3(0.45, 0.52, 0.72) * lightning * (0.45 + 0.55 * c1);
        col = lerp(col, c_col, density * lerp(0.32, 0.86, cloud_amt));
    }

    // Subtle sheet-lightning sky flash.
    col += float3(0.22, 0.26, 0.38) * lightning * exp(-sq((q.y - 0.28) / 0.28));

    // Three layered misty alpine ridges opening gracefully at the center valley.
    float far_y = mountain_ridge(q.x, aspect, HORIZON_Y - 0.018, 0.22, 1.55, 3.1);
    float far_m = smoothstep(far_y - aa, far_y + aa, q.y);
    float far_haze = exp(-max(q.y - far_y, 0.0) * 14.0);
    float3 far_col = lerp(hor_col * 0.48, zenith * 0.95 + float3(0.014, 0.018, 0.028), saturate((q.y - far_y) * 6.0));
    far_col += hor_col * far_haze * 0.32 + float3(0.18, 0.22, 0.32) * lightning * far_haze * 0.6;
    col = lerp(col, far_col, far_m);

    float mid_y = mountain_ridge(q.x, aspect, HORIZON_Y - 0.005, 0.16, 2.30, 11.4);
    float mid_m = smoothstep(mid_y - aa, mid_y + aa, q.y);
    float3 mid_col = lerp(zenith * 0.72 + float3(0.009, 0.013, 0.020), hor_col * 0.32, exp(-max(HORIZON_Y - q.y, 0.0) * 16.0));
    col = lerp(col, mid_col, mid_m);

    float near_y = mountain_ridge(q.x, aspect, HORIZON_Y + 0.003, 0.10, 3.05, 19.7);
    float near_m = smoothstep(near_y - aa, near_y + aa, q.y);
    float3 near_col = float3(0.009, 0.012, 0.019) + hor_col * 0.06;
    col = lerp(col, near_col, near_m);

    // Conifer treelines framing left and right shores while leaving center valley clear.
    float mid_t = pine_row(q, 17.5, 0.125, HORIZON_Y + 0.004, 17u, aspect, 0.0, aa);
    col = lerp(col, float3(0.010, 0.014, 0.022), mid_t * 0.90);

    float near_t = pine_row(q + float2(0.31, 0.0), 10.0, 0.24, HORIZON_Y + 0.006, 43u, aspect, 0.72, aa);
    col = lerp(col, float3(0.006, 0.008, 0.013), near_t);

    // Drifting valley fog banks hugging the treeline.
    if (fog_amt > 0.02 && abs(q.y - HORIZON_Y) < 0.26)
    {
        float fdrift = fmod(time * (0.012 + 0.015 * wind_s), 500.0);
        float f1 = fbm(float2(q.x * 1.35 - fdrift, q.y * 8.5));
        float band = exp(-sq((q.y - (HORIZON_Y - 0.02)) / lerp(0.06, 0.14, fog_amt)));
        float fog = smoothstep(0.28, 0.80, f1) * band * fog_amt;
        col = lerp(col, hor_col * 0.85 + 0.05, saturate(fog * 0.65));
    }

    return col;
}

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float width_px = max(resolution.x, 1.0);
    float aspect = width_px / height_px;
    float aa = 1.0 / height_px;
    float ui_scale = max(height_px / 1080.0, 0.35);
    float2 p = float2((uv.x - 0.5) * aspect, uv.y);

    // Read live Open-Meteo weather values (falling back to pleasant twilight defaults).
    float temp_raw = (net_has_temp > 0.5) ? net_temp : 16.0;
    float temp_c = (opt_units >= 0.5) ? ((temp_raw - 32.0) * (5.0 / 9.0)) : temp_raw;
    float wmo = (net_has_code > 0.5) ? net_code : 2.0;
    float is_day = (net_has_day > 0.5) ? net_day : 0.0;
    float wind_s = saturate(((net_has_wind > 0.5) ? net_wind : 12.0) / 45.0);

    // Resolve weather mode: 0=live, 1=clear, 2=fog, 3=rain, 4=snow, 5=storm (internal 6=cloudy).
    int mode = 6;
    if (opt_sky < 0.5)
    {
        if (wmo <= 1.5) mode = 1;
        else if (wmo <= 3.5) mode = 6;
        else if (wmo <= 48.5) mode = 2;
        else if (wmo <= 67.5) mode = 3;
        else if (wmo <= 77.5) mode = 4;
        else if (wmo <= 82.5) mode = 3;
        else if (wmo <= 86.5) mode = 4;
        else mode = 5;
    }
    else
    {
        mode = (int)round(opt_sky);
    }

    float cloud_amt = (mode == 1) ? 0.14 : ((mode == 6) ? 0.56 : ((mode == 2) ? 0.65 : ((mode == 3) ? 0.80 : ((mode == 4) ? 0.72 : 0.94))));
    float fog_amt   = (mode == 2) ? 1.00 : ((mode == 3) ? 0.35 : ((mode == 4) ? 0.42 : ((mode == 5) ? 0.40 : 0.16)));
    float rain_amt  = (mode == 3) ? 1.00 : ((mode == 5) ? 1.25 : 0.0);
    float snow_amt  = (mode == 4) ? 1.00 : 0.0;
    float storm_on  = (mode == 5) ? 1.0 : 0.0;
    float clear_night = (mode == 1) ? ((opt_sky >= 0.5) ? 1.0 : lerp(1.0, 0.08, is_day)) : ((mode == 6) ? lerp(0.55, 0.0, is_day) : 0.0);

    // Occasional sheet lightning for thunderstorms (strictly monotonic wrapped time).
    float lightning = 0.0;
    if (storm_on > 0.5)
    {
        uint l_slot = (uint)floor(fmod(time / 7.5, 65536.0));
        float l_age = frac(time / 7.5) * 7.5;
        float trig = step(0.45, uhash(l_slot, 3u, 71u));
        lightning = trig * (exp(-l_age * 11.0) + 0.55 * exp(-abs(l_age - 0.18) * 24.0)) * step(l_age, 0.65);
    }

    // Temperature color mood (always dark enough for crisp white text & icons).
    float3 base_zenith = float3(0.011, 0.016, 0.032);
    float3 base_hor    = float3(0.095, 0.132, 0.195);
    float3 zenith = (opt_temp_mood > 0.5)
        ? lerp(base_zenith, temp_palette_horizon(temp_c) * 0.24, 0.72)
        : base_zenith;
    float3 hor_col = (opt_temp_mood > 0.5)
        ? temp_palette_horizon(temp_c)
        : base_hor;
    if (is_day > 0.5 && opt_sky < 0.5)
    {
        zenith = lerp(zenith, zenith * 1.45 + float3(0.015, 0.022, 0.036), 0.65);
        hor_col = lerp(hor_col, hor_col * 1.32 + float3(0.025, 0.032, 0.044), 0.55);
    }
    if (storm_on > 0.5)
    {
        zenith *= 0.62;
        hor_col *= 0.74;
    }

    // Above waterline vs wet-horizon lake reflection.
    float3 color;
    if (uv.y <= HORIZON_Y)
    {
        color = render_sky_and_land(p, aspect, zenith, hor_col, cloud_amt, fog_amt,
                                    clear_night, lightning, wind_s, aa, ui_scale);
    }
    else
    {
        float depth = uv.y - HORIZON_Y;
        float shore_fade = smoothstep(0.0, 0.018, depth);
        float w_wave = sin(58.0 * log(depth + 0.014) - fmod(time * 0.95, WX_TAU * 32.0) + noise(float2(p.x * 5.0, depth * 18.0)) * 2.4);
        float dx = w_wave * (0.0065 + 0.0045 * wind_s + 0.004 * rain_amt) * shore_fade;
        float dy = w_wave * 0.0032 * shore_fade;
        float2 refl_q = float2(p.x + dx, HORIZON_Y - depth * 0.90 + dy);
        float3 refl = render_sky_and_land(refl_q, aspect, zenith, hor_col, cloud_amt, fog_amt,
                                          clear_night * 0.45, lightning * 0.85, wind_s, aa * 1.4, ui_scale);
        float refl_amt = lerp(0.74, 0.30, saturate(depth * 2.4));
        color = lerp(zenith * 0.55 + float3(0.006, 0.009, 0.016), refl, refl_amt);
        color += lerp(hor_col, float3(0.68, 0.76, 0.90), 0.35) * smoothstep(0.62, 0.98, w_wave) * 0.018 * shore_fade;
    }

    // Subtle soft mist line kissing the waterline.
    color += (hor_col * 0.9 + 0.04) * exp(-sq((uv.y - HORIZON_Y) / 0.005)) * 0.08;

    // Falling rain streaks or gentle multi-depth snow across the full span.
    if (rain_amt > 0.01)
    {
        float wind_tilt = 0.14 + 0.12 * wind_s;
        float r1 = rain_layer(p, 18.0, 2.2, wind_tilt, 101u, aa);
        float r2 = rain_layer(p + float2(0.17, 0.31), 30.0, 3.1, wind_tilt, 211u, aa);
        color += float3(0.68, 0.78, 0.92) * (r1 * 0.22 + r2 * 0.16) * min(rain_amt, 1.3);
    }
    if (snow_amt > 0.01)
    {
        float s1 = snow_layer(p, 11.0, 0.08, 0.18 + 0.20 * wind_s, 307u);
        float s2 = snow_layer(p + float2(0.23, 0.11), 22.0, 0.05, 0.12 + 0.14 * wind_s, 409u);
        float s3 = snow_layer(p + float2(0.41, 0.53), 34.0, 0.035, 0.08 + 0.10 * wind_s, 503u);
        color += float3(0.88, 0.92, 1.0) * (s1 * 0.42 + s2 * 0.28 + s3 * 0.16) * snow_amt;
    }

    // Subtle corner vignette keeps white typography & desktop icons crystal clear.
    float2 c = uv - 0.5;
    color *= 1.0 - 0.34 * dot(c, c);
    return color;
}
