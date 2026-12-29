// Stillwater: a quiet mountain lake at night brought gently to life. The
// water surface ripples with perspective-foreshortened waves, the pier
// lantern flickers warmly and shimmers down into the lake, mist drifts
// across the shoreline, sparse stars twinkle in the dark upper sky, and
// a few fireflies wander near the pine banks. The pointer subtly shifts
// the view and sends concentric ripples across the water when hovering
// over the lake.
//
// `reads=pointer` in module.txt gives the shader the pointer position.
// When the pointer is off the desktop or disabled, the scene stays calm.

static const float HORIZON_Y = 0.629;
static const float2 LANTERN_UV = float2(0.6630, 0.6148);

float star_layer(float2 p, float density, float threshold, float seed)
{
    float2 g = p * density;
    float2 cell = floor(g);
    float2 f = frac(g) - 0.5;
    float pick = hash(cell + seed);
    if (pick < threshold)
        return 0.0;

    float2 offset = (float2(hash(cell + seed + 13.7), hash(cell + seed + 41.3)) - 0.5) * 0.65;
    float d = length(f - offset);
    float size = lerp(0.048, 0.095, frac((pick - threshold) * 19.3));
    float core = exp(-sq(d / size));
    float twinkle = 0.45 + 0.55 * sin(time * (0.7 + 1.1 * pick) + pick * 37.0);
    return core * twinkle * lerp(0.45, 1.0, frac(pick * 73.1));
}

float firefly_layer(float2 at, float img_aspect)
{
    float2 g = float2(at.x * img_aspect * 10.0, at.y * 10.0);
    float2 cell = floor(g);
    float2 f = frac(g);
    float sum = 0.0;

    for (int oy = -1; oy <= 1; oy++)
    {
        for (int ox = -1; ox <= 1; ox++)
        {
            float2 c = cell + float2((float)ox, (float)oy);
            float seed = hash(c + 91.7);
            if (seed < 0.72)
                continue;

            float2 center_uv = (c + 0.5) / float2(img_aspect * 10.0, 10.0);
            // Keep fireflies near the treeline & waterline, favoring the left/right pine banks.
            float band_y = exp(-sq((center_uv.y - (HORIZON_Y - 0.06)) / 0.11));
            if (center_uv.y < HORIZON_Y - 0.22 || center_uv.y > HORIZON_Y + 0.09)
                continue;
            float bank = 0.35 + 0.65 * smoothstep(0.14, 0.42, abs(center_uv.x - 0.5));

            float2 drift = float2(
                sin(time * (0.28 + 0.18 * seed) + seed * 19.0),
                cos(time * (0.24 + 0.14 * seed) + seed * 31.0)
            ) * 0.26;
            float2 pos = float2((float)ox, (float)oy) + 0.5 + drift - f;
            float d = length(pos);
            float pulse = pow(saturate(0.5 + 0.5 * sin(time * (0.9 + 0.9 * seed) + seed * 53.0)), 3.0);
            float glow = exp(-d * d * 180.0) * 0.75 + exp(-d * d * 28.0) * 0.22;
            sum += glow * pulse * band_y * bank;
        }
    }
    return sum;
}

