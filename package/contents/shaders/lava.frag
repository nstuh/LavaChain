#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float t;
    vec2 res;
    vec4 topCol;     // highlight / hot wax (cyaan)
    vec4 botCol;     // deep wax (wit)
    vec4 bgTop;      // dark liquid top
    vec4 bgBot;      // warm liquid bottom
    // Packed blobs: xy = screen pos (1920x1080 space), z = radius, w = opacity/presence
    vec4 b0; vec4 b1; vec4 b2; vec4 b3;
    vec4 b4; vec4 b5; vec4 b6; vec4 b7;
    vec4 b8; vec4 b9; vec4 b10; vec4 b11;
    float blobbiness;
};

// Polynomial smooth min — this creates the gooey metaball bridges
float smin(float a, float b, float k) {
    float s = max(k * 0.35, 1.0);
    float m = min(a, b);
    return m - s * log(exp((m - a) / s) + exp((m - b) / s));
}
float sdBlob(vec2 p, vec4 b, float phase) {
    vec2 d = p - b.xy;

    // Smooth-floor the distance near the center so there is no sharp cone tip
    // for the finite-difference normal to catch on (kills the "belly button" dimple)
    float smoothEps = max(8.0, b.z * 0.28);
    float dist = sqrt(dot(d, d) + smoothEps * smoothEps) - smoothEps;

    float edgeMask = smoothstep(b.z * 0.35, b.z * 0.85, dist);
    edgeMask *= edgeMask;

    float angle = atan(d.y, d.x);
    float wobble = 1.0 + edgeMask * (
        0.032 * sin(angle * 3.0 + t * 0.3 + phase) +
        0.025 * cos(angle * 2.0 - t * 0.2 + phase * 1.3)
    );

    float presence = smoothstep(0.0, 1.0, b.w);
    float r = b.z * wobble * mix(0.35, 1.0, presence);
    return (dist - r) + (1.0 - presence) * 320.0;
}

// Smooth bottom-to-top convection cycle (lingers briefly at top & bottom pools)
float convectionY(float time, float speed, float phase) {
    float c = cos(time * speed + phase);
    float eased = sign(c) * pow(abs(c), 0.78);
    return mix(1110.0, -30.0, 0.5 + 0.5 * eased);
}

float sceneDist(vec2 p) {
    float d = 1e5;
    // Maps config slider 0.05..0.45 (default 0.18) -> ~18..162 px (default ~65 px)
    float k = max(10.0, (blobbiness > 0.001 ? blobbiness : 0.18) * 360.0);

    d = smin(d, sdBlob(p, b0,  0.0), k);
    d = smin(d, sdBlob(p, b1,  1.2), k);
    d = smin(d, sdBlob(p, b2,  2.4), k);
    d = smin(d, sdBlob(p, b3,  3.6), k);
    d = smin(d, sdBlob(p, b4,  4.8), k);
    d = smin(d, sdBlob(p, b5,  6.0), k);
    d = smin(d, sdBlob(p, b6,  7.2), k);
    d = smin(d, sdBlob(p, b7,  8.4), k);
    d = smin(d, sdBlob(p, b8,  9.6), k);
    d = smin(d, sdBlob(p, b9, 10.8), k);
    d = smin(d, sdBlob(p, b10, 12.0), k);
    d = smin(d, sdBlob(p, b11, 13.2), k);

    // Dynamic horizontal span (1920 on 16:9, 2560 on 21:9 ultrawide)
    float scaleFactor = min(res.x / 1920.0, res.y / 1080.0);
    float halfW = (res.x / scaleFactor) * 0.5;
    float leftEdge  = 960.0 - halfW;
    float rightEdge = 960.0 + halfW;

    // Heated molten wax reservoir along the BOTTOM edge
    float botWave = 24.0 * sin(p.x * 0.0045 + t * 0.35) + 14.0 * cos(p.x * 0.009 - t * 0.25);
    float bottomPool = (1055.0 + botWave) - p.y;
    d = smin(d, bottomPool, k * 2.0);

    // Cooler wax cap/pool along the TOP edge
    float topWave = 22.0 * cos(p.x * 0.005 - t * 0.31 + 1.2) + 13.0 * sin(p.x * 0.0085 + t * 0.22);
    float topPool = p.y - (25.0 + topWave);
    d = smin(d, topPool, k * 1.15);

    // 4 ambient convection blobs traveling between the heated bottom and cooler top pool
    vec4 a0 = vec4(mix(leftEdge + 220.0, 960.0 - 200.0, 0.5 + 0.5 * sin(t * 0.07 + 0.5)),
                   convectionY(t, 0.16, 0.0), 165.0, 1.0);
    vec4 a1 = vec4(960.0 + sin(t * 0.09 + 1.8) * (halfW * 0.38),
                   convectionY(t, 0.13, 2.1), 195.0, 1.0);
    vec4 a2 = vec4(mix(960.0 + 200.0, rightEdge - 220.0, 0.5 + 0.5 * sin(t * 0.08 + 3.2)),
                   convectionY(t, 0.15, 4.2), 155.0, 1.0);
    vec4 a3 = vec4(960.0 + cos(t * 0.06 + 4.5) * (halfW * 0.62),
                   convectionY(t, 0.11, 5.5), 140.0, 1.0);

    // d = smin(d, sdBlob(p, a0, 15.0), k * 1.23);
    // d = smin(d, sdBlob(p, a1, 18.0), k * 1.23);
    // d = smin(d, sdBlob(p, a2, 21.0), k * 1.23);
    // d = smin(d, sdBlob(p, a3, 24.0), k * 1.23);

    return d;
}

