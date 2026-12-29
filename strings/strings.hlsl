// Strings: taut strings from one side of the desktop to the other. Each
// one listens to its own part of the pitches, the lowest string at the
// bottom, and swings as a plucked string does: in loops between points
// that stay still, more loops the higher the string.
//
// `reads=audio` in module.txt is what gives the shader the sound. Until
// the user allows it, and whenever nothing plays, every level is 0 and
// the strings hang straight and still.

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float aspect = resolution.x / height_px;
    float soft = 1.5 / height_px;

    // The strings share the middle of the screen, one to a lane. A string
    // never swings out of its lane, so a pixel only has to look at one.
    const float lowest = 0.86;
    const float spread = 0.72;
    float count = floor(clamp(opt_count, 2.0, 14.0));
    float lane = spread / count;
    float i = clamp(floor((lowest - uv.y) / lane), 0.0, count - 1.0);
    float rest = lowest - (i + 0.5) * lane;
    float place = i / max(count - 1.0, 1.0);

    // How far it swings: as loud as its pitches are.
    float loud = saturate(wx_spectrum((i + 0.5) / count) * opt_react);
    float reach = loud * lane * 0.38;

    // The string's shape at this moment.
    float loops = 1.0 + i;
    float along = uv.x * WX_PI * loops;
    float swing = sin(time * (7.0 + 1.7 * i) + i * 2.4);
    float y = rest + reach * sin(along) * swing;
    float slope = reach * swing * cos(along) * WX_PI * loops / aspect;
    float off_line = abs(uv.y - y) / sqrt(1.0 + slope * slope) * height_px;

    // Low strings are thicker.
    float thick = lerp(1.7, 0.9, place);
    float line_ = 1.0 - smoothstep(thick - 0.4, thick + 0.9, off_line);

    // The space a sounding string sweeps through, brightest at its edges
    // where the string turns back.
    float sweep = reach * abs(sin(along));
    float from_rest = abs(uv.y - rest);
    float within = (1.0 - smoothstep(sweep, sweep + soft, from_rest)) * saturate(sweep * height_px * 0.5);
    float edge = pow(saturate(from_rest / max(sweep, 1e-4)), 3.0);

    float3 color = float3(0.006, 0.006, 0.010);
    // A faint wash of light behind the strings.
    color += accent * exp(-sq((uv.y - 0.5) * 2.2)) * 0.020;

    float3 tint = lerp(accent, lerp(accent, highlight, 0.6), place);
    // Strings fade a little towards the two sides they are fixed at.
    float ends = 0.45 + 0.55 * sin(uv.x * WX_PI);
    color += tint * line_ * (0.24 + 0.36 * loud) * ends;
    color += tint * within * (0.04 + 0.12 * edge) * loud * opt_blur * ends;

    // Darker towards the corners.
    float2 c = uv - 0.5;
    return color * (1.0 - 0.7 * dot(c, c));
}
