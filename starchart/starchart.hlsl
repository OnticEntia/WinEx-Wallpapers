// Star chart: a live celestial atlas computed from your place (via
// Open-Meteo geocoding), date, and local clock. Forty-nine real J2000 bright
// stars and thirty-seven constellation edges wheel slowly across the sky
// around your Local Sidereal Time, laid over a tilted Milky Way dust band,
// RA/Dec celestial graticule, and an ecliptic arc carrying approximate Sun
// and Moon markers.
//
// In `panoramic` mode the sky sweeps seamlessly across single or dual-monitor
// widths with no seam down the middle. In `planisphere` mode, dual monitors
// frame twin engraved celestial dials (local zenith sky and opposite meridian)
// with degree ticks and cardinal notches.
//
// `reads=audio,cpu,network` gives subtle life on strictly monotonic `time`:
// audio sends a gentle pulse along constellation lines and the ecliptic, CPU
// widens star scintillation and feeds rare meteors, and network traffic softly
// brightens the Milky Way dust clouds.

static const float GAL_RA = 3.3660;    // J2000 galactic north pole RA (192.86 deg)
static const float GAL_DEC = 0.4735;   // J2000 galactic north pole Dec (27.13 deg)
static const float OBLIQ = 0.4091;     // Earth's axial tilt (23.44 deg)
static const float PLANI_FOV = 1.6755; // 96 deg radius per planisphere dial

// 49 real J2000 bright stars: (RA rad, Dec rad, magnitude weight, temp 0=blue..1=gold)
static const int STAR_COUNT = 49;
static const float4 STARS[STAR_COUNT] = {
    // 0..6 Ursa Major (Big Dipper)
    float4(2.8960,  1.0777, 0.78, 0.85), // 0 Dubhe
    float4(2.8879,  0.9840, 0.68, 0.30), // 1 Merak
    float4(3.1146,  0.9371, 0.67, 0.30), // 2 Phecda
    float4(3.2089,  0.9954, 0.54, 0.32), // 3 Megrez
    float4(3.3772,  0.9767, 0.78, 0.30), // 4 Alioth
    float4(3.5078,  0.9587, 0.70, 0.30), // 5 Mizar
    float4(3.6107,  0.8606, 0.76, 0.12), // 6 Alkaid
    // 7..11 Cassiopeia
    float4(0.0401,  1.0324, 0.70, 0.45), // 7 Caph
    float4(0.1767,  0.9868, 0.70, 0.85), // 8 Schedar
    float4(0.2474,  1.0598, 0.67, 0.08), // 9 Gamma Cas
    float4(0.3744,  1.0514, 0.64, 0.32), // 10 Ruchbah
    float4(0.4993,  1.1113, 0.54, 0.12), // 11 Segin
    // 12..18 Orion
    float4(1.5496,  0.1293, 0.98, 1.00), // 12 Betelgeuse
    float4(1.4187,  0.1108, 0.80, 0.10), // 13 Bellatrix
    float4(1.3724, -0.1431, 1.00, 0.08), // 14 Rigel
    float4(1.5174, -0.1688, 0.73, 0.08), // 15 Saiph
    float4(1.4868, -0.0339, 0.78, 0.06), // 16 Alnitak
    float4(1.4671, -0.0209, 0.79, 0.06), // 17 Alnilam
    float4(1.4485, -0.0052, 0.70, 0.06), // 18 Mintaka
    // 19..23 Cygnus (Northern Cross)
    float4(5.4169,  0.7903, 0.87, 0.26), // 19 Deneb
    float4(5.3329,  0.7027, 0.71, 0.55), // 20 Sadr
    float4(5.4376,  0.5929, 0.67, 0.85), // 21 Gienah
    float4(5.1705,  0.7877, 0.61, 0.22), // 22 Fawaris
    float4(5.1082,  0.4880, 0.58, 0.88), // 23 Albireo
    // 24..27 Leo
    float4(2.6544,  0.2089, 0.85, 0.14), // 24 Regulus
    float4(3.0939,  0.2543, 0.72, 0.32), // 25 Denebola
    float4(2.7052,  0.3463, 0.73, 0.86), // 26 Algieba
    float4(2.9413,  0.3581, 0.66, 0.32), // 27 Zosma
    // 28..33 Scorpius
    float4(4.3171, -0.4613, 0.92, 1.00), // 28 Antares
    float4(4.5972, -0.6475, 0.80, 0.10), // 29 Shaula
    float4(4.2126, -0.3457, 0.65, 0.08), // 30 Graffias
    float4(4.1904, -0.3948, 0.69, 0.08), // 31 Dschubba
    float4(4.6134, -0.7505, 0.76, 0.48), // 32 Sargas
    float4(4.4077, -0.5985, 0.69, 0.88), // 33 Epsilon Sco
    // 34..36 Lyra
    float4(4.8737,  0.6768, 1.00, 0.24), // 34 Vega
    float4(4.9310,  0.5822, 0.52, 0.14), // 35 Sheliak
    float4(4.9695,  0.5705, 0.56, 0.16), // 36 Sulafat
    // 37..38 Canis Major
    float4(1.7677, -0.2918, 1.08, 0.22), // 37 Sirius
    float4(1.8266, -0.5056, 0.82, 0.08), // 38 Adhara
    // 39..40 Gemini
    float4(1.9837,  0.5566, 0.81, 0.26), // 39 Castor
    float4(2.0303,  0.4892, 0.89, 0.85), // 40 Pollux
    // 41..48 Solo bright anchor stars
    float4(0.6624,  1.5579, 0.76, 0.55), // 41 Polaris
    float4(3.7335,  0.3348, 1.02, 0.90), // 42 Arcturus
    float4(1.3818,  0.8029, 1.00, 0.68), // 43 Capella
    float4(1.2040,  0.2882, 0.93, 0.95), // 44 Aldebaran
    float4(5.1957,  0.1548, 0.94, 0.34), // 45 Altair
    float4(6.0112, -0.5170, 0.88, 0.28), // 46 Fomalhaut
    float4(2.0041,  0.0911, 0.99, 0.48), // 47 Procyon
    float4(3.5133, -0.1948, 0.91, 0.08)  // 48 Spica
};

