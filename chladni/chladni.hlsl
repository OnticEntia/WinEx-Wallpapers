// Chladni: standing-wave nodal lines across a dark resonant plate. Four
// harmonic modes drift slowly over time and brighten or shift as the sound
// moves through bass, mid, and treble, with fine resonant sand clinging to
// the quiet lines and subtle glints on strong peaks. The pointer damps the
// plate where it touches and sends out a gentle ripple; open windows softly
// bend the nearby waves. Master volume scales the resonance glow, and
// muting stills the sound reaction.
//
// `reads=audio,pointer,windows,volume` in module.txt gives the shader the
// sound, the pointer, the open window rectangles, and the master volume.
// Until the user allows them, and whenever nothing plays, the audio levels
// are 0 and the pattern drifts calmly on its own.

float chladni_mode(float2 q, float n, float m, float sym)
{
    return cos(n * WX_PI * q.x) * cos(m * WX_PI * q.y)
         + sym * cos(m * WX_PI * q.x) * cos(n * WX_PI * q.y);
}

float win_wave(float d, float scale)
{
    float out_d = max(d, 0.0);
    return 0.28 * cos(out_d * 32.0 * scale - time * 1.2)
         * exp(-out_d * 14.0)
         * smoothstep(-0.02, 0.01, d);
}

