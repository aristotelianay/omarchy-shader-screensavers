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
    return fract((p.x + dot(p, p + 45.32)) * (p.y + dot(p, p + 45.32)));
}

float segDist(vec2 p, vec2 a, vec2 b) {
    vec2 pa = p - a, ba = b - a;
    return length(pa - ba * clamp(dot(pa, ba) / max(dot(ba, ba), 1e-7), 0.0, 1.0));
}

float sdRhombus(vec2 p, vec2 b) {
    p = abs(p);
    vec2 qb = b - 2.0 * p;
    float h = clamp((qb.x * b.x - qb.y * b.y) / max(dot(b, b), 1e-6), -1.0, 1.0);
    return length(p - 0.5 * b * vec2(1.0 - h, 1.0 + h)) * sign(p.x * b.y + p.y * b.x - b.x * b.y);
}

vec2 projVert(vec3 vLocal, mat3 l2w, float camZ, float yBob) {
    vec3 w = l2w * vLocal + vec3(0.0, yBob, 0.0);
    return w.xy * (camZ / max(camZ - w.z, 0.25));
}

vec3 octSign(int idx) {
    float fi = float(idx);
    return vec3(mod(fi, 2.0) < 0.5 ? 1.0 : -1.0, mod(floor(fi * 0.5), 2.0) < 0.5 ? 1.0 : -1.0, fi < 4.0 ? 1.0 : -1.0);
}

