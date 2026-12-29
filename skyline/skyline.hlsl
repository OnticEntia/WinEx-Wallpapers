// Skyline: the sound that plays, drawn as a low skyline standing on a
// horizon near the bottom of the desktop, with its reflection in the
// water below. Low pitches are on the left and high ones on the right, or
// low in the middle and higher towards both sides.
//
// `reads=audio` in module.txt is what gives the shader the sound. Until
// the user allows it, and whenever nothing plays, every level is 0: the
// skyline lies flat and what is left is a quiet horizon.

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float soft = 1.5 / height_px;

    // The horizon, and how far above it this pixel is, in units of screen
    // height. Under the horizon the picture is the same one upside down,
    // squashed and fading with depth.
    const float ground = 0.90;
    float above = ground - uv.y;
    float depth = max(-above, 0.0);
    float mirrored = step(above, 0.0);
    float up = lerp(above, depth * 2.4, mirrored);
    float fade = lerp(1.0, 0.30 * exp(-depth * 26.0) * opt_water, mirrored);

    // Where this pixel is along the pitches, 0 the lowest to 1 the highest.
    float outward = step(0.5, opt_layout);
    float x = lerp(uv.x, abs(uv.x - 0.5) * 2.0, outward);

    // Bars: every pixel of a bar asks for the same pitch.
    float count = max(floor(opt_bars * lerp(1.0, 0.5, outward)), 1.0);
    float cell = x * count;
    float bar = min(floor(cell), count - 1.0);
    float bar_px = resolution.x * lerp(1.0, 0.5, outward) / count;
    float from_middle = abs(frac(cell) - 0.5) * bar_px;
    float in_bar = 1.0 - smoothstep(bar_px * 0.36 - 0.75, bar_px * 0.36 + 0.75, from_middle);

    float reach = 0.22 * opt_height;
    float ridge = step(0.5, opt_shape);
    float3 color = float3(0.006, 0.006, 0.010);

    // Light along the horizon, a little stronger while sound plays.
    float level = sound.x;
    color += accent * exp(-max(above, 0.0) * 7.0) * (0.07 + 0.05 * level);
    color += accent * exp(-depth * 15.0) * 0.05 * opt_water;

    float3 low = accent;
    float3 high = lerp(accent, highlight, 0.55);

    if (ridge < 0.5)
    {
        // A short stub is left standing in silence, so the horizon reads
        // as a row of bars at rest.
        float tall = 0.0035 + reach * wx_spectrum((bar + 0.5) / count);
        float body = in_bar * (1.0 - smoothstep(tall, tall + soft, up));
        float3 tint = lerp(low, high, saturate(up / max(reach, 1e-3)));
        // Brightest at its top edge, dimmer down the bar.
        float top = exp(-(tall - up) * 60.0);
        color += tint * body * (0.16 + 0.34 * top) * fade;
        // A faint haze above the bar's top.
        color += accent * in_bar * exp(-max(up - tall, 0.0) * 45.0) * 0.05 * saturate(tall * 12.0) * fade;
    }
    else
    {
        // One line through the same heights. A second reading a few
        // pixels along gives its slope, so the line keeps one width.
        float step_x = 3.0 / max(resolution.x, 1.0);
        float tall = reach * wx_spectrum(x);
        float next = reach * wx_spectrum(min(x + step_x * lerp(1.0, 2.0, outward), 1.0));
        float slope = (next - tall) / (step_x * resolution.x / height_px);
        float off_line = abs(up - tall) / sqrt(1.0 + slope * slope);
        float line_ = 1.0 - smoothstep(0.0010, 0.0010 + soft, off_line);
        float under = 1.0 - smoothstep(tall, tall + soft, up);
        float3 tint = lerp(low, high, saturate(up / max(reach, 1e-3)));
        color += tint * under * 0.10 * saturate(up / max(tall, 1e-3)) * fade;
        color += tint * line_ * 0.50 * fade;
        color += accent * exp(-max(up - tall, 0.0) * 45.0) * 0.04 * saturate(tall * 12.0) * fade;
    }

    // The waterline itself.
    color += accent * (1.0 - smoothstep(0.0, soft, abs(above))) * 0.10;

    // Darker towards the corners.
    float2 c = uv - 0.5;
    return color * (1.0 - 0.6 * dot(c, c));
}
