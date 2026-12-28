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

vec3 turrellMonolith(vec2 q, float wScale, float t) {
    vec2 s = vec2(q.x / wScale, q.y);
    float drift = sin(t * 0.78) * 0.46;
    float ang = 0.28 + 0.24 * sin(t * 0.52);
    float ca = cos(ang);
    float sa = sin(ang);
    vec2 r = mat2(ca, -sa, sa, ca) * (s - vec2(drift, 0.045 * sin(t * 0.62)));

    float curtain = 0.0;
    float freq = 2.4;
    float amp = 0.45;
    for (int i = 0; i < 4; i++) {
        float fi = float(i);
        curtain += amp * sin(r.x * freq * 2.1 + r.y * (1.3 + fi * 0.38) - t * (0.85 + fi * 0.16));
        freq *= 1.38;
        amp *= 0.58;
    }

    float halfW = 0.145 + 0.045 * sin(t * 0.85);
    vec2 boxD = abs(r) - vec2(halfW, 0.34);
    float sdBox = length(max(boxD, 0.0)) + min(max(boxD.x, boxD.y), 0.0);

    float waveMod = 0.72 + 0.28 * smoothstep(-0.65, 0.65, curtain);
    float slabBody = smoothstep(0.024, -0.020, sdBox) * (0.78 + 0.22 * waveMod);
    float slabHalo = exp(-max(sdBox, 0.0) * 4.6) * 0.58 * waveMod;
    float slab = clamp(slabBody + slabHalo, 0.0, 1.35);

    float edgeDist = abs(r.x + halfW * 0.70) + max(abs(r.y) - 0.32, 0.0);
    float slit = exp(-edgeDist * 20.0) * smoothstep(0.10, -0.02, sdBox);

    vec2 arcCenter = vec2(-sin(t * 0.68 + 1.1) * 0.44, 0.22 * cos(t * 0.56));
    float arcR = length((s - arcCenter) * vec2(0.88, 1.12));
    float arcBand = exp(-abs(arcR - 0.32) * 8.5) * smoothstep(-0.36, 0.26, s.y - arcCenter.y + 0.14);
    float ember = clamp(arcBand * (0.76 + 0.24 * waveMod) + exp(-arcR * 3.4) * 0.28, 0.0, 1.25);

    return vec3(slab, ember, slit);
}

void main() {
    vec2 uv = qt_TexCoord0;
    float aspect = max(uAspect, 0.25);
    vec2 p = vec2((uv.x - 0.5) * aspect, 0.5 - uv.y);
    float t = uTime * 0.58;

    // Scales cleanly to ~35 ribs on 16:10 fullscreen and ~16 ribs on a triptych pane.
    float fluteCount = floor(18.0 * aspect + 6.5);
    float fluteIdx = floor(uv.x * fluteCount);
    float fx = fract(uv.x * fluteCount) - 0.5;

    float ribSeed = hash21(vec2(fluteIdx, 7.3)) - 0.5;
    float sinFx = sin(fx * 3.14159265);
    float cylZ = sqrt(max(0.0, 1.0 - fx * fx * 3.4));
    float refractX = sinFx * 0.068 + ribSeed * 0.0040;
    float refractY = (1.0 - cylZ) * p.y * 0.036 + sinFx * 0.014 * sin(p.y * 5.0 - t * 1.65 + fluteIdx * 0.55);

    vec2 pRef = p + vec2(refractX, refractY);
    vec2 disp = vec2(sinFx * 0.0125, sinFx * 0.0030);
    float wScale = clamp(aspect * 0.72, 0.42, 1.15);

    vec3 mR = turrellMonolith(pRef + disp, wScale, t);
    vec3 mG = turrellMonolith(pRef, wScale, t);
    vec3 mB = turrellMonolith(pRef - disp, wScale, t);

    float slabDisp = mR.x - mB.x;
    float localLit = clamp(mG.x * 0.72 + mG.y * 0.58 + mG.z * 0.85, 0.0, 1.0);

    float ribBevel = pow(clamp(abs(fx * 2.0), 0.0, 1.0), 10.0);
    float ribGroove = pow(clamp(abs(fx * 2.0), 0.0, 1.0), 22.0);
    float cylSheen = pow(max(0.0, cos((fx - 0.14 * sin(t * 0.78)) * 3.14159265)), 14.0);

    float bgLum = dot(uBg.rgb, vec3(0.299, 0.587, 0.114));
    float isLight = smoothstep(0.45, 0.65, bgLum);

    vec3 darkCol = uBg.rgb * (0.36 + 0.12 * cylZ);
    darkCol += uAccent.rgb * (mG.x * 0.70) + uWarm.rgb * (mG.y * 0.62);
    darkCol += vec3(mR.x * uWarm.r, mG.x * uAccent.g, mB.x * uFg.b) * 0.20;
    darkCol = mix(darkCol, uFg.rgb, clamp(mG.z * 0.78 + cylSheen * localLit * 0.24, 0.0, 0.90));
    darkCol += mix(uAccent.rgb, uFg.rgb, 0.68) * (ribBevel * (0.045 + 0.66 * localLit));
    darkCol *= 1.0 - ribGroove * 0.34;

    float fluteTilt = clamp(0.5 - fx, 0.0, 1.0);
    vec3 coolStone = mix(uBg.rgb * 0.942, mix(uFg.rgb, uAccent.rgb, 0.36), 0.105);
    vec3 lightCol = mix(coolStone, min(uBg.rgb * 1.004, vec3(1.0)), 0.36 * cylZ + 0.64 * pow(fluteTilt, 1.30));
    vec3 slateMonolith = mix(uFg.rgb, uAccent.rgb, 0.55);
    float lightSlab = clamp(pow(clamp(mG.x * 0.84, 0.0, 1.0), 1.22) * 0.92, 0.0, 0.88);
    float lightAmber = clamp(pow(clamp(mG.y * 0.82, 0.0, 1.0), 1.15) * 0.78, 0.0, 0.76);
    lightCol = mix(lightCol, slateMonolith, lightSlab);
    lightCol = mix(lightCol, mix(uWarm.rgb, uBg.rgb, 0.10), lightAmber);
    lightCol += vec3(slabDisp * 0.10, slabDisp * 0.03, -slabDisp * 0.10);
    lightCol = mix(lightCol, min(mix(uBg.rgb, vec3(1.0), 0.80), vec3(1.0)), clamp(mG.z * 0.66, 0.0, 0.74));
    float leftEdge = exp(-pow((fx + 0.41) * 18.0, 2.0));
    lightCol = mix(lightCol, vec3(1.0), clamp(leftEdge * (0.46 + 0.36 * localLit) + cylSheen * localLit * 0.22, 0.0, 0.86));
    float flutePx = max(fwidth(uv.x * fluteCount), 0.015);
    float grooveLine = 1.0 - smoothstep(0.0, flutePx * 1.35, 0.5 - abs(fx));
    lightCol = mix(lightCol, uFg.rgb, mix(0.21, 0.28, localLit) * max(grooveLine, ribGroove));

    vec3 col = mix(darkCol, lightCol, isLight);

    float vig = smoothstep(1.36, 0.20, length(p * vec2(0.82, 1.06)));
    vec3 vigFloor = mix(uBg.rgb * 0.26, uBg.rgb * 0.945, isLight);
    col = mix(vigFloor, col, mix(0.52, 1.0, vig));

    float grain = (hash21(gl_FragCoord.xy + fract(uTime) * 43.0) - 0.5) * (1.5 / 255.0);
    col = clamp(col + grain, 0.0, 1.0);

    fragColor = vec4(col, 1.0) * qt_Opacity;
}
