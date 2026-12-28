#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 uBg;
    vec4 uFg;
    vec4 uAccent;
    vec4 uWarm;
    float uTime;
    float uAspect;
};

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

void main() {
    vec2 uv = qt_TexCoord0;
    float aspect = max(uAspect, 0.25);
    vec2 p = vec2((uv.x - 0.5) * aspect, 0.5 - uv.y);
    float px = max(fwidth(p.y), 4e-4);
    float t = uTime * 1.30;

    float nx = (uv.x - 0.5) * 2.0;
    float spanScale = mix(0.98, 1.56, clamp((aspect - 0.50) / 1.30, 0.0, 1.0));
    float wx = nx * spanScale;
    float dwxDx = (2.0 / aspect) * spanScale;

    // Hyperbolic radial coordinate u(wx) gives exact bilateral symmetry with C-infinity smoothness at x = 0.
    float u = sqrt(wx * wx + 0.052);
    float duDwx = wx / u;
    float envArch = exp(-wx * wx * 0.26);
    float dEnvDwx = -0.52 * wx * envArch;
    float paneCalmY = 1.0 - smoothstep(0.38, 0.495, abs(p.y));
    float coronaBreath = 0.88 + 0.16 * sin(uTime * 1.45);

    float phi = uTime * 1.08 + 0.48;
    vec2 sunDir = normalize(vec2(cos(phi) * 0.88, 0.52 + 0.44 * sin(phi * 0.75)));
    float sunFocusX = sin(phi) * 0.72 * spanScale;
    float lensPhi = -uTime * 0.84 + 2.18;
    float lensFocusX = sin(lensPhi) * 0.76 * spanScale;

    float fieldDist = length(vec2(nx * 0.50, p.y * 1.32));
    vec2 fieldDir = normalize(vec2(nx + 1e-4, p.y * 1.9));
    float globalSun = clamp(0.5 + 0.5 * dot(fieldDir, sunDir), 0.0, 1.0);
    float outerAtmo = exp(-fieldDist * 2.15 / coronaBreath) * (0.10 + 0.24 * globalSun) * paneCalmY;

    float bgLum = dot(uBg.rgb, vec3(0.299, 0.587, 0.114));
    float isLight = smoothstep(0.45, 0.65, bgLum);

    vec3 darkCol = uBg.rgb * mix(0.38, 0.50, outerAtmo);
    darkCol += mix(uAccent.rgb, uWarm.rgb, 0.38) * (outerAtmo * 0.30);

    vec3 lightCol = uBg.rgb * mix(0.997, 0.978, outerAtmo);
    lightCol = mix(lightCol, mix(uBg.rgb, uWarm.rgb, 0.74), clamp(outerAtmo * 0.72 * globalSun, 0.0, 0.25));
    lightCol = mix(lightCol, mix(uBg.rgb, uAccent.rgb, 0.68), clamp(outerAtmo * 0.62 * (1.0 - globalSun), 0.0, 0.20));

    // Delicate counter-sweeping gossamer harmonic caustic filament floating above the primary silk crests.
    float silkArcY = 0.240 + 0.082 * cos(u * 2.55 + t * 0.82) * envArch - 0.052 * cos(wx * 2.05 - t * 0.58);
    float dSilkDwx = -0.082 * 2.55 * duDwx * sin(u * 2.55 + t * 0.82) * envArch
        + 0.082 * cos(u * 2.55 + t * 0.82) * dEnvDwx
        + 0.052 * 2.05 * sin(wx * 2.05 - t * 0.58);
    float silkSlope = sqrt(1.0 + (dSilkDwx * dwxDx) * (dSilkDwx * dwxDx));
    float silkDist = abs(p.y - silkArcY) / silkSlope;
    float lensSweep = exp(-pow((wx - lensFocusX) / (0.66 * spanScale), 2.0));
    float gravSilk = exp(-silkDist * 32.0) * (0.18 + 0.82 * lensSweep) * paneCalmY;
    float lightGravLine = exp(-silkDist / max(px * 1.6, 0.0012)) * (0.20 + 0.80 * lensSweep) * paneCalmY;

    darkCol += mix(uAccent.rgb, mix(uWarm.rgb, uFg.rgb, 0.65), 0.58) * (gravSilk * 0.48);
    lightCol = mix(lightCol, mix(uFg.rgb, uAccent.rgb, 0.58), clamp(gravSilk * 0.22, 0.0, 0.25));
    lightCol = mix(lightCol, mix(uAccent.rgb, uFg.rgb, 0.20), clamp(lightGravLine * 0.78, 0.0, 0.84));

    // 8 painter's-order 3D-layered folded obsidian & liquid-light optical silk ribbons.
    for (int i = 0; i < 8; i++) {
        float fi = float(i);
        float depth = fi / 7.0;
        float persp = mix(0.72, 1.14, depth);
        float dirSign = (mod(fi, 2.0) < 0.5) ? 1.0 : -1.0;
        float yBase = mix(0.200, -0.190, depth) + 0.028 * sin(t * (0.66 + fi * 0.05) + fi * 0.92);

        float k1 = 2.30 + fi * 0.22;
        float k2 = 1.65 + mod(fi, 3.0) * 0.48;
        float ph1 = fi * 0.96 - t * (0.86 + depth * 0.30);
        float ph2 = fi * 1.28 + dirSign * t * (0.64 + depth * 0.20);
        float mod2 = 0.68 + 0.32 * cos(t * (0.48 + fi * 0.04) + fi * 0.72);

        float a1 = (0.080 + 0.032 * sin(depth * 3.14159)) * persp;
        float a2 = (0.045 + 0.018 * (1.0 - depth * 0.5)) * persp;
        float a3 = (0.076 * cos(depth * 2.65 + 0.25)) * persp;

        float w1 = cos(u * k1 + ph1);
        float dw1 = -k1 * duDwx * sin(u * k1 + ph1);
        float w2 = cos(wx * k2 + ph2) * mod2;
        float dw2 = -k2 * sin(wx * k2 + ph2) * mod2;
        float archPhase = u * 1.48 - dirSign * t * 0.52 + fi * 0.66;
        float w3 = cos(archPhase) * envArch;
        float dw3 = -1.48 * duDwx * sin(archPhase) * envArch + cos(archPhase) * dEnvDwx;

        float yTop = yBase + a1 * w1 + a2 * w2 + a3 * w3;
        float dyTopDwx = a1 * dw1 + a2 * dw2 + a3 * dw3;

        float twistPh = u * (1.85 + fi * 0.16) - t * 0.78 + fi * 1.12;
        float twist = 0.50 + 0.50 * cos(twistPh);
        float dTwistDwx = -0.50 * (1.85 + fi * 0.16) * duDwx * sin(twistPh);
        float thickScale = mix(0.074, 0.138, depth);
        float ribThick = thickScale * (0.50 + 0.64 * twist);
        float dThickDwx = thickScale * 0.64 * dTwistDwx;

        float yBot = yTop - ribThick;
        float dyTopDx = dyTopDwx * dwxDx;
        float dyBotDx = (dyTopDwx - dThickDwx) * dwxDx;
        float slopeTop = sqrt(1.0 + dyTopDx * dyTopDx);
        float slopeBot = sqrt(1.0 + dyBotDx * dyBotDx);

        float sdTop = (p.y - yTop) / slopeTop;
        float sdBot = (yBot - p.y) / slopeBot;
        float ribSd = max(sdTop, sdBot);
        float aboveDist = max(sdTop, 0.0);
        float belowTop = max(-sdTop, 0.0);
        float underBot = max(sdBot, 0.0);

        vec2 crestN = vec2(-dyTopDx, 1.0) / slopeTop;
        float focusGlint = exp(-pow((wx - sunFocusX) / (0.60 * spanScale), 2.0));
        float counterGlint = exp(-pow((wx - lensFocusX) / (0.70 * spanScale), 2.0));
        float sweepX = sin(t * (0.74 + fi * 0.06) + fi * 1.32) * 0.84 * spanScale;
        float crestWave = 0.5 + 0.5 * cos(wx * (2.55 + fi * 0.16) - dirSign * t * 1.42 + fi * 1.05);
        float travelSpec = exp(-pow((wx - sweepX) / (0.30 * spanScale), 2.0)) * (0.52 + 0.48 * crestWave) + 0.30 * pow(crestWave, 5.0);
        float normalLit = clamp(0.35 + 0.65 * dot(crestN, sunDir), 0.0, 1.0);
        float sunAlign = clamp(0.26 + 0.38 * normalLit + 0.42 * focusGlint + 0.34 * travelSpec, 0.0, 1.0);
        float crescent = pow(sunAlign, 2.0);
        float diamond = clamp(pow(clamp(0.24 + 0.76 * max(focusGlint, travelSpec * 0.92) * (0.45 + 0.55 * normalLit), 0.0, 1.0), 3.4) + travelSpec * 0.36, 0.0, 1.0);

        float ribMask = 1.0 - smoothstep(-px * 0.88, px * 0.88, ribSd);
        float ribSpan = clamp((yTop - p.y) / max(ribThick, 1e-3), 0.0, 1.0);
        float foldDome = clamp(4.0 * ribSpan * (1.0 - ribSpan), 0.0, 1.0);
        float rimGraze = exp(-belowTop / max(ribThick * 0.24, 0.007));

        // Optical coronal silk veils rising cleanly above each sunlit crest.
        float silkCurtain = (0.52 + 0.48 * sin(u * (5.2 + fi * 0.4) - aboveDist * 18.0 - t * 1.25 + fi))
            * (0.56 + 0.44 * sin(aboveDist * 24.0 - uTime * 2.15 + fi * 1.2));
        float coronaReach = mix(22.0, 13.0, depth) / coronaBreath;
        float aboveMask = smoothstep(-px, px * 1.5, sdTop);
        float coronaVeil = exp(-aboveDist * coronaReach) * (0.14 + 0.72 * crescent + 0.38 * diamond) * silkCurtain * aboveMask * paneCalmY;
        float coreCrest = exp(-aboveDist * 76.0) * (0.16 + 0.72 * crescent + 0.84 * diamond) * aboveMask;
        float ridgeLine = exp(-abs(sdTop) / (px * mix(1.28, 1.62, depth))) * (0.28 + 0.72 * crescent + 0.24 * counterGlint + 0.40 * travelSpec);
        float botEdgeLine = exp(-abs(sdBot) / (px * 1.25)) * (0.14 + 0.38 * counterGlint + 0.24 * crescent);
        float underShadow = exp(-underBot * 42.0) * smoothstep(-px, px * 2.0, sdBot);

        float disp = px * 1.40 * (0.25 + 0.75 * diamond) * mix(0.55, 1.0, depth);
        float fringeR = exp(-max(sdTop - disp, 0.0) * 84.0) * crescent;
        float fringeB = exp(-max(sdTop + disp, 0.0) * 84.0) * crescent;
        float chroma = (fringeR - fringeB) * (0.35 + 0.65 * diamond);

        darkCol *= 1.0 - underShadow * mix(0.18, 0.42, depth);
        vec3 darkBody = uBg.rgb * mix(0.34, 0.20, sqrt(foldDome));
        darkBody += mix(uAccent.rgb, uWarm.rgb, 0.44 + 0.30 * focusGlint) * (rimGraze * (0.03 + 0.17 * crescent) * mix(0.50, 1.0, depth));
        darkCol = mix(darkCol, darkBody, ribMask * mix(0.84, 0.99, depth));
        darkCol += mix(uAccent.rgb, uWarm.rgb, 0.40 + 0.36 * crescent) * (coronaVeil * mix(0.38, 0.80, depth));
        darkCol += vec3(chroma, 0.0, -chroma) * 0.22;
        darkCol = mix(darkCol, mix(uWarm.rgb, uFg.rgb, 0.76 + 0.22 * diamond), clamp(coreCrest * mix(0.46, 0.90, depth), 0.0, 0.97));
        darkCol += mix(uAccent.rgb, mix(uWarm.rgb, uFg.rgb, 0.72), 0.50 + 0.46 * crescent) * (ridgeLine * mix(0.32, 0.60, depth));
        darkCol += mix(uAccent.rgb, uWarm.rgb, 0.35) * (botEdgeLine * mix(0.08, 0.20, depth));

        // Unified Light Mode: 5 airy ochre/cobalt & drafted-cobalt back sheets + 3 crisp sumi-ink hero strata.
        bool isHero = (i >= 5);
        float heroStep = clamp((fi - 4.0) / 3.0, 0.0, 1.0);
        lightCol = mix(lightCol, mix(uBg.rgb, uWarm.rgb, 0.74), clamp(coronaVeil * 0.58 * sunAlign, 0.0, 0.44));
        lightCol = mix(lightCol, mix(uBg.rgb, uAccent.rgb, 0.68), clamp(coronaVeil * 0.42 * (1.0 - 0.55 * crescent), 0.0, 0.28));
        lightCol = mix(lightCol, mix(uAccent.rgb, uWarm.rgb, 0.32 + 0.64 * crescent), clamp(coreCrest * (isHero ? 0.82 : 0.38), 0.0, 0.86));

        vec3 warmWash = mix(uBg.rgb, uWarm.rgb, 0.74);
        vec3 coolWash = mix(uBg.rgb, uAccent.rgb, 0.68);
        vec3 sheetWash = mix(coolWash, warmWash, clamp(0.25 + 0.75 * focusGlint, 0.0, 1.0));
        vec3 airySheet = mix(uBg.rgb * 0.992, sheetWash, (0.15 + 0.17 * depth) * (0.65 + 0.35 * (1.0 - ribSpan)));

        vec3 sumiBase = mix(uFg.rgb, uBg.rgb, mix(0.18, 0.06, heroStep));
        vec3 sumiFold = sumiBase * mix(1.12, 0.90, foldDome);
        sumiFold += mix(uAccent.rgb, uWarm.rgb, 0.45 + 0.45 * crescent) * (rimGraze * (0.04 + 0.22 * crescent));

        lightCol *= 1.0 - underShadow * (isHero ? 0.10 : 0.03);
        lightCol = mix(lightCol, isHero ? sumiFold : airySheet, ribMask * (isHero ? 1.0 : (0.58 + 0.24 * depth)));

        float cobaltTop = exp(-abs(sdTop) / max(px * 1.55, 0.0011));
        float cobaltBot = exp(-abs(sdBot) / max(px * 1.45, 0.0010));
        vec3 cobaltInk = mix(uAccent.rgb, uFg.rgb, 0.20);
        vec3 rimGlint = mix(uAccent.rgb, mix(uWarm.rgb, mix(uBg.rgb, vec3(1.0), 0.78), 0.46 + 0.50 * diamond), clamp(0.22 + 0.78 * crescent, 0.0, 1.0));
        if (!isHero) {
            lightCol = mix(lightCol, cobaltInk, clamp(cobaltTop * (0.64 + 0.20 * depth), 0.0, 0.84));
            lightCol = mix(lightCol, cobaltInk, clamp(cobaltBot * 0.28, 0.0, 0.34));
            lightCol = mix(lightCol, rimGlint, clamp(ridgeLine * 0.32 * crescent, 0.0, 0.42));
        } else {
            lightCol = mix(lightCol, cobaltInk, clamp(cobaltBot * (0.45 + 0.30 * counterGlint), 0.0, 0.76));
            lightCol = mix(lightCol, rimGlint, clamp(ridgeLine * (0.44 + 0.52 * crescent), 0.0, 0.95));
        }
    }

    vec3 col = mix(darkCol, lightCol, isLight);
    float vig = smoothstep(1.36, 0.20, length(p * vec2(0.82, 1.06)));
    col = mix(mix(uBg.rgb * 0.26, uBg.rgb * 0.956, isLight), col, mix(0.54, 1.0, vig));
    col = clamp(col + (hash21(gl_FragCoord.xy + fract(uTime) * 47.0) - 0.5) * (1.5 / 255.0), 0.0, 1.0);
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
