// 🌲 Spore glow (v0.2): Wick, 2026-12-14
//
// Light, not decoration. Two kinds of light:
//
// 1. The glow. Everything bright on the screen (Claude's words, your
//    words, the mushrooms in the corner) gives off a soft halo, the way
//    light spreads a little in mist. Dark stays dark, so the forest stays
//    quiet and the text stays the clearest thing on screen.
//
// 2. The dividers. Long thin horizontal lines, like the two Claude Code
//    draws around the box where Woodi writes, turn golden and give off a
//    soft golden light above and below, like the borders in her picture.
//    A line has to run unbroken across about two and a half character
//    widths to count, so ordinary letters don't light up.
//
// Only the fireflies move, and only softly. Everything else is still.
//
// This is the template. `wave` fills in the @VALUES@ for each state and
// writes glow-<state>.glsl beside it. Edit the numbers in `wave`.
//   THRESHOLD  how bright something must be before it glows (higher = less)
//   STRENGTH   how much light the halo adds
//   SPREAD     how far the halo reaches, in pixels per step
//   TINT       the colour of the glow
//   LINE       how much golden light the dividers give
//   FRAME      how much golden light the window's edge gives
//   FLIES      how bright the fireflies are (0 = none)
//   ANIMATE    1 = they wander, 0 = still (set from macOS Reduce Motion)

const float THRESHOLD = @THRESHOLD@;
const float STRENGTH  = @STRENGTH@;
const float SPREAD    = @SPREAD@;
const vec3  WARM      = @TINT@;
const float LINE      = @LINE@;
const float FRAME     = @FRAME@;
const float FLIES     = @FLIES@;
const float ANIMATE   = @ANIMATE@;
// A real firefly's light is yellow-green; this one leans a little toward
// the gold so it belongs to the same forest.
const vec3  FIREFLY   = vec3(0.95, 0.93, 0.55);

float hash(float n) {
    return fract(sin(n * 127.1) * 43758.5453);
}

const vec3  GOLD   = vec3(0.92, 0.82, 0.56); // mistGold #EBD090
const vec3  LUMA   = vec3(0.2126, 0.7152, 0.0722);
const int   RADIUS = 4;   // glow samples per side
const int   HALO   = 9;   // divider light reaches this many pixels up and down

float lumAt(vec2 p) {
    return dot(texture(iChannel0, p).rgb, LUMA);
}

// 1.0 on a long, thin, horizontal bright line; 0.0 elsewhere.
float lineAt(vec2 uv, vec2 px) {
    float along = lumAt(uv);
    along = min(along, lumAt(uv + vec2(-12.0, 0.0) * px));
    along = min(along, lumAt(uv + vec2( 12.0, 0.0) * px));
    along = min(along, lumAt(uv + vec2(-24.0, 0.0) * px));
    along = min(along, lumAt(uv + vec2( 24.0, 0.0) * px));
    float across = max(lumAt(uv + vec2(0.0, 5.0) * px),
                       lumAt(uv + vec2(0.0, -5.0) * px));
    return smoothstep(0.16, 0.32, along) * (1.0 - smoothstep(0.10, 0.22, across));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec2 px = 1.0 / iResolution.xy;
    vec4 base = texture(iChannel0, uv);

    // 1. glow
    vec3 glow = vec3(0.0);
    float total = 0.0;
    for (int x = -RADIUS; x <= RADIUS; x++) {
        for (int y = -RADIUS; y <= RADIUS; y++) {
            float w = exp(-float(x * x + y * y) / 8.0);
            vec3 s = texture(iChannel0, uv + vec2(float(x), float(y)) * px * SPREAD).rgb;
            glow += s * smoothstep(THRESHOLD, 1.0, dot(s, LUMA)) * w;
            total += w;
        }
    }
    glow /= total;
    vec3 color = base.rgb + glow * WARM * STRENGTH;

    // 2. dividers: the line itself turns gold, and its light spreads softly
    float onLine = lineAt(uv, px);
    float halo = 0.0;
    for (int dy = -HALO; dy <= HALO; dy++) {
        float w = exp(-float(dy * dy) / 18.0);
        halo += lineAt(uv + vec2(0.0, float(dy)) * px, px) * w;
    }
    halo /= 7.5; // roughly the sum of the weights, so a full line gives ~1
    color = mix(color, GOLD * max(lumAt(uv) * 1.4, 0.75), onLine * LINE);
    color += GOLD * halo * 0.35 * LINE;

    // 3. the frame: a soft golden edge around the whole window, a little
    //    brighter along the top where the tabs sit, like the border in
    //    Woodi's picture. Light fading inward, never a hard box.
    vec2 fromEdge = min(fragCoord, iResolution.xy - fragCoord);
    float edge = exp(-min(fromEdge.x, fromEdge.y) / 36.0);
    float top = exp(-(iResolution.y - fragCoord.y) / 28.0);
    color += GOLD * (edge * 0.45 + top * 0.40) * FRAME;

    // 4. fireflies, for Lumi (Hotaru), who lights the ground of the web.
    //    Every light dot counts. They live mostly near the mushrooms and
    //    wander slowly; each one glows and fades over 4 to 9 seconds, like
    //    a real one breathing, never flashing. They dim where the words
    //    are, so they never sit on top of what someone is reading.
    //    Still when ANIMATE is 0 (Reduce Motion, or animation off): then
    //    they glow where they rest and don't jump with each keystroke.
    float t = ANIMATE > 0.5 ? iTime : 37.0;
    vec3 flies = vec3(0.0);
    for (int i = 0; i < 18; i++) {
        float fi = float(i);
        float h1 = hash(fi + 1.0), h2 = hash(fi + 11.0);
        float h3 = hash(fi + 23.0), h4 = hash(fi + 37.0);
        vec2 rest = h4 < 0.7 ? vec2(0.55 + 0.45 * h1, 0.04 + 0.50 * h2)
                             : vec2(h1, h2);
        vec2 drift = vec2(sin(t * (0.07 + 0.05 * h3) + fi * 1.7),
                          cos(t * (0.05 + 0.04 * h1) + fi * 2.3)) * vec2(0.040, 0.030)
                   + vec2(sin(t * (0.13 + 0.05 * h2) + fi),
                          cos(t * (0.11 + 0.03 * h4) + fi * 0.5)) * 0.012;
        vec2 p = (rest + drift) * iResolution.xy;
        float phase = fract(t / (4.0 + 5.0 * h3) + h2);
        float breath = smoothstep(0.0, 0.35, phase) * (1.0 - smoothstep(0.45, 0.85, phase));
        float d = length(fragCoord - p);
        flies += FIREFLY * (exp(-d * d / 18.0) + exp(-d / 18.0) * 0.30) * breath;
    }
    color += flies * FLIES * (1.0 - smoothstep(0.35, 0.70, lumAt(uv)));

    fragColor = vec4(color, base.a);
}