static const int EDGE_COUNT = 37;
static const float4 EDGE_SEG[EDGE_COUNT] = {
    float4(2.8960, 1.0777, 2.8879, 0.9840),
    float4(2.8879, 0.9840, 3.1146, 0.9371),
    float4(3.1146, 0.9371, 3.2089, 0.9954),
    float4(3.2089, 0.9954, 2.8960, 1.0777),
    float4(3.2089, 0.9954, 3.3772, 0.9767),
    float4(3.3772, 0.9767, 3.5078, 0.9587),
    float4(3.5078, 0.9587, 3.6107, 0.8606),
    float4(0.0401, 1.0324, 0.1767, 0.9868),
    float4(0.1767, 0.9868, 0.2474, 1.0598),
    float4(0.2474, 1.0598, 0.3744, 1.0514),
    float4(0.3744, 1.0514, 0.4993, 1.1113),
    float4(1.5496, 0.1293, 1.4187, 0.1108),
    float4(1.5496, 0.1293, 1.4868, -0.0339),
    float4(1.4187, 0.1108, 1.4485, -0.0052),
    float4(1.4868, -0.0339, 1.4671, -0.0209),
    float4(1.4671, -0.0209, 1.4485, -0.0052),
    float4(1.4868, -0.0339, 1.5174, -0.1688),
    float4(1.4485, -0.0052, 1.3724, -0.1431),
    float4(1.3724, -0.1431, 1.5174, -0.1688),
    float4(5.4169, 0.7903, 5.3329, 0.7027),
    float4(5.3329, 0.7027, 5.1082, 0.4880),
    float4(5.1705, 0.7877, 5.3329, 0.7027),
    float4(5.3329, 0.7027, 5.4376, 0.5929),
    float4(2.6544, 0.2089, 2.7052, 0.3463),
    float4(2.7052, 0.3463, 2.9413, 0.3581),
    float4(2.9413, 0.3581, 3.0939, 0.2543),
    float4(3.0939, 0.2543, 2.6544, 0.2089),
    float4(4.2126, -0.3457, 4.1904, -0.3948),
    float4(4.1904, -0.3948, 4.3171, -0.4613),
    float4(4.3171, -0.4613, 4.4077, -0.5985),
    float4(4.4077, -0.5985, 4.6134, -0.7505),
    float4(4.6134, -0.7505, 4.5972, -0.6475),
    float4(4.8737, 0.6768, 4.9310, 0.5822),
    float4(4.9310, 0.5822, 4.9695, 0.5705),
    float4(4.9695, 0.5705, 4.8737, 0.6768),
    float4(1.7677, -0.2918, 1.8266, -0.5056),
    float4(1.9837, 0.5566, 2.0303, 0.4892)
};

