// Pulse: faint rings around a soft light. The bass makes the light and
// the rings swell outward; each ring brightens with its own pitch, low at
// the centre and high at the rim; the treble sets small glints running
// along the rings.
//
// `reads=audio` in module.txt is what gives the shader the sound. Until
// the user allows it, and whenever nothing plays, every level is 0 and
// the rings stand still.

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float aspect = resolution.x / height_px;

    // opt_position is the place of the choice: 0 the middle of the canvas,
    // 1 the middle of its left half, 2 of its right half.
    float middle = opt_position < 0.5 ? 0.5 : (opt_position < 1.5 ? 0.25 : 0.75);
    // Units of screen height from that point.
    float2 d = float2((uv.x - middle) * aspect, uv.y - 0.5);
    float r = length(d);

    float bass = saturate(sound.y * opt_react);
    float treble = saturate(sound.w * opt_react);

    // The bass pushes everything outward by up to a tenth.
    float swell = 1.0 + 0.10 * bass;
    float rr = r / swell;

    float3 color = float3(0.006, 0.006, 0.010);

    // The light in the middle: wider and a little brighter with the bass.
    color += accent * exp(-rr * rr * 9.0) * (0.10 + 0.14 * bass);
    color += accent * exp(-rr * 2.2) * 0.035;

    // Rings, opt_rings of them to one screen height. The whole of a ring
    // takes its pitch from how far out it is.
    float v = rr * opt_rings;
    float ring = floor(v);
    float loud = saturate(wx_spectrum(saturate((ring + 0.5) / opt_rings / 0.95)) * opt_react);
    float off_line = abs(frac(v) - 0.5) * swell / opt_rings * height_px;
    float line_ = 1.0 - smoothstep(0.5, 1.6, off_line);
    // A sounding ring also glows a few pixels to each side.
    float halo = exp(-sq(off_line / (3.0 + 9.0 * loud)));

    float3 tint = lerp(accent, highlight, saturate(rr * 0.9) * 0.5);
    float far = exp(-rr * 1.6);
    color += tint * line_ * (0.06 + 0.10 * far + 0.28 * loud);
    color += tint * halo * loud * 0.07;

    // Glints: a grain that runs round each ring, seen only where it peaks
    // and only as bright as the treble.
    float2 round_ = d / max(r, 1e-4);
    float grain = noise(round_ * (6.0 + ring * 1.5) + float2(ring * 7.3, time * 2.5 + ring));
    float glint = smoothstep(0.66, 0.92, grain) * treble * opt_glints;
    color += highlight * line_ * glint * 0.55;

    // Darker towards the corners.
    float2 c = uv - 0.5;
    return color * (1.0 - 0.7 * dot(c, c));
}
