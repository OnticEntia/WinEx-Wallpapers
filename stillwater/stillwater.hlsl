// Stillwater: a panoramic mountain lake drawn entirely by the shader so it
// stays razor-sharp from a single 16:9 screen up to a dual-4K 32:9 span.
// The Sun and Moon trace real 24-hour arcs across the sky, rising and setting
// behind three layered mountain ridges while directional clouds, atmospheric
// scattering, ridge rim haze, mist, fireflies, pier lantern warmth, and
// mirrored water glitter paths transform seamlessly from dawn through alpine
// midday, golden sunset, and starry night.
//
// `reads=audio,cpu,gpu,network,windows,pointer` lets the lake respond
// organically to your machine: the sky tracks the clock (or preset), the moon
// follows the real lunar phase from date, water swells and glints with sound,
// stars and fireflies stir with CPU load, the pier lantern glows warmer with
// GPU load, clouds and shoreline mist rise with network traffic, open windows
// shimmer on the lake, and optional pointer ripples radiate across the water.
// Periodic motion uses wrapped monotonic `time` for crisp long-uptime stability.

static const float HORIZON_Y = 0.62;
static const float T_WRAP = 201.06193; // WX_TAU * 32.0

float mountain_ridge(float x, float aspect, float base, float amp, float freq, float seed)
{
    float v = noise(float2(x * freq + seed, seed * 0.7)) * 0.58
            + noise(float2(x * freq * 2.15 + seed * 1.9, seed + 4.3)) * 0.29
            + noise(float2(x * freq * 4.6 + seed * 3.1, seed + 11.7)) * 0.13;
    float valley = lerp(0.32, 1.0, smoothstep(0.08, aspect * 0.42, abs(x)));
    return base - v * amp * valley;
}

float star_layer(float2 p, float density, float threshold, float seed, float cpu_load, float aa)
{
    float2 g = p * density;
    float2 cell = floor(g);
    float2 f = frac(g) - 0.5;
    float pick = hash(cell + seed);
    if (pick < threshold)
        return 0.0;

    float2 offset = (float2(hash(cell + seed + 13.7), hash(cell + seed + 41.3)) - 0.5) * 0.68;
    float d = length(f - offset);
    float min_sz = max(aa * density * 0.95, 0.042);
    float sz = max(lerp(0.042, 0.082, frac((pick - threshold) * 23.7)), min_sz);
    float core = exp(-sq(d / sz));
    float tw_depth = lerp(0.35, 0.72, cpu_load);
    float t_s = fmod(time * (0.75 + 1.05 * pick), T_WRAP);
    float twinkle = (1.0 - tw_depth * 0.5) + (tw_depth * 0.5) * sin(t_s + pick * 41.0);
    return core * twinkle * lerp(0.55, 1.0, frac(pick * 71.3));
}