float wrap_ra(float a)
{
    return frac(a / WX_TAU + 0.5) * WX_TAU - WX_PI;
}

float seg_dist(float2 p, float2 a, float2 b)
{
    float2 pa = p - a;
    float2 ba = b - a;
    float h = saturate(dot(pa, ba) / max(dot(ba, ba), 1e-6));
    return length(pa - ba * h);
}

float3 star_color(float temp)
{
    float3 cool = float3(0.68, 0.82, 1.00);
    float3 mid  = float3(0.96, 0.96, 0.98);
    float3 warm = float3(1.00, 0.78, 0.50);
    return (temp < 0.45) ? lerp(cool, mid, temp / 0.45) : lerp(mid, warm, (temp - 0.45) / 0.55);
}

// Fast single-cell isotropic background starfield rendered directly in screen pixels.
float bg_stars(float2 c_uv, float2 density_xy, float2 cell_px, float thresh,
               float seed, float cpu_load, float ui_scale)
{
    float2 g = c_uv * density_xy;
    float2 cell = floor(g);
    float2 f = frac(g) - 0.5;
    float pick = hash(cell + seed);
    if (pick < thresh)
        return 0.0;

    float2 off = (float2(hash(cell + seed + 17.3), hash(cell + seed + 53.1)) - 0.5) * 0.65;
    float2 d_px = (f - off) * cell_px;
    float r_px = length(d_px);
    float r_star = lerp(0.70, 1.35, frac((pick - thresh) * 29.0)) * ui_scale;
    float core = exp(-sq(r_px / max(r_star, 0.35)));
    float tw_depth = lerp(0.28, 0.68, cpu_load);
    float twinkle = (1.0 - tw_depth * 0.5)
                  + (tw_depth * 0.5) * sin(time * (0.9 + 1.1 * pick) + pick * 47.0);
    return core * twinkle * lerp(0.35, 0.95, frac(pick * 83.7));
}

// Rare diagonal shooting star slot on strictly monotonic time.
float meteor_streak(float2 uv_p, float period, float seed)
{
    float slot = floor(time / period + seed);
    float age = frac(time / period + seed) * period;
    if (age > 1.15)
        return 0.0;

    float h1 = hash(float2(slot, seed + 1.3));
    float h2 = hash(float2(slot, seed + 7.9));
    float h3 = hash(float2(slot, seed + 19.1));

    float2 start = float2((h1 - 0.5) * 1.4, 0.12 + h2 * 0.42);
    float angle = (h3 > 0.5 ? 0.42 : -0.42) + (h2 - 0.5) * 0.16;
    float2 dir = normalize(float2(cos(angle), 0.58 + 0.18 * h1));

    float progress = age / 1.15;
    float2 head = start + dir * (progress * 0.52);
    float2 tail = head - dir * (0.14 * sin(progress * WX_PI));
    float2 pa = uv_p - tail;
    float2 ba = head - tail;
    float t_seg = saturate(dot(pa, ba) / max(dot(ba, ba), 1e-6));
    float d = length(pa - ba * t_seg);
    float fade = sin(progress * WX_PI);
    return exp(-sq(d / 0.0018)) * pow(t_seg, 2.2) * fade;
}

// Pure projection helper (no `out` params or bool short-circuiting issues in ps_5_0).
// Returns (proj.x, proj.y, valid_flag).
float3 proj_planisphere(float s_ra, float s_dec, float c_ra, float c_dec)
{
    float dra = wrap_ra(s_ra - c_ra);
    float sin_c_dec = sin(c_dec);
    float cos_c_dec = cos(c_dec);
    float sin_s_dec = sin(s_dec);
    float cos_s_dec = cos(s_dec);
    float cos_dra = cos(dra);
    float cos_c = sin_c_dec * sin_s_dec + cos_c_dec * cos_s_dec * cos_dra;
    float c = acos(clamp(cos_c, -1.0, 1.0));
    float valid = (c < PLANI_FOV * 1.18) ? 1.0 : 0.0;
    float sin_c = sin(c);
    float k = (sin_c > 1e-4) ? ((c / PLANI_FOV) / sin_c) : (1.0 / PLANI_FOV);
    float px_n = cos_s_dec * sin(dra) * k;
    float py_n = -(cos_c_dec * sin_s_dec - sin_c_dec * cos_s_dec * cos_dra) * k;
    return float3(px_n, py_n, valid);
}

