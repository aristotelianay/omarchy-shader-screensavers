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
    float t = uTime * 0.55;

    float radius = min(0.32, aspect * 0.34);
    float d = length(p);
    float px = max(fwidth(d), 4e-4);
    float sd = d - radius;
    float outsideDist = max(sd, 0.0);

    float orbitAngle = uTime * 0.58;
    float phi = orbitAngle + 0.68;
    vec2 sunDir = vec2(cos(phi), sin(phi));
    vec2 orthoDir = vec2(-sunDir.y, sunDir.x);
    vec2 nDir = p / max(d, 1e-5);
    float cosA = dot(nDir, sunDir);
    float sinA = dot(nDir, orthoDir);

    float sunAlign = clamp(0.5 + 0.5 * cosA, 0.0, 1.0);
    float crescent = pow(sunAlign, 2.2);
    float diamond = pow(sunAlign, 11.0);

    float paneR = length(vec2(p.x / (aspect * 0.5), p.y / 0.5));
    float paneCalm = 1.0 - smoothstep(0.62, 0.98, paneR);
    float coronaBreath = 0.88 + 0.16 * sin(uTime * 0.90);

    // Branch-cut-free polar harmonics for 4 coronal silk veils with solar-wind waves.
    float bend = outsideDist * 1.65 * sinA;
    float cb = cos(bend);
    float sb = sin(bend);
    vec2 h1 = vec2(cosA * cb - sinA * sb, sinA * cb + cosA * sb);
    vec2 hn = h1;
    float silk = 0.0;
    float amp = 0.46;
    for (int i = 0; i < 4; i++) {
        float fi = float(i);
        hn = vec2(hn.x * h1.x - hn.y * h1.y, hn.x * h1.y + hn.y * h1.x);
        float drift = t * (0.48 + fi * 0.18) * (mod(fi, 2.0) < 0.5 ? 1.0 : -1.0) + fi * 1.15;
        float wave = hn.x * cos(drift) - hn.y * sin(drift);
        float wind = 0.5 + 0.5 * sin(outsideDist * 16.0 - uTime * 1.45 + fi * 1.2);
        silk += amp * (0.5 + 0.5 * wave) * (0.48 + 0.52 * wind) * exp(-outsideDist * (5.4 + fi * 2.4) / coronaBreath);
        amp *= 0.62;
    }
    silk *= (0.36 + 0.64 * sunAlign) * paneCalm;

    float lensPhi = -orbitAngle * 0.72 + 2.40;
    vec2 lensDir = vec2(cos(lensPhi), sin(lensPhi));
    float lensAlign = clamp(0.5 + 0.5 * dot(nDir, lensDir), 0.0, 1.0);
    float lensDist = abs(length(p - lensDir * (radius * 0.14)) - radius * (1.16 + 0.06 * coronaBreath));
    float gravArc = exp(-lensDist * 30.0) * pow(lensAlign, 3.0) * smoothstep(0.0, radius * 0.06, outsideDist) * paneCalm;

    float coreLimb = exp(-outsideDist * 75.0) * (0.14 + 0.72 * crescent + 0.78 * diamond);
    float coronaGlow = exp(-outsideDist * 16.5 / coronaBreath) * (0.10 + 0.70 * crescent + 0.32 * diamond) * paneCalm;
    float outerAtmo = exp(-outsideDist * 5.4 / coronaBreath) * (0.07 + 0.26 * sunAlign) * paneCalm;
    float limbLine = exp(-abs(sd) / (px * 1.45)) * (0.26 + 0.74 * crescent);

    float disp = px * 1.35 * (0.25 + 0.75 * diamond);
    float fringeR = exp(-max(sd - disp, 0.0) * 82.0) * crescent;
    float fringeB = exp(-max(sd + disp, 0.0) * 82.0) * crescent;
    float chroma = (fringeR - fringeB) * (0.35 + 0.65 * diamond);

    float discMask = 1.0 - smoothstep(-px * 0.85, px * 0.85, sd);
    float rimGraze = smoothstep(radius * 0.84, radius, d);
    float dome = sqrt(max(0.0, 1.0 - clamp(d / max(radius, 1e-4), 0.0, 1.0) * clamp(d / max(radius, 1e-4), 0.0, 1.0)));

    float bgLum = dot(uBg.rgb, vec3(0.299, 0.587, 0.114));
    float isLight = smoothstep(0.45, 0.65, bgLum);

    vec3 darkSky = uBg.rgb * mix(0.38, 0.50, outerAtmo);
    darkSky += mix(uAccent.rgb, uWarm.rgb, 0.38) * (outerAtmo * 0.30 + silk * 0.38);
    darkSky += mix(uAccent.rgb, uWarm.rgb, 0.52 + 0.28 * crescent) * (coronaGlow * 0.80);
    darkSky += mix(uAccent.rgb, mix(uWarm.rgb, uFg.rgb, 0.65), 0.58) * (gravArc * 0.46);
    darkSky += vec3(chroma, 0.0, -chroma) * 0.22;
    darkSky = mix(darkSky, mix(uWarm.rgb, uFg.rgb, 0.76 + 0.22 * diamond), clamp(coreLimb * 0.90, 0.0, 0.97));
    vec3 darkDisc = uBg.rgb * mix(0.33, 0.22, dome);
    darkDisc += mix(uAccent.rgb, uWarm.rgb, 0.45) * (rimGraze * (0.025 + 0.15 * crescent));
    vec3 darkCol = mix(darkSky, darkDisc, discMask);
    darkCol += mix(uAccent.rgb, uFg.rgb, 0.55 + 0.42 * crescent) * (limbLine * 0.50);

    vec3 lightSky = uBg.rgb * mix(0.997, 0.978, outerAtmo);
    lightSky = mix(lightSky, mix(uBg.rgb, uWarm.rgb, 0.74), clamp((coronaGlow * 0.64 + silk * 0.34) * (0.24 + 0.76 * sunAlign), 0.0, 0.62));
    lightSky = mix(lightSky, mix(uBg.rgb, uAccent.rgb, 0.68), clamp((outerAtmo * 0.30 + silk * 0.34) * (0.35 + 0.65 * (1.0 - 0.5 * crescent)), 0.0, 0.34));
    lightSky = mix(lightSky, mix(uAccent.rgb, uWarm.rgb, 0.32 + 0.64 * crescent), clamp(coreLimb * 0.84, 0.0, 0.90));
    float lightOrbitArc = exp(-lensDist / max(px * 1.6, 0.0012)) * pow(lensAlign, 2.2) * smoothstep(0.0, radius * 0.05, outsideDist) * paneCalm;
    lightSky = mix(lightSky, mix(uFg.rgb, uAccent.rgb, 0.58), clamp(gravArc * 0.24, 0.0, 0.28));
    lightSky = mix(lightSky, mix(uAccent.rgb, uFg.rgb, 0.20), clamp(lightOrbitArc * 0.78, 0.0, 0.84));
    vec3 sumiDisc = mix(uFg.rgb, uBg.rgb, 0.06);
    vec3 lightDisc = sumiDisc * mix(1.12, 0.90, dome);
    lightDisc += mix(uAccent.rgb, uWarm.rgb, 0.45 + 0.45 * crescent) * (rimGraze * (0.04 + 0.22 * crescent));
    vec3 lightCol = mix(lightSky, lightDisc, discMask);
    vec3 rimGlint = mix(uAccent.rgb, mix(uWarm.rgb, mix(uBg.rgb, vec3(1.0), 0.78), 0.46 + 0.50 * diamond), clamp(0.22 + 0.78 * crescent, 0.0, 1.0));
    lightCol = mix(lightCol, rimGlint, clamp(limbLine * (0.44 + 0.52 * crescent), 0.0, 0.95));

    vec3 col = mix(darkCol, lightCol, isLight);
    float vig = smoothstep(1.36, 0.20, length(p * vec2(0.82, 1.06)));
    col = mix(mix(uBg.rgb * 0.26, uBg.rgb * 0.956, isLight), col, mix(0.54, 1.0, vig));
    col = clamp(col + (hash21(gl_FragCoord.xy + fract(uTime) * 47.0) - 0.5) * (1.5 / 255.0), 0.0, 1.0);
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