// A row of anti-aliased tiered conifers standing on y = `ground`.
float pine_row(float2 pt, float count, float max_h, float ground, float seed,
               float aspect, float lantern_x, float skip_pier, float edge_weight, float aa)
{
    float g = pt.x * count;
    float tree = floor(g);
    float pick = hash(float2(tree, seed));
    float center_x = (tree + 0.5) / count;

    float valley = smoothstep(aspect * 0.08, aspect * 0.24, abs(center_x));
    float outer = lerp(1.0, smoothstep(aspect * 0.26, aspect * 0.46, abs(center_x)), edge_weight);
    float pier_clear = lerp(1.0, smoothstep(0.07, 0.17, abs(center_x - (lantern_x - 0.04))), skip_pier);
    float h_scale = valley * outer * pier_clear;
    if (h_scale < 0.06)
        return 0.0;

    float across = abs(frac(g) - 0.5 - (hash(float2(tree, seed + 4.1)) - 0.5) * 0.28);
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

float3 render_above(float2 q, float aspect, float2 sun_p, float sun_vis,
                    float2 moon_p, float lunar_phase, float moon_illum, float moon_vis,
                    float pier_x, float2 lantern_p, float flicker, float lantern_power,
                    float night_amt, float golden, float day_amt,
                    float cpu_load, float net_breeze, float is_refl, float aa)
{
    float sky_t = saturate(q.y / HORIZON_Y);

    // 24-hour sky gradient: indigo night -> Nordic alpine cobalt day -> warm golden twilight.
    float3 night_zenith  = float3(0.012, 0.017, 0.032);
    float3 night_horizon = lerp(float3(0.095, 0.132, 0.195), accent * 0.48 + 0.05, opt_tint * 0.40);
    float3 day_zenith    = float3(0.055, 0.125, 0.245);
    float3 day_horizon   = lerp(float3(0.220, 0.340, 0.480), accent * 0.28 + 0.20, opt_tint * 0.24);

    float3 zenith = lerp(night_zenith, day_zenith, day_amt);
    float3 horizon_col = lerp(night_horizon, day_horizon, day_amt);
    float3 col = lerp(zenith, horizon_col, pow(sky_t, 1.50));

    // Soft valley horizon haze.
    float gap_x = exp(-sq(q.x / max(aspect * 0.36, 0.3)));
    col += lerp(float3(0.042, 0.058, 0.088), float3(0.085, 0.125, 0.175), day_amt)
         * exp(-sq((q.y - HORIZON_Y) / 0.14)) * (0.50 + 0.50 * gap_x);

    // Dawn / dusk golden bloom anchored horizontally around the rising or setting Sun.
    float d_sun = length(q - sun_p);
    float sun_side = exp(-sq((q.x - sun_p.x) / max(aspect * 0.34, 0.35)));
    if (golden > 0.01)
    {
        float amber_band  = golden * exp(-sq((q.y - (HORIZON_Y - 0.045)) / 0.14)) * (0.28 + 0.72 * sun_side);
        float peach_band  = golden * exp(-sq((q.y - (HORIZON_Y - 0.12)) / 0.15)) * (0.22 + 0.78 * sun_side);
        float violet_band = golden * exp(-sq((q.y - (HORIZON_Y - 0.26)) / 0.18));
        col += float3(0.36, 0.145, 0.055) * amber_band;
        col += float3(0.18, 0.085, 0.075) * peach_band;
        col += float3(0.068, 0.036, 0.088) * violet_band;
    }

    // Moon halo scaled by true lunar illumination (dim New Moon -> bright Full Moon).
    float moon_light = lerp(0.18, 1.25, moon_illum);
    float d_moon = length(q - moon_p);
    float3 moon_tint = lerp(float3(0.84, 0.90, 1.0), highlight, 0.18);
    if (moon_vis > 0.01)
        col += moon_tint * (exp(-d_moon * 6.5) * 0.16 + exp(-d_moon * 2.2) * 0.065) * moon_vis * moon_light;

    // Sun Mie scattering & warm atmospheric glow (drawn before mountains so ridges occlude it!).
    float3 sun_tint = lerp(float3(1.00, 0.56, 0.24), float3(1.00, 0.94, 0.80), saturate(day_amt * 0.85 + (1.0 - golden) * 0.3));
    if (sun_vis > 0.01)
    {
        float mie = exp(-d_sun * 2.8) * (0.20 + 0.28 * golden)
                  + exp(-d_sun * 8.5) * (0.32 + 0.22 * golden);
        col += sun_tint * mie * sun_vis;
    }

    // Drifting directional clouds: golden-peach near Sun at dawn/dusk, silver-white by day, moonlit at night.
    float cloud_mask = smoothstep(0.04, 0.22, q.y) * smoothstep(HORIZON_Y - 0.03, HORIZON_Y - 0.26, q.y);
    float cloud_v = 0.0;
    if (cloud_mask > 0.01)
    {
        float c_drift = fmod(time * 0.007, 500.0);
        cloud_v = fbm(float2(q.x * 1.1 - c_drift, q.y * 3.3 + 1.4));
        float cloud = smoothstep(0.42, 0.80, cloud_v) * cloud_mask;
        float sun_lit = exp(-d_sun * 1.8) * saturate(sun_vis + golden * 0.5);
        float moon_lit = exp(-d_moon * 2.6) * moon_vis * moon_light;

        float3 c_night = lerp(float3(0.045, 0.060, 0.090), moon_tint * 0.34, 0.25 + 0.75 * moon_lit);
        float3 c_day   = lerp(float3(0.16, 0.22, 0.30), float3(0.48, 0.54, 0.62), 0.35 + 0.65 * sun_lit);
        float3 c_gold  = lerp(float3(0.22, 0.14, 0.18), float3(0.85, 0.42, 0.22), sun_lit * 0.85 + 0.15 * sun_side);
        float3 cloud_col = lerp(c_night, c_day, day_amt);
        cloud_col = lerp(cloud_col, c_gold, golden * 0.82);

        float cloud_gain = 0.42 + 0.18 * net_breeze;
        col = lerp(col, col + cloud_col * cloud_gain, cloud * (is_refl > 0.5 ? 0.52 : 0.72));
    }

    // Crisp twinkling stars stirred by CPU load, fading cleanly as the Sun rises.
    float star_sky = smoothstep(HORIZON_Y - 0.05, HORIZON_Y - 0.22, q.y)
                   * smoothstep(0.78, 0.42, cloud_v)
                   * smoothstep(0.05, 0.14, d_moon);
    float star_vis = night_amt;
    if (star_sky > 0.01 && star_vis > 0.01)
    {
        float stars = star_layer(q, 38.0, 0.955, 3.7, cpu_load, aa) * 1.05
                    + star_layer(q, 72.0, 0.966, 19.3, cpu_load, aa) * 0.85 * lerp(0.70, 1.35, cpu_load);
        col += lerp(float3(0.88, 0.93, 1.0), highlight, 0.20)
             * stars * star_sky * star_vis * (is_refl > 0.5 ? 0.48 : 1.05);
    }

    // Crisp Sun disc drawn BEFORE mountain ridges so it rises & sets behind them.
    float r_s = lerp(0.036, 0.048, golden);
    if (sun_vis > 0.01 && d_sun < r_s + 0.015)
    {
        float s_disc = smoothstep(r_s + aa, r_s - aa, d_sun);
        float3 s_face = lerp(float3(1.00, 0.96, 0.86), float3(1.00, 0.68, 0.34), golden * 0.72);
        col = lerp(col, s_face, s_disc * sun_vis);
    }

    // Physically accurate 3D illuminated Moon sphere with smooth terminator, subtle maria & additive earthshine.
    float r_m = 0.044;
    if (moon_vis > 0.01 && d_moon < r_m + 0.012)
    {
        float disc = smoothstep(r_m + aa, r_m - aa, d_moon);
        float2 mp = (q - moon_p) / r_m;
        float r2 = dot(mp, mp);
        float3 N = normalize(float3(mp.x, -mp.y, sqrt(max(1.0 - r2, 0.0))));
        float phi = lunar_phase * WX_TAU;
        float3 L = normalize(float3(sin(phi), 0.14 * sin(phi), -cos(phi)));
        float lit_mask = smoothstep(-0.04, 0.08, dot(N, L));
        float limb = 0.86 + 0.14 * pow(max(N.z, 0.0), 0.35);
        float maria = fbm(mp * 2.4 + float2(3.1, 1.7));
        float albedo = lerp(0.84, 1.06, smoothstep(0.32, 0.78, maria));
        float3 moon_face = lerp(float3(0.92, 0.95, 1.0), highlight, 0.14) * albedo * limb;
        col += moon_tint * 0.036 * albedo * disc * (1.0 - lit_mask) * moon_vis;
        col = lerp(col, moon_face, disc * lit_mask * moon_vis);
    }

    // Three layered misty mountain ranges with directional dawn/dusk rim haze.
    float rim_sun = (0.20 + 0.80 * exp(-sq((q.x - sun_p.x) / max(aspect * 0.42, 0.4)))) * golden;

    float far_y = mountain_ridge(q.x, aspect, HORIZON_Y - 0.015, 0.22, 1.65, 2.3);
    float far_mask = smoothstep(far_y - aa, far_y + aa, q.y);
    float far_haze = exp(-max(q.y - far_y, 0.0) * 14.0);
    float3 far_night = lerp(float3(0.042, 0.056, 0.084), float3(0.026, 0.036, 0.056), saturate((q.y - far_y) * 6.0));
    float3 far_day   = lerp(float3(0.115, 0.175, 0.265), float3(0.068, 0.108, 0.175), saturate((q.y - far_y) * 6.0));
    float3 far_col   = lerp(far_night, far_day, day_amt);
    far_col += lerp(float3(0.020, 0.030, 0.048), accent * 0.14, opt_tint * 0.5) * far_haze * 0.45;
    far_col += float3(0.24, 0.11, 0.07) * rim_sun * far_haze * 0.65;
    col = lerp(col, far_col, far_mask);

    float mid_y = mountain_ridge(q.x, aspect, HORIZON_Y - 0.004, 0.165, 2.35, 9.7);
    float mid_mask = smoothstep(mid_y - aa, mid_y + aa, q.y);
    float mid_haze = exp(-max(HORIZON_Y - q.y, 0.0) * 18.0);
    float3 mid_night = lerp(float3(0.018, 0.026, 0.042), float3(0.036, 0.048, 0.072), mid_haze * 0.55);
    float3 mid_day   = lerp(float3(0.048, 0.078, 0.125), float3(0.092, 0.138, 0.205), mid_haze * 0.55);
    float3 mid_col   = lerp(mid_night, mid_day, day_amt);
    mid_col += float3(0.16, 0.075, 0.048) * rim_sun * exp(-max(q.y - mid_y, 0.0) * 18.0) * 0.52;
    col = lerp(col, mid_col, mid_mask);

    // Dip the near ridge slightly around the pier tip so the amber lantern reads cleanly.
    float near_y = mountain_ridge(q.x, aspect, HORIZON_Y + 0.003, 0.105, 3.1, 17.4);
    float pier_dip = exp(-sq((q.x - (lantern_p.x - 0.03)) / 0.16));
    near_y = lerp(near_y, HORIZON_Y - 0.006, pier_dip * 0.68);
    float near_mask = smoothstep(near_y - aa, near_y + aa, q.y);
    float3 near_col = lerp(float3(0.010, 0.015, 0.024), float3(0.026, 0.042, 0.068), day_amt);
    near_col += float3(0.09, 0.042, 0.028) * rim_sun * exp(-max(q.y - near_y, 0.0) * 22.0) * 0.40;
    col = lerp(col, near_col, near_mask);

    // Layered spruce/pine treeline framing both shores while leaving the center valley and pier clear.
    float mid_trees = pine_row(q, 17.5, 0.13, HORIZON_Y + 0.004, 4.7, aspect, lantern_p.x, 1.0, 0.0, aa);
    col = lerp(col, lerp(float3(0.012, 0.018, 0.029), float3(0.028, 0.042, 0.062), day_amt), mid_trees * 0.92);

    float near_trees = pine_row(q + float2(0.29, 0.0), 10.0, 0.25, HORIZON_Y + 0.006, 13.1,
                                aspect, lantern_p.x + 0.29, 1.0, 0.72, aa);
    col = lerp(col, lerp(float3(0.006, 0.009, 0.015), float3(0.014, 0.021, 0.030), day_amt), near_trees);

    // Subtle mist pocket right behind the pier so its deck and pilings read clearly.
    float pier_haze = exp(-sq((q.x - (pier_x - 0.01)) / 0.15)) * exp(-sq((q.y - (HORIZON_Y - 0.014)) / 0.036));
    float3 p_haze_col = lerp(float3(0.048, 0.062, 0.090), float3(0.11, 0.15, 0.20), day_amt);
    p_haze_col = lerp(p_haze_col, float3(0.18, 0.11, 0.08), golden * 0.7);
    col += p_haze_col * pier_haze * (1.0 - near_trees * 0.7);

    // Wooden pier reaching out from the right pine bank + GPU-warmed amber lantern.
    float px_rel = q.x - pier_x;
    float deck_x = smoothstep(-0.068 - aa, -0.068 + aa, px_rel)
                 * smoothstep(0.095 + aa, 0.095 - aa, px_rel);
    float deck_y = smoothstep(HORIZON_Y - 0.013 - aa, HORIZON_Y - 0.013 + aa, q.y)
                 * smoothstep(HORIZON_Y - 0.006 + aa, HORIZON_Y - 0.006 - aa, q.y);
    float pier = deck_x * deck_y;

    float post_band = smoothstep(HORIZON_Y - 0.015 - aa, HORIZON_Y - 0.015 + aa, q.y)
                    * smoothstep(HORIZON_Y + 0.001 + aa, HORIZON_Y + 0.001 - aa, q.y);
    float p_idx = clamp(round((px_rel + 0.058) / 0.034), 0.0, 4.0);
    float p_pos = -0.058 + p_idx * 0.034;
    float piling = smoothstep(0.0032 + aa, 0.0032 - aa, abs(px_rel - p_pos)) * post_band;
    pier = max(pier, piling);

    float lpost_x = smoothstep(0.0022 + aa, 0.0022 - aa, abs(q.x - lantern_p.x));
    float lpost_y = smoothstep(lantern_p.y - 0.004 - aa, lantern_p.y - 0.004 + aa, q.y)
                  * smoothstep(HORIZON_Y - 0.008 + aa, HORIZON_Y - 0.008 - aa, q.y);
    float lcap = smoothstep(0.0065 + aa, 0.0065 - aa, abs(q.x - lantern_p.x))
               * smoothstep(0.0022 + aa, 0.0022 - aa, abs(q.y - (lantern_p.y - 0.005)));
    pier = max(pier, max(lpost_x * lpost_y, lcap));

    float3 wood = lerp(float3(0.009, 0.008, 0.009), float3(0.018, 0.017, 0.020), day_amt);
    float deck_rim = exp(-abs(px_rel + 0.055) * 18.0) * smoothstep(0.003, 0.0, abs(q.y - (HORIZON_Y - 0.013)));
    wood += float3(1.0, 0.58, 0.22) * deck_rim * 0.30 * flicker * lantern_power;
    col = lerp(col, wood, pier);

    float d_l = length(q - lantern_p);
    float3 lantern_col = float3(1.0, 0.62, 0.24);
    float bulb = exp(-d_l * d_l * 45000.0);
    float glow = exp(-d_l * d_l * 2200.0) * 0.42 + exp(-d_l * 16.0) * 0.075;
    col += lantern_col * (bulb * 1.15 + glow) * flicker * lantern_power;

    return col;
}

float firefly_layer(float2 p, float aspect, float cpu_load, float aa)
{
    float density = 11.0;
    float2 g = p * density;
    float2 cell = floor(g);
    float2 f = frac(g) - 0.5;
    float seed = hash(cell + 83.7);
    float spawn_thresh = lerp(0.84, 0.58, cpu_load);
    if (seed < spawn_thresh)
        return 0.0;

    float2 center_p = (cell + 0.5) / density;
    float band_y = exp(-sq((center_p.y - (HORIZON_Y - 0.06)) / 0.095));
    if (center_p.y < HORIZON_Y - 0.18 || center_p.y > HORIZON_Y + 0.06)
        return 0.0;
    float bank = smoothstep(aspect * 0.12, aspect * 0.36, abs(center_p.x));

    float2 wander = float2(
        sin(fmod(time * (0.28 + 0.18 * seed), T_WRAP) + seed * 19.0),
        cos(fmod(time * (0.24 + 0.15 * seed), T_WRAP) + seed * 31.0)
    ) * 0.22;
    float d = length(f - wander);
    float pulse = pow(saturate(0.5 + 0.5 * sin(fmod(time * (0.9 + 0.85 * seed), T_WRAP) + seed * 53.0)), 3.0);
    float sz = max(aa * density * 1.2, 0.032);
    float glow = exp(-sq(d / sz)) * 0.85 + exp(-d * d * 28.0) * 0.20;
    return glow * pulse * band_y * bank * lerp(0.42, 0.82, cpu_load);
}

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float width_px = max(resolution.x, 1.0);
    float aspect = width_px / height_px;
    float aa = 1.0 / height_px;

    float2 p = float2((uv.x - 0.5) * aspect, uv.y);

    // Resolve hour: 0=live, 1=dawn, 2=day, 3=dusk, 4=night.
    float hr = clock.x;
    if (opt_clock >= 0.5 && opt_clock < 1.5)      hr = 6.45;
    else if (opt_clock >= 1.5 && opt_clock < 2.5) hr = 11.5;
    else if (opt_clock >= 2.5 && opt_clock < 3.5) hr = 18.3;
    else if (opt_clock >= 3.5)                    hr = 23.2;

    // 24-hour Solar Arc (east/left -> high noon -> west/right).
    float sun_t = (hr - 6.0) / 12.5;
    float sun_angle = sun_t * WX_PI;
    float sun_x = lerp(-0.38, 0.38, sun_t) * aspect;
    float sun_elev = sin(clamp(sun_angle, -0.40, WX_PI + 0.40));
    float2 sun_p = float2(sun_x, HORIZON_Y - sun_elev * 0.46);

    float day_amt   = smoothstep(-0.04, 0.38, sun_elev);
    float golden    = exp(-sq((sun_elev - 0.06) / 0.16)) * smoothstep(-0.20, 0.02, sun_elev);
    float night_amt = smoothstep(0.14, -0.14, sun_elev);
    float sun_vis   = smoothstep(-0.06, 0.08, sun_elev);

    // 24-hour Lunar Arc (east/left -> midnight peak -> west/right) + real lunar phase.
    float night_hr = fmod(hr + 12.0, 24.0);
    float moon_t = (night_hr - 6.0) / 13.0;
    float moon_angle = moon_t * WX_PI;
    float moon_x = lerp(-0.36, 0.36, moon_t) * aspect;
    float moon_elev = sin(clamp(moon_angle, -0.40, WX_PI + 0.40));
    float2 moon_p = float2(moon_x, HORIZON_Y - moon_elev * 0.42);
    float moon_vis = smoothstep(-0.07, 0.12, moon_elev) * lerp(0.12, 1.0, saturate(night_amt + golden * 0.70));

    // Exact float32-safe lunar phase from 2000-01-06 18:14 UT New Moon epoch.
    float yr = date.x - 2000.0;
    float leaps = floor((yr - 1.0) / 4.0) - floor((yr - 1.0) / 100.0) + floor((yr - 1.0) / 400.0) + 1.0;
    float days_since_nm = yr * 365.0 + leaps + (date.w - 1.0) + (hr / 24.0) - 5.7597;
    float lunar_phase = frac(days_since_nm / 29.530588861); // 0=New, 0.25=1st Qtr, 0.5=Full, 0.75=Last Qtr
    float moon_illum = 0.5 - 0.5 * cos(lunar_phase * WX_TAU);
    float moon_light = lerp(0.18, 1.25, moon_illum);

    float pier_x = (0.77 - 0.5) * aspect;
    float2 lantern_p = float2(pier_x - 0.055, HORIZON_Y - 0.036);

    // Organic system reactivity scaled by the user's slider.
    float react = clamp(opt_living, 0.0, 2.0);
    float cpu_load = saturate(stats.x * react);
    float gpu_load = (sys_gpu.w > 0.5) ? saturate(sys_gpu.y * react) : 0.0;
    float net_breeze = saturate(max(sys_down.w > 0.5 ? sys_down.y : 0.0,
                                    sys_up.w > 0.5 ? sys_up.y : 0.0) * react);
    float a_bass = (opt_sound > 0.5) ? saturate(sound.y * react) : 0.0;
    float a_mid = (opt_sound > 0.5) ? saturate(sound.z * react) : 0.0;
    float a_treble = (opt_sound > 0.5) ? saturate(sound.w * react) : 0.0;
    float a_level = (opt_sound > 0.5) ? saturate(sound.x * react) : 0.0;

    // Pier lantern warms with GPU load at night/dusk and dims gently during midday.
    float lantern_power = (1.0 + 0.65 * gpu_load) * lerp(0.28, 1.0, saturate(night_amt + golden * 0.85));
    float flicker = 1.0 + 0.06 * sin(fmod(time * 2.3, T_WRAP))
                        + 0.04 * sin(fmod(time * 5.7, T_WRAP) + 1.2)
                        + 0.03 * sin(fmod(time * 11.3, T_WRAP));

    float3 color;
    if (uv.y <= HORIZON_Y)
    {
        color = render_above(p, aspect, sun_p, sun_vis, moon_p, lunar_phase, moon_illum, moon_vis,
                             pier_x, lantern_p, flicker, lantern_power,
                             night_amt, golden, day_amt, cpu_load, net_breeze, 0.0, aa);
    }
    else
    {
        float depth = uv.y - HORIZON_Y;
        float shore_fade = smoothstep(0.0, 0.018, depth);

        float t_w0 = fmod(time * 0.06, 500.0);
        float t_w1 = fmod(time * 0.95, T_WRAP);
        float t_w2 = fmod(time * 0.65, T_WRAP);
        float n_wave = noise(float2(p.x * 5.5 + t_w0, depth * 18.0 - t_w0 * 1.33));
        float wave1 = sin(56.0 * log(depth + 0.014) - t_w1 + n_wave * 2.6);
        float wave2 = sin(p.x * 24.0 + depth * 64.0 + t_w2);
        float amp = (0.75 + 0.85 * a_bass + 0.45 * a_mid) * shore_fade * (0.35 + 0.65 * saturate(depth * 3.5));
        float dx = (wave1 * 0.0075 + wave2 * 0.0028) * amp;
        float dy = (wave1 * 0.0040) * (0.75 + 0.70 * a_bass) * shore_fade;

        float ring_crest = 0.0;
        if (opt_ripples > 0.5 && wx_hover() > 0.5 && mouse.y / height_px > HORIZON_Y - 0.02)
        {
            float2 mp = float2((mouse.x / width_px - 0.5) * aspect, mouse.y / height_px);
            float2 diff_m = float2(p.x - mp.x, (p.y - mp.y) * 2.5);
            float dm = length(diff_m);
            float2 dir = dm > 1e-4 ? (diff_m / dm) : float2(0.0, 0.0);
            float ring_env = exp(-dm * 5.2) * smoothstep(0.015, 0.055, dm);
            float ring_phase = sin(dm * 54.0 - fmod(time * 4.4, T_WRAP));
            dx += dir.x * ring_phase * ring_env * 0.016 * shore_fade;
            dy += dir.y * ring_phase * ring_env * 0.016 * shore_fade;
            ring_crest = smoothstep(0.35, 1.0, ring_phase) * ring_env;
        }

        // True mirrored reflection sampled through the rippled lake surface.
        float2 refl_q = float2(p.x + dx, HORIZON_Y - depth * 0.90 + dy);
        float3 refl = render_above(refl_q, aspect, sun_p, sun_vis, moon_p, lunar_phase, moon_illum, moon_vis,
                                   pier_x, lantern_p, flicker, lantern_power,
                                   night_amt, golden, day_amt, cpu_load, net_breeze, 1.0, aa * 1.4);

        float refl_amt = lerp(0.76, 0.34, saturate(depth * 2.2));
        float3 w_night = float3(0.008, 0.012, 0.022);
        float3 w_day   = float3(0.028, 0.058, 0.105);
        float3 w_gold  = float3(0.042, 0.026, 0.036);
        float3 water_base = lerp(w_night, w_day, day_amt);
        water_base = lerp(water_base, w_gold, golden * 0.65);
        water_base = lerp(water_base, water_base * 0.7 + accent * 0.06, opt_tint * 0.25);
        color = lerp(water_base, refl, refl_amt);

        // Golden Sunbeam glitter track centered at sun_p.x.
        if (sun_vis > 0.01)
        {
            float sx_off = (p.x + dx * 1.4) - sun_p.x;
            float sun_w = (0.030 + depth * 0.15) * (1.0 + 0.45 * a_bass);
            float sun_col = exp(-sq(sx_off / sun_w)) * exp(-depth * 2.6);
            float broken_s = 0.48 + 0.52 * sin(66.0 * log(depth + 0.017) - fmod(time * 1.25, T_WRAP) + n_wave * 2.3);
            float3 s_glit = lerp(float3(1.00, 0.88, 0.66), float3(1.00, 0.58, 0.24), golden * 0.82);
            color += s_glit * sun_col * broken_s * (0.18 + 0.08 * a_bass + 0.03 * a_level) * sun_vis * shore_fade;
        }

        // Silver-blue Moonbeam glitter track centered at moon_p.x, scaled by lunar phase.
        if (moon_vis > 0.01)
        {
            float mx_off = (p.x + dx * 1.4) - moon_p.x;
            float moon_w = (0.022 + depth * 0.11) * (1.0 + 0.45 * a_bass);
            float moon_col = exp(-sq(mx_off / moon_w)) * exp(-depth * 3.1);
            float broken_m = 0.50 + 0.50 * sin(64.0 * log(depth + 0.018) - fmod(time * 1.1, T_WRAP) + n_wave * 2.2);
            color += lerp(float3(0.76, 0.85, 0.98), highlight, 0.2)
                   * moon_col * broken_m * (0.13 + 0.08 * a_bass + 0.03 * a_level) * moon_vis * moon_light * shore_fade;
        }

        // Warm flickering lantern reflection shimmer scaled by GPU warmth.
        float lx_off = (p.x + dx * 1.8) - lantern_p.x;
        float lan_col = exp(-sq(lx_off / (0.008 + depth * 0.045))) * exp(-depth * 9.5);
        float broken_l = 0.55 + 0.45 * sin(58.0 * log(depth + 0.02) - fmod(time * 1.6, T_WRAP));
        color += float3(1.0, 0.62, 0.24) * lan_col * broken_l * 0.16 * flicker * lantern_power * shore_fade;

        // Wave-crest sheen, acoustic treble glints, and optional pointer ripple sheen.
        float sheen = smoothstep(0.58, 0.98, wave1) * (0.75 + 0.45 * a_level) * shore_fade * 0.018
                    + ring_crest * 0.065;
        float3 sheen_col = lerp(float3(0.68, 0.78, 0.94), float3(1.0, 0.70, 0.48), golden * 0.65);
        color += lerp(sheen_col, accent, opt_tint * 0.45) * sheen;

        float glint = a_treble
                    * smoothstep(0.62, 0.98, wave1)
                    * smoothstep(0.45, 0.95, sin(p.x * 46.0 - fmod(time * 1.4, T_WRAP)))
                    * 0.055 * shore_fade;
        color += lerp(float3(0.84, 0.90, 1.0), highlight, 0.35) * glint;

        // Open windows softly shimmer on the lake below their horizontal spans.
        if (opt_windows > 0.5 && window_count > 0.5)
        {
            float w_total = 0.0;
            int count = min((int)window_count, 16);
            for (int i = 0; i < count; i++)
            {
                float4 w = windows[i];
                float wx0 = (w.x / width_px - 0.5) * aspect;
                float wx1 = ((w.x + w.z) / width_px - 0.5) * aspect;
                float wx_dist = max(max(wx0 - p.x, p.x - wx1), 0.0);
                float h_mask = exp(-sq(wx_dist / (0.06 + depth * 0.10)));
                float v_fade = exp(-depth * 4.8);
                w_total = max(w_total, h_mask * v_fade * (0.55 + 0.45 * wave1));
            }
            color += lerp(accent, highlight, 0.35) * w_total * 0.055;
        }
    }

    // Soft haze hugging the waterline tinted by time of day.
    float3 wl_col = lerp(float3(0.18, 0.24, 0.34), float3(0.32, 0.44, 0.58), day_amt);
    wl_col = lerp(wl_col, float3(0.56, 0.30, 0.20), golden * 0.72);
    color += lerp(wl_col, accent, opt_tint * 0.30)
           * exp(-sq((uv.y - HORIZON_Y) / 0.0045)) * 0.085;

    // Drifting shoreline mist boosted gently by network traffic (fbm guarded to horizon band).
    if (abs(uv.y - HORIZON_Y) < 0.17)
    {
        float mist_band = exp(-sq((uv.y - (HORIZON_Y - 0.012)) / 0.072));
        float3 mist_col = lerp(float3(0.32, 0.40, 0.54), float3(0.46, 0.58, 0.72), day_amt);
        mist_col = lerp(mist_col, float3(0.68, 0.42, 0.32), golden * 0.72);
        mist_col = lerp(mist_col, accent, opt_tint * 0.30);
        if (opt_mist > 0.001)
        {
            float m_drift1 = fmod(time * 0.016, 500.0);
            float m_drift2 = fmod(time * 0.025, 500.0);
            float m1 = fbm(float2(p.x * 1.45 - m_drift1, uv.y * 12.0));
            float m2 = fbm(float2(p.x * 2.9 - m_drift2 + 8.3, uv.y * 18.0 + 3.1));
            float mist_density = smoothstep(0.34, 0.84, m1 * 0.65 + m2 * 0.35) * mist_band;
            float mist_amt = opt_mist * (0.75 + 0.75 * net_breeze);
            color += mist_col * mist_density * 0.075 * mist_amt;
        }
        color += mist_col * (0.035 * net_breeze * mist_band * (0.5 + 0.5 * sin(p.x * 5.0 - fmod(time * 0.35, T_WRAP))));
    }

    // Fast single-cell fireflies active at dusk and night, sleeping during bright midday.
    float ff_vis = saturate(night_amt + golden * 0.55);
    if (ff_vis > 0.01)
    {
        float ff = firefly_layer(p, aspect, cpu_load, aa);
        color += lerp(float3(1.0, 0.78, 0.35), highlight, 0.2) * ff * 0.55 * ff_vis;
    }

    // Restrained theme tint and subtle corner vignette.
    float tint_amt = saturate(opt_tint);
    color = lerp(color, color * lerp(float3(1.0, 1.0, 1.0), accent * 1.35 + 0.25, 0.40) + accent * 0.018,
                 tint_amt * 0.38);

    float2 c = uv - 0.5;
    color *= 1.0 - 0.30 * dot(c, c);
    return color;
}
