#version 440
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float zicht;
    float maat;
    vec4 kleur;
    vec4 accent;
    float a1; float a2;
};
//GEMEEN
void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * maat; float R = maat * 0.40, d = length(p), kop;
    if (d > R + 34.0) { fragColor = vec4(0.0); return; }
    vec2 s = boog(p, R * 0.90, max(3.2, R * 0.024), a1 * zicht, kop); s.y += kop * 0.6;
    if (a2 >= 0.0) { s = max(s, boog(p, R * 0.82, 1.9, a2 * zicht, kop) * 0.85); s.y += kop * 0.3; }
    s *= smoothstep(0.0, 0.12, zicht);
    float binnen = smoothstep(R, R * 0.55, d) * 0.74 * zicht;
    fragColor = vec4(accent.rgb * min(s.x + s.y, 1.1), clamp(max(s.x, binnen), 0.0, 1.0)) * qt_Opacity;
}