float3 effect(float2 uv, float2 px)
{
    float height_px = max(resolution.y, 1.0);
    float width_px = max(resolution.x, 1.0);
    float aspect = width_px / height_px;
    float ui_scale = max(height_px / 1080.0, 0.35);
    float2 p = float2((uv.x - 0.5) * aspect, uv.y);

    // Local Sidereal Time & observer latitude (from Open-Meteo geocoding, fallback 40N 95W).
    float obs_lat = (net_has_lat > 0.5 && net_has_lon > 0.5) ? net_lat : 40.0;
    float obs_lon = (net_has_lat > 0.5 && net_has_lon > 0.5) ? net_lon : -95.0;
    float tz_off = obs_lon - round(obs_lon / 15.0) * 15.0;
    float lst = WX_TAU * frac((date.w - 265.0) / 365.2422 + clock.x * 1.0027379 / 24.0 + tz_off / 360.0);
    float lat_r = radians(obs_lat);

    // Living system metrics (all animations remain strictly monotonic on `time`).
    float living = clamp(opt_glitter, 0.0, 2.0);
    float cpu_load = saturate(stats.x * living);
    float net_breeze = saturate(max(sys_down.w > 0.5 ? sys_down.y : 0.0,
                                    sys_up.w > 0.5 ? sys_up.y : 0.0) * living);
    float a_level = saturate(sound.x);
    float a_bass = saturate(sound.y);
    float a_treble = saturate(sound.w);

    // Palette selection: 0 midnight, 1 brass, 2 theme.
    float3 bg_base;
    float3 line_col;
    float3 grid_col;
    float3 ecl_col;
    float3 mw_col;
    float3 ring_col;
    if (opt_palette < 0.5)
    {
        bg_base  = float3(0.008, 0.012, 0.028);
        line_col = float3(0.42, 0.56, 0.80);
        grid_col = float3(0.18, 0.26, 0.42);
        ecl_col  = float3(0.76, 0.62, 0.34);
        mw_col   = float3(0.13, 0.17, 0.28);
        ring_col = float3(0.44, 0.56, 0.78);
    }
    else if (opt_palette < 1.5)
    {
        bg_base  = float3(0.010, 0.014, 0.026);
        line_col = float3(0.72, 0.56, 0.30);
        grid_col = float3(0.32, 0.25, 0.14);
        ecl_col  = float3(0.92, 0.70, 0.32);
        mw_col   = float3(0.14, 0.14, 0.19);
        ring_col = float3(0.80, 0.63, 0.34);
    }
    else
    {
        bg_base  = lerp(float3(0.007, 0.008, 0.014), accent * 0.04, 0.35);
        line_col = lerp(accent, highlight, 0.38);
        grid_col = lerp(accent, float3(0.2, 0.24, 0.32), 0.5);
        ecl_col  = lerp(highlight, float3(0.95, 0.80, 0.48), 0.35);
        mw_col   = lerp(float3(0.08, 0.10, 0.15), accent * 0.42, 0.55);
        ring_col = lerp(accent, highlight, 0.55);
    }

    // Sun & Moon positions along the ecliptic from current date.
    float sun_ra = WX_TAU * frac((date.w - 80.0) / 365.2422);
    float days = (date.x - 2000.0) * 365.2425 + date.w - 6.0;
    float lunar_phase = frac(days / 29.530588);
    float moon_ra = frac((sun_ra / WX_TAU) + lunar_phase) * WX_TAU;
    float sun_dec = atan(tan(OBLIQ) * sin(sun_ra));
    float moon_dec = atan(tan(OBLIQ) * sin(moon_ra));

    // Projection setup.
    bool is_plani = (opt_style >= 0.5);
    bool in_sky = true;
    float ra = 0.0;
    float dec = 0.0;
    float c_ra = lst;
    float c_dec = lat_r;
    float2 dial_c = float2(0.0, 0.5);
    float dial_r = 0.42;
    float2 dial_d = float2(0.0, 0.0);
    float span_ra = lerp(WX_TAU * 0.55, WX_TAU, saturate((aspect - 1.77) / 1.78));
    float span_dec = radians(130.0);
    float d_ra_px = span_ra / width_px;
    float d_dec_px = span_dec / height_px;

    float3 color = bg_base;
    float bezel_glow = 0.0;

    if (!is_plani)
    {
        // Clamp center declination so the panoramic sky always fills 100% top-to-bottom.
        float dec_center = clamp(lat_r, -WX_PI * 0.5 + span_dec * 0.5, WX_PI * 0.5 - span_dec * 0.5);
        ra = frac((lst + (uv.x - 0.5) * span_ra) / WX_TAU) * WX_TAU;
        dec = dec_center + (0.5 - uv.y) * span_dec;
        in_sky = true;

        color += mw_col * exp(-sq((uv.y - 0.5) * 1.9)) * 0.22;
    }
    else
    {
        bool twin = (aspect > 2.2);
        if (twin)
        {
            bool right = (uv.x >= 0.5);
            dial_c = float2((right ? 0.25 : -0.25) * aspect, 0.5);
            dial_r = min(0.415, aspect * 0.21);
            c_ra = right ? (lst + WX_PI) : lst;
            c_dec = right ? -lat_r : lat_r;
        }
        else
        {
            dial_c = float2(0.0, 0.5);
            dial_r = 0.425;
            c_ra = lst;
            c_dec = lat_r;
        }

        float2 rel = p - dial_c;
        dial_d = rel / dial_r;
        float rho = length(dial_d);
        in_sky = (rho <= 1.0);

        float ang = min(rho, 1.05) * PLANI_FOV;
        float north_y = -dial_d.y;
        float sin_dec = cos(ang) * sin(c_dec) + (rho > 1e-4 ? (sin(ang) * (north_y / rho) * cos(c_dec)) : 0.0);
        dec = asin(clamp(sin_dec, -1.0, 1.0));
        ra = frac((c_ra + atan2(dial_d.x * sin(ang),
                                rho * cos(c_dec) * cos(ang) - north_y * sin(c_dec) * sin(ang))) / WX_TAU) * WX_TAU;

        // Engraved outer bezel rings, 5 deg / 30 deg ticks, and cardinal N/E/S/W notches.
        float rho_px = (rho - 1.0) * dial_r * height_px;
        float outer_ring = 1.0 - smoothstep(0.6, 1.8, abs(rho_px));
        float inner_ring = 1.0 - smoothstep(0.5, 1.5, abs(rho_px + 10.0 * ui_scale));
        float outer_lip  = 1.0 - smoothstep(0.5, 1.5, abs(rho_px - 14.0 * ui_scale));
        float az = atan2(dial_d.y, dial_d.x);
        float a_deg = frac(az / WX_TAU + 1.0) * 360.0;
        float r_px = dial_r * height_px;
        float d5  = abs(frac(a_deg / 5.0 + 0.5) - 0.5) * 5.0 * (WX_PI / 180.0) * r_px;
        float d30 = abs(frac(a_deg / 30.0 + 0.5) - 0.5) * 30.0 * (WX_PI / 180.0) * r_px;
        float d90 = abs(frac(a_deg / 90.0 + 0.5) - 0.5) * 90.0 * (WX_PI / 180.0) * r_px;

        float t5  = (1.0 - smoothstep(0.4, 1.2, d5))  * step(0.0, rho_px) * step(rho_px, 6.0 * ui_scale);
        float t30 = (1.0 - smoothstep(0.5, 1.5, d30)) * step(-2.0 * ui_scale, rho_px) * step(rho_px, 12.0 * ui_scale);
        float t90 = (1.0 - smoothstep(0.9, 2.1, d90)) * step(-5.0 * ui_scale, rho_px) * step(rho_px, 20.0 * ui_scale);

        bezel_glow = outer_ring * 0.65 + inner_ring * 0.25 + outer_lip * 0.30
                   + t5 * 0.28 + t30 * 0.55 + t90 * 0.85;

        if (!in_sky)
        {
            color = bg_base * 0.68;
            color += ring_col * bezel_glow * 0.62;
            color += ring_col * exp(-max(rho_px / ui_scale, 0.0) * 0.032) * 0.035;
        }
    }

    if (in_sky)
    {
        float cos_dec = max(cos(dec), 0.14);

        // Tilted Milky Way dust band (~62.9 deg galactic plane inclination).
        float sin_b = sin(dec) * sin(GAL_DEC) + cos(dec) * cos(GAL_DEC) * cos(ra - GAL_RA);
        float mw_env = exp(-sq(sin_b / 0.25));
        float mw_cloud = fbm(float2(ra * 2.1 + 1.3, sin_b * 5.2 + 3.7));
        float mw_dust = smoothstep(0.44, 0.74, fbm(float2(ra * 4.2 - 2.1, sin_b * 10.5)));
        float mw_rift = exp(-sq(sin_b / 0.055)) * mw_dust * 0.55;
        float mw = mw_env * smoothstep(0.24, 0.82, mw_cloud) * (1.0 - mw_rift);
        color += mw_col * mw * (0.62 + 0.36 * net_breeze);

        // Fast isotropic circular background star layers (no neighbor loops, zero oval stretch).
        float2 d1 = float2(128.0, 64.0);
        float2 d2 = float2(240.0, 120.0);
        float2 cpx1, cpx2;
        if (!is_plani)
        {
            cpx1 = float2((WX_TAU / d1.x) / max(d_ra_px, 1e-6), (WX_PI / d1.y) / max(d_dec_px, 1e-6));
            cpx2 = float2((WX_TAU / d2.x) / max(d_ra_px, 1e-6), (WX_PI / d2.y) / max(d_dec_px, 1e-6));
        }
        else
        {
            float px_rad = PLANI_FOV / max(dial_r * height_px, 1.0);
            cpx1 = float2((WX_TAU / d1.x) * max(cos_dec, 0.20) / px_rad, (WX_PI / d1.y) / px_rad);
            cpx2 = float2((WX_TAU / d2.x) * max(cos_dec, 0.20) / px_rad, (WX_PI / d2.y) / px_rad);
        }
        float2 bg_uv = float2(ra / WX_TAU, dec / WX_PI + 0.5);
        float b1 = bg_stars(bg_uv, d1, cpx1, 0.915, 2.7, cpu_load, ui_scale);
        float b2 = bg_stars(bg_uv, d2, cpx2, 0.935, 11.9, cpu_load, ui_scale);
        float b_tot = b1 * 0.42 + b2 * 0.26 * (1.0 + 0.6 * mw_env);
        float3 b_tint = lerp(float3(0.76, 0.85, 1.0), float3(1.0, 0.94, 0.84), frac(b1 * 3.7));
        color += b_tint * b_tot * lerp(0.55, 0.95, 0.5 + 0.5 * living);

        // Celestial RA/Dec graticule & ecliptic arc.
        if (opt_grid > 0.5)
        {
            float grid_line = 0.0;
            if (!is_plani)
            {
                float dra_g = abs(frac(ra / (WX_TAU / 12.0) + 0.5) - 0.5) * (WX_TAU / 12.0) / d_ra_px;
                float ddec_g = abs(frac(dec / (WX_PI / 6.0) + 0.5) - 0.5) * (WX_PI / 6.0) / d_dec_px;
                float d_eq = abs(dec) / d_dec_px;
                grid_line = (1.0 - smoothstep(0.4, 1.2, dra_g)) * 0.26
                          + (1.0 - smoothstep(0.4, 1.2, ddec_g)) * 0.26
                          + (1.0 - smoothstep(0.6, 1.6, d_eq)) * 0.34;
            }
            else
            {
                float d_ra_line = abs(frac(ra / (WX_TAU / 12.0) + 0.5) - 0.5) * (WX_TAU / 12.0) * cos_dec;
                float d_dec_line = abs(frac(dec / (WX_PI / 6.0) + 0.5) - 0.5) * (WX_PI / 6.0);
                float px_rad = PLANI_FOV / max(dial_r * height_px, 1.0);
                float d_eq = abs(dec);
                grid_line = (1.0 - smoothstep(0.4 * px_rad, 1.2 * px_rad, d_ra_line)) * 0.24
                          + (1.0 - smoothstep(0.4 * px_rad, 1.2 * px_rad, d_dec_line)) * 0.24
                          + (1.0 - smoothstep(0.6 * px_rad, 1.6 * px_rad, d_eq)) * 0.34;
            }
            color += grid_col * grid_line * 0.38;

            // Ecliptic arc: dec = atan(tan(OBLIQ) * sin(ra)).
            float ecl_dec = atan(tan(OBLIQ) * sin(ra));
            float ecl_slope = tan(OBLIQ) * cos(ra) / (1.0 + sq(tan(OBLIQ) * sin(ra)));
            float d_ecl_rad = abs(dec - ecl_dec) / sqrt(1.0 + sq(ecl_slope / max(cos_dec, 0.25)));
            float d_ecl_px = (!is_plani)
                ? d_ecl_rad / max(d_dec_px, 1e-5)
                : d_ecl_rad / (PLANI_FOV / max(dial_r * height_px, 1.0));
            float ecl_dash = 0.65 + 0.35 * smoothstep(0.1, 0.4, frac(ra * 6.0 / WX_TAU));
            float ecl_line = (1.0 - smoothstep(0.55, 1.75, d_ecl_px)) * ecl_dash;
            float ecl_halo = exp(-sq(d_ecl_px / max(6.0 * ui_scale, 1.8)));
            float ecl_pulse = 0.5 + 0.5 * sin(ra * 3.0 - time * 0.7);
            color += ecl_col * (ecl_line * (0.40 + 0.28 * a_bass * ecl_pulse)
                              + ecl_halo * (0.045 + 0.08 * a_bass));

            // Approximate live Sun & Moon markers along the ecliptic (scaled by ui_scale).
            float2 sun_px = float2(1e5, 1e5);
            float2 moon_px = float2(1e5, 1e5);
            if (!is_plani)
            {
                sun_px = float2(wrap_ra(sun_ra - ra) / d_ra_px, (dec - sun_dec) / d_dec_px);
                moon_px = float2(wrap_ra(moon_ra - ra) / d_ra_px, (dec - moon_dec) / d_dec_px);
            }
            else
            {
                float3 sp = proj_planisphere(sun_ra, sun_dec, c_ra, c_dec);
                if (sp.z > 0.5)
                    sun_px = (dial_d - sp.xy) * (dial_r * height_px);
                float3 mp = proj_planisphere(moon_ra, moon_dec, c_ra, c_dec);
                if (mp.z > 0.5)
                    moon_px = (dial_d - mp.xy) * (dial_r * height_px);
            }
            float ds = length(sun_px) / ui_scale;
            color += float3(1.0, 0.76, 0.36)
                   * (exp(-sq(ds / 3.8)) * 0.85 + (1.0 - smoothstep(0.5, 1.5, abs(ds - 8.5))) * 0.52);

            float2 m_u = moon_px / ui_scale;
            float dm = length(m_u);
            float m_disc = 1.0 - smoothstep(4.2, 5.4, dm);
            float m_sh = 1.0 - smoothstep(3.6, 4.8, length(m_u - float2(cos(lunar_phase * WX_TAU) * 4.2, -1.0)));
            color += float3(0.88, 0.92, 1.0)
                   * (m_disc * (1.0 - m_sh * 0.85) * 0.82 + exp(-sq(dm / 9.5)) * 0.14);
        }

        // Constellation lines & bright stars.
        float scale_px = dial_r * height_px;
        if (opt_lines > 0.5)
        {
            float line_glow = 0.0;
            for (int e = 0; e < EDGE_COUNT; e++)
            {
                float4 seg = EDGE_SEG[e];
                float2 s0 = seg.xy;
                float2 s1 = seg.zw;
                float d_px = 1e5;

                if (!is_plani)
                {
                    if (abs(wrap_ra(s1.x - s0.x)) < WX_PI * 0.6)
                    {
                        float ax = wrap_ra(s0.x - ra);
                        float bx = ax + wrap_ra(s1.x - s0.x);
                        float2 pa = float2(ax / d_ra_px, (dec - s0.y) / d_dec_px);
                        float2 pb = float2(bx / d_ra_px, (dec - s1.y) / d_dec_px);
                        float pad = max(10.0 * ui_scale, 3.0);
                        if (min(pa.x, pb.x) <= pad && max(pa.x, pb.x) >= -pad &&
                            min(pa.y, pb.y) <= pad && max(pa.y, pb.y) >= -pad)
                        {
                            d_px = seg_dist(float2(0.0, 0.0), pa, pb);
                        }
                    }
                }
                else
                {
                    float3 p0 = proj_planisphere(s0.x, s0.y, c_ra, c_dec);
                    float3 p1 = proj_planisphere(s1.x, s1.y, c_ra, c_dec);
                    if (p0.z > 0.5 && p1.z > 0.5)
                    {
                        float2 q0 = (dial_d - p0.xy) * scale_px;
                        float2 q1 = (dial_d - p1.xy) * scale_px;
                        float pad = max(10.0 * ui_scale, 3.0);
                        if (min(q0.x, q1.x) <= pad && max(q0.x, q1.x) >= -pad &&
                            min(q0.y, q1.y) <= pad && max(q0.y, q1.y) >= -pad)
                        {
                            d_px = seg_dist(float2(0.0, 0.0), q0, q1);
                        }
                    }
                }

                if (d_px < 100.0)
                {
                    float core_l = 1.0 - smoothstep(0.45, 1.45, d_px);
                    float halo_l = exp(-sq(d_px / max(4.2 * ui_scale, 1.6)));
                    float pulse = 0.5 + 0.5 * sin((float)e * 0.9 - time * 1.1);
                    line_glow = max(line_glow, core_l * (0.42 + 0.34 * a_level * pulse)
                                             + halo_l * (0.045 + 0.14 * a_treble * pulse));
                }
            }
            color += line_col * line_glow;
        }

        // Catalog bright stars with realistic temperature tint & 4-point diffraction spikes.
        float3 star_rgb = float3(0.0, 0.0, 0.0);
        for (int s = 0; s < STAR_COUNT; s++)
        {
            float4 st = STARS[s];
            float2 dp = float2(1e5, 1e5);
            if (!is_plani)
            {
                float dx_r = wrap_ra(st.x - ra);
                float dy_r = dec - st.y;
                float bound = max(28.0 * ui_scale, 10.0);
                if (abs(dx_r) <= d_ra_px * bound && abs(dy_r) <= d_dec_px * bound)
                    dp = float2(dx_r / d_ra_px, dy_r / d_dec_px);
            }
            else
            {
                float3 sp = proj_planisphere(st.x, st.y, c_ra, c_dec);
                if (sp.z > 0.5)
                    dp = (dial_d - sp.xy) * scale_px;
            }

            float bound_px = max(28.0 * ui_scale, 10.0);
            if (abs(dp.x) <= bound_px && abs(dp.y) <= bound_px)
            {
                float2 d_u = dp / ui_scale;
                float d = length(d_u);
                float w = st.z;
                float r_core = lerp(1.15, 2.75, saturate(w * 0.95));
                float tw = 0.84 + 0.16 * sin(time * (1.2 + 0.6 * frac((float)s * 0.37)) + (float)s * 3.1);
                float core = exp(-sq(d / r_core));
                float halo = exp(-sq(d / (r_core * 3.6))) * 0.30 * w;
                float spike = (w > 0.80)
                    ? (exp(-abs(d_u.x) * 0.95) * exp(-abs(d_u.y) * 0.14)
                     + exp(-abs(d_u.y) * 0.95) * exp(-abs(d_u.x) * 0.14)) * (w - 0.72) * 0.72
                    : 0.0;
                float energy = (core * 1.15 + halo + spike) * tw * (0.85 + 0.25 * a_treble);
                star_rgb += star_color(st.w) * energy;
            }
        }
        color += star_rgb;

        // Occasional shooting stars streaking across the sky (monotonic time).
        if (living > 0.01)
        {
            float m1 = meteor_streak(p, 9.5, 1.7);
            float m2 = meteor_streak(p, 13.7, 5.3);
            color += lerp(float3(0.84, 0.92, 1.0), highlight, 0.3) * (m1 + m2) * 0.75 * saturate(living);
        }

        if (is_plani)
            color += ring_col * bezel_glow * 0.58;
    }

    // Gentle corner vignette.
    float2 c = uv - 0.5;
    color *= 1.0 - 0.30 * dot(c, c);
    return color;
}