float chladni_field(float2 p, float scale, float4 w_modes, float2 pm, float hover_on, float win_term)
{
    float2 q = p * scale;
    float f = w_modes.x * chladni_mode(q, 1.0, 3.0,  1.0)
            + w_modes.y * chladni_mode(q, 2.0, 5.0, -1.0)
            + w_modes.z * chladni_mode(q, 3.0, 7.0,  1.0)
            + w_modes.w * chladni_mode(q, 5.0, 8.0, -1.0);

    if (hover_on > 0.5 && opt_pointer > 0.5)
    {
        float dm = length(p - pm);
        f += 0.85 * cos(dm * 26.0 * scale - time * 2.4) * exp(-dm * 5.0);
        f *= lerp(0.65, 1.0, smoothstep(0.0, 0.14, dm));
    }

    return f + win_term;
}

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float width_px = max(resolution.x, 1.0);
    float aspect = width_px / height_px;

    // opt_position is the place of the choice: 0 the middle of the canvas,
    // 1 the middle of its left half, 2 of its right half.
    float middle = opt_position < 0.5 ? 0.5 : (opt_position < 1.5 ? 0.25 : 0.75);
    // Units of screen height from that point.
    float2 p = float2((uv.x - middle) * aspect, uv.y - 0.5);
    float r = length(p);

    // Master volume scales the resonance glow; muting stills the sound reaction.
    float muted = (sys_muted.w > 0.5 && sys_muted.x > 0.5) ? 1.0 : 0.0;
    float vol_gain = (opt_volume > 0.5 && sys_vol.w > 0.5) ? lerp(0.58, 1.35, saturate(sys_vol.y)) : 1.0;
    float drive = (1.0 - muted) * opt_react;
    float glow_scale = lerp(vol_gain, 0.55, muted);

    // Sound levels scaled by the user's reaction slider and mute state.
    float level = saturate(sound.x * drive);
    float bass = saturate(sound.y * drive);
    float mid = saturate(sound.z * drive);
    float treble = saturate(sound.w * drive);
    float low_mid = saturate(wx_spectrum(0.22) * drive);
    float high_mid = saturate(wx_spectrum(0.55) * drive);
    float hi = saturate(wx_spectrum(0.82) * drive);
    float peak = saturate(sound_peak * drive);

    // Bass gently swells the plate outward.
    float swell = 1.0 + 0.06 * bass;
    float2 ps = p / swell;
    float scale = 1.08 * clamp(opt_detail, 0.5, 2.0);

    // Pointer position in the same coordinate space.
    float2 pm = float2((mouse.x / width_px - middle) * aspect, mouse.y / height_px - 0.5) / swell;
    float hover_on = wx_hover();

    // Slow harmonic evolution stirred by the sound bands.
    float t = time * 0.14;
    float4 w_modes = float4(
        0.55 + 0.20 * cos(t) + 0.65 * bass,
        0.28 + 0.22 * sin(t * 0.83) + 0.90 * low_mid,
        0.18 + 0.16 * cos(t * 1.17 + 1.2) + 0.85 * high_mid,
        0.07 + 0.07 * sin(t * 1.41 + 2.5) + 0.70 * max(treble, hi)
    );

    // Single pass over open windows to find the nearest edge and outward direction.
    bool win_active = (opt_windows > 0.5 && window_count > 0.5);
    float min_dw = 1e6;
    float2 win_dir = float2(1.0, 0.0);
    if (win_active)
    {
        int count = min((int)window_count, 16);
        for (int i = 0; i < count; i++)
        {
            float4 w = windows[i];
            float d = rect_distance(px, w) / height_px;
            if (d < min_dw)
            {
                min_dw = d;
                float2 away = px - (w.xy + w.zw * 0.5);
                float len = length(away);
                win_dir = len > 1e-4 ? (away / len) : float2(1.0, 0.0);
            }
        }
    }

    float eps = 1.0 / (height_px * swell);
    float wt0 = win_active ? win_wave(min_dw, scale) : 0.0;
    float wtx = win_active ? win_wave(min_dw + win_dir.x * eps, scale) : 0.0;
    float wty = win_active ? win_wave(min_dw + win_dir.y * eps, scale) : 0.0;

    float f0 = chladni_field(ps, scale, w_modes, pm, hover_on, wt0);
    float fx = chladni_field(ps + float2(eps, 0.0), scale, w_modes, pm, hover_on, wtx);
    float fy = chladni_field(ps + float2(0.0, eps), scale, w_modes, pm, hover_on, wty);

    // Screen-space pixel distance to the nodal curve (f = 0).
    float grad_px = max(length(float2(fx - f0, fy - f0)), 1e-4);
    float dist_px = abs(f0) / grad_px;
    float px_unit = max(height_px / 1080.0, 0.35);
    float dist_u = dist_px / px_unit;

    float energy = max(level, bass);
    float line_ = 1.0 - smoothstep(0.55, 1.85, dist_px);
    float halo = exp(-sq(dist_u / (4.5 + 8.5 * energy)));

    // Faint secondary harmonic contour echo.
    float echo_px = abs(abs(f0) - 0.42) / grad_px;
    float echo_ = (1.0 - smoothstep(0.4, 1.35, echo_px)) * (0.06 + 0.14 * mid);

    float3 color = float3(0.006, 0.006, 0.011);
    color += accent * exp(-r * r * 3.8) * (0.045 + 0.10 * bass) * glow_scale;

    float3 tint = lerp(accent, highlight, saturate(0.20 + 0.45 * r + 0.30 * treble));
    color += tint * line_ * (0.30 + 0.34 * energy) * glow_scale;
    color += tint * halo * (0.065 + 0.13 * energy) * glow_scale;
    color += tint * echo_ * glow_scale;

    // Resonant sand grains clinging to the nodal lines, plus delicate antinode sparkles.
    if (opt_grain > 0.5)
    {
        float high = max(treble, peak);
        float n1 = noise(ps * 480.0 + float2(time * 0.6, -time * 0.4));
        float n2 = noise(ps * 960.0 + float2(-time * 0.35, time * 0.5));
        float grain_field = smoothstep(0.58, 0.88, n1 * 0.55 + n2 * 0.45);
        float band = exp(-sq(dist_u / (2.6 + 6.5 * high)));
        float sand = grain_field * band * (0.26 + 0.46 * high);

        float spark_noise = hash(floor(ps * 540.0) + floor(time * 8.0) * 17.3);
        float antinode = smoothstep(0.45, 1.1, abs(f0));
        float sparkle = smoothstep(0.985, 0.998, spark_noise) * antinode * high * 0.45;

        float3 sand_tint = lerp(accent, highlight, 0.78);
        color += sand_tint * (sand + sparkle) * glow_scale;
    }

    // Darker towards the corners.
    float2 c = uv - 0.5;
    return color * (1.0 - 0.72 * dot(c, c));
}
