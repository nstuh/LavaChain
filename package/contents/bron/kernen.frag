#version 440
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float zicht;
    float maat;
    vec4 kleur;
    vec4 accent;
    mat4 kern; float a1; float a2; float r1;
};
//GEMEEN
void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * maat; float R = maat * 0.40, o = onthul(p, zicht), d = length(p), kop;
    if (d > R * 1.11 + 66.0) { fragColor = vec4(0.0); return; }
    vec2 v = lijn(d - R, 1.3) * o;
    vec2 s = boog(p, R * 0.90, 4.6, a1 * zicht, kop); s.y += kop * 0.6;
    s = max(s, boog(p, R * 0.835, 1.7, a2 * zicht, kop) * 0.9); s.y += kop * 0.25;
    vec2 q = rot(r1) * p;
    if (abs(d - R) < R * 0.105 + 66.0) for (int k = 0; k < 4; k++) for (int j = 0; j < 4; j++) {
        float i = float(k * 4 + j), b = clamp(kern[k][j], 0.0, 1.0);
        float r = R * (0.068 + 0.035 * b), e = length(q - pool(i / 16.0 * TAU, R)), in_ = step(i / 16.0 + 0.01, zicht);
        v *= mix(1.0, smoothstep(r - 1.0, r + 1.5, e), in_);
        v = max(v, lijn(e - r, 1.4) * in_);
        vec2 n = vlak(e - (r - 4.5) * sqrt(b)) * in_ * smoothstep(0.0, 0.04, b);
        n.y += exp(-max(e - r, 0.0) / (5.0 + 12.0 * b)) * b * 0.55 * in_;
        s = max(s, n);
    }
    s *= smoothstep(0.0, 0.12, zicht);
    float binnen = smoothstep(R, R * 0.55, d) * 0.74 * zicht;
    fragColor = vec4(kleur.rgb * min(v.x + v.y, 1.0) + accent.rgb * min(s.x + s.y, 1.1), clamp(max(max(v.x, s.x), binnen), 0.0, 1.0)) * qt_Opacity;
}