void main() {
    vec2 uv = qt_TexCoord0;
    float aspect = max(uAspect, 0.25);
    vec2 p = vec2((uv.x - 0.5) * aspect, 0.5 - uv.y);
    float px = max(fwidth(p.y), 4e-4), t = uTime * 1.10;

    // Elongated diamond octahedron (width ~ 0.56 * height), scaled for 16:9 solo and 3-up triptych.
    float hScale = min(0.34, aspect * 0.46), wScale = hScale * 0.60;
    float yBob = 0.018 * sin(uTime * 1.15);
    vec2 pLocal2 = vec2(p.x, p.y - yBob);

    // Continuous 3D axial rotation paired with gentle precession tilt and subtle roll.
    float yaw = uTime * 0.76, pitch = 0.24 * sin(uTime * 0.54), roll = 0.07 * cos(uTime * 0.42);
    float cy = cos(yaw), sy = sin(yaw), cx = cos(pitch), sx = sin(pitch), cz = cos(roll), sz = sin(roll);
    mat3 rotY = mat3(vec3(cy, 0.0, -sy), vec3(0.0, 1.0, 0.0), vec3(sy, 0.0, cy));
    mat3 rotX = mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cx, sx), vec3(0.0, -sx, cx));
    mat3 localToWorld = mat3(vec3(cz, sz, 0.0), vec3(-sz, cz, 0.0), vec3(0.0, 0.0, 1.0)) * rotX * rotY;
    mat3 worldToLocal = transpose(localToWorld);

    float camZ = 2.25;
    vec3 rdU = vec3(p.x, p.y, -camZ);
    vec3 ro = worldToLocal * vec3(0.0, -yBob, camZ);
    vec3 rdUL = worldToLocal * rdU;
    vec3 camRightL = worldToLocal[0], camUpL = worldToLocal[1];

    vec3 invAxis = vec3(1.0 / wScale, 1.0 / hScale, 1.0 / wScale);
    float planeDist = inversesqrt(dot(invAxis, invAxis));

    // Exact analytical 3D ray-polyhedron slab intersection against all 8 octahedron planes.
    float uNear = -1e5, uFar = 1e5;
    vec3 hitNLocal = vec3(0.0, 0.0, 1.0), hitSigns = vec3(1.0);
    float hitDenomU = -1.0;
    for (int i = 0; i < 8; i++) {
        vec3 sgn = octSign(i);
        vec3 nL = sgn * invAxis * planeDist;
        float denomU = dot(rdUL, nL);
        float uPlane = (planeDist - dot(ro, nL)) / (abs(denomU) > 1e-6 ? denomU : (denomU >= 0.0 ? 1e-6 : -1e-6));
        if (denomU < 0.0 && uPlane > uNear) {
            uNear = uPlane;
            hitNLocal = nL;
            hitSigns = sgn;
            hitDenomU = denomU;
        } else if (denomU >= 0.0) {
            uFar = min(uFar, uPlane);
        }
    }

    bool hitCrystal = (uNear < uFar) && (uFar > 0.0);
    vec3 hitPosL = ro + rdUL * uNear, hitPosW = localToWorld * hitPosL + vec3(0.0, yBob, 0.0);
    vec3 N = normalize(localToWorld * hitNLocal), V = -normalize(rdU);

    // Exact 2D screen-space distance to the projected 3D crystal hull for corona & anti-aliased rim.
    vec2 vTop = projVert(vec3(0.0, hScale, 0.0), localToWorld, camZ, yBob);
    vec2 vBot = projVert(vec3(0.0, -hScale, 0.0), localToWorld, camZ, yBob);
    float hullOutside = 1e5;
    for (int i = 0; i < 4; i++) {
        float a0 = float(i) * 1.5707963, a1 = a0 + 1.5707963;
        vec2 eq0 = projVert(vec3(cos(a0) * wScale, 0.0, sin(a0) * wScale), localToWorld, camZ, yBob);
        vec2 eq1 = projVert(vec3(cos(a1) * wScale, 0.0, sin(a1) * wScale), localToWorld, camZ, yBob);
        hullOutside = min(hullOutside, min(segDist(p, vTop, eq0), min(segDist(p, vBot, eq0), segDist(p, eq0, eq1))));
    }

    // Exact screen-projected 3D facet-to-facet ridge distance from adjacent plane margins.
    float ridgePx = 1e5, secondRidgePx = 1e5, silInnerPx = 1e5;
    vec3 ridgeNeighborN = hitNLocal;
    vec2 duDp = -uNear * vec2(dot(camRightL, hitNLocal), dot(camUpL, hitNLocal)) / min(hitDenomU, -1e-5);
    if (hitCrystal) {
        for (int i = 0; i < 8; i++) {
            vec3 sgn = octSign(i);
            if (abs(dot(hitSigns, sgn) - 1.0) < 0.1) {
                vec3 n2 = sgn * invAxis * planeDist;
                float margin = max(planeDist - dot(hitPosL, n2), 0.0);
                float d2U = dot(rdUL, n2);
                vec2 dmDp = -(duDp * d2U + uNear * vec2(dot(camRightL, n2), dot(camUpL, n2)));
                float edgeDist = margin / max(length(dmDp), 1e-4);
                if (d2U < 0.0 && edgeDist < ridgePx) {
                    secondRidgePx = ridgePx;
                    ridgePx = edgeDist;
                    ridgeNeighborN = n2;
                } else if (d2U < 0.0) {
                    secondRidgePx = min(secondRidgePx, edgeDist);
                } else {
                    silInnerPx = min(silInnerPx, edgeDist);
                }
            }
        }
    }

    float sd = hitCrystal ? -silInnerPx : hullOutside, outsideDist = max(sd, 0.0);
    float crystalMask = 1.0 - smoothstep(-px * 0.88, px * 0.88, sd);

    // Counter-orbiting key light & secondary rim fill for sweeping facet reflections.
    float phi = -uTime * 0.85 + 0.72, lensPhi = uTime * 0.62 + 2.35;
    vec2 sunDir2 = vec2(cos(phi), sin(phi)), orthoDir2 = vec2(-sunDir2.y, sunDir2.x);
    vec2 lensDir2 = vec2(cos(lensPhi), sin(lensPhi));
    vec3 L = normalize(vec3(sunDir2.x * 1.65, sunDir2.y * 1.25 + 0.22 * sin(uTime * 0.62), 1.55) - hitPosW);
    vec3 L2 = normalize(vec3(lensDir2 * 1.45, 0.95));
    vec3 H = normalize(L + V), H2 = normalize(L2 + V);

    vec2 pNorm = pLocal2 / max(vec2(wScale, hScale), vec2(1e-4));
    vec2 nDir = pNorm / max(length(pNorm), 1e-5);
    float cosA = dot(nDir, sunDir2), sinA = dot(nDir, orthoDir2);
    float sunAlign = clamp(0.5 + 0.5 * cosA, 0.0, 1.0);
    float crescent = pow(sunAlign, 2.2), diamond = pow(sunAlign, 10.0);

    float paneCalm = 1.0 - smoothstep(0.62, 0.98, length(vec2(p.x / (aspect * 0.5), p.y / 0.5)));
    float coronaBreath = 0.88 + 0.16 * sin(uTime * 1.15);

    // Exact ECLIPSE 4-harmonic polar coronal silk veils radiating around the rotating 3D diamond.
    float bend = outsideDist * 1.65 * sinA;
    float cb = cos(bend), sb = sin(bend);
    vec2 h1 = vec2(cosA * cb - sinA * sb, sinA * cb + cosA * sb);
    vec2 hn = h1;
    float silk = 0.0, amp = 0.46;
    for (int i = 0; i < 4; i++) {
        float fi = float(i);
        hn = vec2(hn.x * h1.x - hn.y * h1.y, hn.x * h1.y + hn.y * h1.x);
        float drift = t * (0.48 + fi * 0.18) * (mod(fi, 2.0) < 0.5 ? 1.0 : -1.0) + fi * 1.15;
        float wave = hn.x * cos(drift) - hn.y * sin(drift);
        float wind = 0.5 + 0.5 * sin(outsideDist * 16.0 - uTime * 1.65 + fi * 1.2);
        silk += amp * (0.5 + 0.5 * wave) * (0.48 + 0.52 * wind) * exp(-outsideDist * (5.4 + fi * 2.4) / coronaBreath);
        amp *= 0.62;
    }
    silk *= (0.36 + 0.64 * sunAlign) * paneCalm;

    // Counter-rotating drafted geometric diamond refraction echo (gravPrism).
    float echoAng = -0.18 * sin(uTime * 0.68) - roll * 0.8;
    float ce = cos(echoAng), se = sin(echoAng);
    vec2 pEcho = mat2(ce, -se, se, ce) * (pLocal2 - lensDir2 * (wScale * 0.14));
    vec2 echoAxes = vec2(wScale * (1.20 + 0.12 * abs(cos(yaw))), hScale * (1.16 + 0.05 * coronaBreath));
    float echoSd = abs(sdRhombus(pEcho, echoAxes));
    float lensAlign = clamp(0.5 + 0.5 * dot(nDir, lensDir2), 0.0, 1.0);
    float gravPrism = exp(-echoSd * 32.0) * (0.20 + 0.80 * pow(lensAlign, 2.2)) * smoothstep(0.0, wScale * 0.10, outsideDist) * paneCalm;

    float coreLimb = exp(-outsideDist * 76.0) * (0.16 + 0.72 * crescent + 0.78 * diamond);
    float coronaGlow = exp(-outsideDist * 16.5 / coronaBreath) * (0.12 + 0.70 * crescent + 0.32 * diamond) * paneCalm;
    float outerAtmo = exp(-outsideDist * 5.4 / coronaBreath) * (0.08 + 0.26 * sunAlign) * paneCalm, limbLine = exp(-abs(sd) / (px * 1.48)) * (0.28 + 0.74 * crescent);

    float disp = px * 1.40 * (0.25 + 0.75 * diamond);
    float chroma = (exp(-max(sd - disp, 0.0) * 82.0) - exp(-max(sd + disp, 0.0) * 82.0)) * crescent * (0.35 + 0.65 * diamond);

    // Mirror-polished obsidian facet shading + studio reflection bands + molten-gold ridge lines.
    vec3 R = reflect(-V, N);
    float ndl = max(dot(N, L), 0.0), ndl2 = max(dot(N, L2), 0.0);
    float fresnel = pow(1.0 - clamp(dot(N, V), 0.0, 1.0), 3.0);
    float mirrorBand = exp(-pow((dot(R, L) - 0.64) * 3.8, 2.0)) * (0.35 + 0.65 * ndl);
    float coolBand = exp(-pow((dot(R, L2) - 0.52) * 3.4, 2.0)) * 0.65;
    float specBroad = pow(max(dot(N, H), 0.0), 14.0) + mirrorBand * 0.52;
    float specSharp = pow(max(dot(N, H), 0.0), 72.0) + pow(mirrorBand, 3.0) * 0.28;
    float specCool = pow(max(dot(N, H2), 0.0), 20.0) + coolBand * 0.42;

    vec3 bevelN = normalize(localToWorld * normalize(hitNLocal + ridgeNeighborN));
    float bevelLit = clamp(0.28 + 0.72 * max(dot(bevelN, L), dot(bevelN, L2) * 0.75), 0.0, 1.0);
    float bevelSpec = pow(max(dot(bevelN, H), 0.0), 10.0) + 0.45 * pow(max(dot(bevelN, H2), 0.0), 12.0);
    float innerMask = smoothstep(0.0, px * 1.4, silInnerPx);
    float ridgeCore = exp(-ridgePx / max(px * 1.38, 0.0010)) * (0.32 + 0.68 * bevelLit + 0.75 * bevelSpec) * innerMask;
    float ridgeGlow = exp(-ridgePx / max(wScale * 0.09, 0.007)) * (0.16 + 0.54 * bevelLit + 0.44 * bevelSpec) * innerMask;
    float vertexSpark = exp(-(ridgePx + secondRidgePx) / max(px * 3.8, 0.0032)) * (0.35 + 0.85 * bevelSpec) * innerMask;
    float rimGraze = exp(- (hitCrystal ? silInnerPx : 0.0) / max(wScale * 0.16, 0.012));

    float isLight = smoothstep(0.45, 0.65, dot(uBg.rgb, vec3(0.299, 0.587, 0.114)));

    vec3 darkSky = uBg.rgb * mix(0.38, 0.50, outerAtmo);
    darkSky += mix(uAccent.rgb, uWarm.rgb, 0.38) * (outerAtmo * 0.30 + silk * 0.38);
    darkSky += mix(uAccent.rgb, uWarm.rgb, 0.52 + 0.28 * crescent) * (coronaGlow * 0.80);
    darkSky += mix(uAccent.rgb, mix(uWarm.rgb, uFg.rgb, 0.65), 0.58) * (gravPrism * 0.50);
    darkSky += vec3(chroma, 0.0, -chroma) * 0.24;
    darkSky = mix(darkSky, mix(uWarm.rgb, uFg.rgb, 0.76 + 0.22 * diamond), clamp(coreLimb * 0.90, 0.0, 0.97));

    vec3 darkFacet = uBg.rgb * clamp(0.14 + 0.17 * ndl + 0.06 * ndl2, 0.14, 0.34);
    darkFacet += mix(uAccent.rgb, uWarm.rgb, 0.62) * (specBroad * 0.42 + fresnel * (0.10 + 0.20 * sunAlign) + rimGraze * (0.04 + 0.14 * crescent));
    darkFacet += mix(uAccent.rgb, uFg.rgb, 0.35) * (specCool * 0.20) + mix(uWarm.rgb, uFg.rgb, 0.78) * (specSharp * 0.82);
    darkFacet += mix(uAccent.rgb, uWarm.rgb, 0.58 + 0.30 * bevelLit) * (ridgeGlow * 0.38);
    darkFacet = mix(darkFacet, mix(uWarm.rgb, uFg.rgb, 0.72 + 0.25 * clamp(bevelSpec, 0.0, 1.0)), clamp(ridgeCore * 0.92 + vertexSpark * 0.65, 0.0, 0.97));
    vec3 darkCol = mix(darkSky, darkFacet, crystalMask) + mix(uAccent.rgb, uFg.rgb, 0.55 + 0.42 * crescent) * (limbLine * 0.52);

    vec3 lightSky = uBg.rgb * mix(0.997, 0.978, outerAtmo);
    lightSky = mix(lightSky, mix(uBg.rgb, uWarm.rgb, 0.74), clamp((coronaGlow * 0.64 + silk * 0.34) * (0.24 + 0.76 * sunAlign), 0.0, 0.62));
    lightSky = mix(lightSky, mix(uBg.rgb, uAccent.rgb, 0.68), clamp((outerAtmo * 0.30 + silk * 0.34) * (0.35 + 0.65 * (1.0 - 0.5 * crescent)), 0.0, 0.34));
    lightSky = mix(lightSky, mix(uAccent.rgb, uWarm.rgb, 0.32 + 0.64 * crescent), clamp(coreLimb * 0.84, 0.0, 0.90));
    float lightEchoLine = exp(-echoSd / max(px * 1.6, 0.0012)) * (0.22 + 0.78 * pow(lensAlign, 1.8)) * smoothstep(0.0, wScale * 0.08, outsideDist) * paneCalm;
    lightSky = mix(lightSky, mix(uFg.rgb, uAccent.rgb, 0.58), clamp(gravPrism * 0.24, 0.0, 0.28));
    lightSky = mix(lightSky, mix(uAccent.rgb, uFg.rgb, 0.20), clamp(lightEchoLine * 0.80, 0.0, 0.86));

    vec3 lightFacet = mix(uFg.rgb, uBg.rgb, clamp(0.04 + 0.14 * ndl + 0.05 * ndl2, 0.04, 0.22));
    lightFacet += mix(uAccent.rgb, uWarm.rgb, 0.58) * (specBroad * 0.38 + fresnel * 0.16 + rimGraze * (0.04 + 0.18 * crescent));
    lightFacet += mix(uAccent.rgb, uBg.rgb, 0.38) * (specCool * 0.18);
    vec3 ivoryGlint = mix(uWarm.rgb, mix(uBg.rgb, vec3(1.0), 0.84), 0.64);
    lightFacet = mix(lightFacet, ivoryGlint, clamp(specSharp * 0.78, 0.0, 0.88));
    lightFacet += mix(uAccent.rgb, uWarm.rgb, 0.54 + 0.36 * bevelLit) * (ridgeGlow * 0.34);
    vec3 ivoryRidge = mix(uAccent.rgb, ivoryGlint, clamp(0.34 + 0.66 * (bevelLit + bevelSpec * 0.5), 0.0, 1.0));
    lightFacet = mix(lightFacet, ivoryRidge, clamp(ridgeCore * 0.90 + vertexSpark * 0.62, 0.0, 0.96));

    vec3 lightCol = mix(lightSky, lightFacet, crystalMask);
    vec3 rimGlint = mix(uAccent.rgb, mix(uWarm.rgb, mix(uBg.rgb, vec3(1.0), 0.78), 0.46 + 0.50 * diamond), clamp(0.22 + 0.78 * crescent, 0.0, 1.0));
    lightCol = mix(lightCol, rimGlint, clamp(limbLine * (0.44 + 0.52 * crescent), 0.0, 0.95));

    vec3 col = mix(mix(uBg.rgb * 0.26, uBg.rgb * 0.956, isLight), mix(darkCol, lightCol, isLight), mix(0.54, 1.0, smoothstep(1.36, 0.20, length(p * vec2(0.82, 1.06)))));
    col = clamp(col + (hash21(gl_FragCoord.xy + fract(uTime) * 47.0) - 0.5) * (1.5 / 255.0), 0.0, 1.0);
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