void main() {
    // Map to 1920x1080 logical stage coordinates (letterbox/aspect aware)
    vec2 uv = qt_TexCoord0;
    float s = min(res.x / 1920.0, res.y / 1080.0);
    vec2 p = (uv * res - 0.5 * res) / s + vec2(960.0, 540.0);

    // Bottom-lit heat glow only (authentic incandescent base)
    vec3 bg = mix(bgTop.rgb, bgBot.rgb, smoothstep(0.0, 1.0, uv.y));
    float heat = smoothstep(0.35, 1.1, uv.y);
    bg += botCol.rgb * heat * 0.24;

    float d = sceneDist(p);

    // Soft outer glow halo around the merged wax shape
    float glow = exp(-max(d, 0.0) * 0.028) * 0.32;
    vec3 col = bg + mix(botCol.rgb, topCol.rgb, smoothstep(0.0, 1.0, uv.y)) * glow;

    // Inside the wax: compute 3D-ish subsurface shading from distance depth
    if (d < 2.0) {
        float edge = smoothstep(2.0, -3.0, d);
        float depth = clamp(-d / 120.0, 0.0, 1.0);

        // Estimate surface normal via finite difference for specular sheen
        vec2 e = vec2(2.0, 0.0);
        vec3 n = normalize(vec3(
            sceneDist(p + e.xy) - sceneDist(p - e.xy),
                                sceneDist(p + e.yx) - sceneDist(p - e.yx),
                                48.0
        ));
        vec3 lightDir = normalize(vec3(-0.35, -0.55, 0.75));
        float diff = max(dot(n, lightDir), 0.0);
        float spec = pow(max(dot(reflect(-lightDir, n), vec3(0.0, 0.0, 1.0)), 0.0), 18.0);
        float fresnel = pow(1.0 - max(n.z, 0.0), 2.2);

        // Hot & bright near the bottom coil, deeper & cooler near the top pool
        float temp = clamp(uv.y * 0.85 + (1.0 - depth) * 0.35, 0.0, 1.0);
        vec3 wax = mix(botCol.rgb * 0.65, topCol.rgb * 1.15, temp);
        wax *= (0.72 + 0.35 * diff);
        wax += topCol.rgb * fresnel * 0.45;
        wax += vec3(1.0, 0.96, 0.88) * spec * 0.28;

        col = mix(col, wax, edge * 0.92);
    }

    fragColor = vec4(col, 1.0) * qt_Opacity;
}