float3 effect(float2 uv, float2 px)
{
    float2 img_size = max(wallpaper_size, 1.0);
    float img_aspect = img_size.x / img_size.y;
    float2 fit = resolution / img_size;
    float2 shown = img_size * max(fit.x, fit.y) * 1.035;
    float2 drift = float2(sin(time * 0.05), cos(time * 0.04)) * resolution * 0.004;
    float hover_on = wx_hover();
    float2 pointer_uv = mouse / max(resolution, 1.0);
    float2 parallax = (hover_on > 0.5 && opt_parallax > 0.5)
        ? (pointer_uv - 0.5) * resolution * 0.016
        : float2(0.0, 0.0);
    float2 origin_px = (resolution - shown) * 0.5;
    float2 at = clamp((px + drift + parallax - origin_px) / shown, 0.001, 0.999);
    float2 at_mouse = (mouse + drift + parallax - origin_px) / shown;

    // Water surface masks and perspective-foreshortened lake ripples.
    float depth = max(at.y - HORIZON_Y, 0.0);
    float water_mask = smoothstep(HORIZON_Y - 0.002, HORIZON_Y + 0.010, at.y);
    float shore_fade = smoothstep(0.0, 0.022, depth);

    float n_wave = fbm(float2(at.x * 6.0 + time * 0.06, depth * 18.0 - time * 0.08));
    float wave1 = sin(52.0 * log(depth + 0.016) - time * 0.90 + n_wave * 2.4);
    float wave2 = sin(at.x * 28.0 + depth * 64.0 + time * 0.65);
    float amp = opt_water * water_mask * shore_fade * (0.35 + 0.65 * saturate(depth * 4.0));
    float dx = (wave1 * 0.0024 + wave2 * 0.0009) * amp;
    float dy = (wave1 * 0.0009) * amp;

    // Concentric ripples radiating from the pointer over the lake.
    float ring_crest = 0.0;
    if (opt_ripples > 0.5 && hover_on > 0.5 && at_mouse.y > HORIZON_Y - 0.02)
    {
        float2 diff_m = float2((at.x - at_mouse.x) * img_aspect, (at.y - at_mouse.y) * 2.4);
        float dm = length(diff_m);
        float2 dir = dm > 1e-4 ? (diff_m / dm) : float2(0.0, 0.0);
        float ring_env = exp(-dm * 6.8) * smoothstep(0.0, 0.012, dm);
        float ring_phase = sin(dm * 62.0 - time * 4.6);
        float ring_wave = ring_phase * ring_env;
        dx += dir.x * ring_wave * 0.0065 * water_mask * shore_fade;
        dy += dir.y * ring_wave * 0.0065 * water_mask * shore_fade;
        ring_crest = smoothstep(0.35, 1.0, ring_phase) * exp(-dm * 6.8) * smoothstep(0.015, 0.055, dm) * water_mask;
    }

    float2 sample_uv = clamp(at + float2(dx, dy), 0.001, 0.999);
    float3 col = wallpaper.SampleLevel(wallpaper_sampler, sample_uv, 0).rgb;
    float base_luma = dot(wallpaper.SampleLevel(wallpaper_sampler, at, 0).rgb,
                          float3(0.2126, 0.7152, 0.0722));

    // Delicate specular wave-crest sheen tinted gently by the theme accent.
    float sheen = smoothstep(0.55, 0.98, wave1) * opt_water * water_mask * shore_fade
                * (0.010 + 0.018 * exp(-depth * 4.5));
    col += lerp(float3(0.65, 0.76, 0.92), accent, opt_tint) * (sheen + ring_crest * 0.075);

    // Warm flickering glow around the pier lantern and dancing shimmer below it.
    float flicker = 1.0 + 0.06 * sin(time * 2.3) + 0.04 * sin(time * 5.7 + 1.2) + 0.03 * sin(time * 11.3);
    float2 dl = float2((at.x - LANTERN_UV.x) * img_aspect, at.y - LANTERN_UV.y);
    float r_l = length(dl);
    float3 lantern_col = float3(1.0, 0.62, 0.24);
    col += lantern_col * (exp(-r_l * r_l * 1900.0) * 0.12 + exp(-r_l * 24.0) * 0.035) * flicker;

    float refl_window = smoothstep(0.635, 0.655, at.y) * (1.0 - smoothstep(0.82, 0.88, at.y));
    float x_off = (at.x - LANTERN_UV.x) * img_aspect + sin(depth * 95.0 - time * 1.9) * 0.004 * opt_water;
    float shimmer = exp(-sq(x_off / (0.008 + depth * 0.05)))
                  * exp(-max(at.y - 0.645, 0.0) * 14.0)
                  * water_mask * refl_window;
    float broken = 0.55 + 0.45 * sin(58.0 * log(depth + 0.02) - time * 1.6);
    col += lantern_col * shimmer * broken * 0.065 * flicker;

    // Time-of-day atmospheric mood (kept serene and dark).
    float night = 1.0;
    if (opt_clock > 0.5)
    {
        float twilight = max(exp(-sq((clock.x - 6.5) / 1.6)), exp(-sq((clock.x - 19.2) / 1.8)));
        float day_lift = smoothstep(6.5, 10.0, clock.x) * (1.0 - smoothstep(16.0, 19.5, clock.x));
        night = 1.0 - saturate(day_lift + twilight * 0.5);

        float gap_glow = twilight
                       * exp(-sq((at.y - (HORIZON_Y - 0.04)) / 0.11))
                       * exp(-sq((at.x - 0.5) * 1.6));
        col += float3(0.14, 0.07, 0.04) * gap_glow;
        col *= lerp(1.0, 1.14, day_lift);
        col *= lerp(1.0, 0.94, night);
    }

    // Sparse twinkling stars strictly in the clear dark upper sky.
    float sky_mask = smoothstep(HORIZON_Y - 0.06, HORIZON_Y - 0.28, at.y)
                   * smoothstep(0.30, 0.12, base_luma);
    float star_vis = (opt_clock > 0.5) ? lerp(0.28, 1.0, saturate(night + 0.45)) : 1.0;
    float2 at_asp = float2(at.x * img_aspect, at.y);
    float stars = star_layer(at_asp, 38.0, 0.955, 3.1) * 0.95
                + star_layer(at_asp, 72.0, 0.968, 17.9) * 0.75;
    float3 star_col = lerp(float3(0.84, 0.90, 1.0), highlight, 0.25);
    col += star_col * stars * sky_mask * star_vis * 0.85;

    // Drifting shoreline mist near the treeline and waterline.
    if (opt_mist > 0.001)
    {
        float m1 = fbm(float2(at.x * 3.2 - time * 0.018, at.y * 12.0));
        float m2 = fbm(float2(at.x * 6.4 - time * 0.028 + 9.2, at.y * 18.0 + 3.7));
        float mist_band = exp(-sq((at.y - (HORIZON_Y - 0.015)) / 0.085));
        float mist_density = smoothstep(0.32, 0.85, m1 * 0.65 + m2 * 0.35) * mist_band;
        float3 mist_col = lerp(float3(0.32, 0.40, 0.54), accent, 0.25 + 0.55 * opt_tint);
        col += mist_col * mist_density * 0.055 * opt_mist;
    }

    // Gentle fireflies drifting along the shoreline and pine banks.
    if (opt_fireflies > 0.5)
    {
        float ff = firefly_layer(at, img_aspect);
        float3 ff_col = lerp(float3(1.0, 0.78, 0.35), highlight, 0.2);
        col += ff_col * ff * 0.48;
    }

    // Restrained theme tint and subtle corner vignette.
    float tint_amt = saturate(opt_tint);
    col = lerp(col, col * lerp(float3(1.0, 1.0, 1.0), accent * 1.4 + 0.25, 0.45) + accent * 0.022,
               tint_amt * 0.55);

    float2 c = uv - 0.5;
    col *= 1.0 - 0.35 * dot(c, c);
    return col;
}
