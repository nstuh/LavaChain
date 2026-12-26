#version 440
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float zicht;
    float maat;
    vec4 kleur;
    vec4 accent;
    float uur; float minuut; float seconde;
};
//GEMEEN
void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * maat; float R = maat * 0.40, o = onthul(p, zicht), d = length(p), kop;
    if (d > R * 1.17 + 40.0) { fragColor = vec4(0.0); return; }
    vec2 v = lijn(d - R, 4.0) * o;
    float h = hoek(p), st = abs(fract(h * 60.0 + 0.5) - 0.5) / 60.0 * TAU * d, groot = step(abs(fract(h * 12.0 + 0.5) - 0.5), 0.1);
    float tik = (1.0 - smoothstep(0.7, 1.7, st)) * step(R * 1.085, d) * step(d, R * mix(1.105, 1.13, groot));
    v.x = max(v.x, tik * mix(0.45, 0.9, groot) * o);
    vec2 s = boog(p, R * 1.055, 2.6, minuut / 60.0 * zicht, kop); s.y += kop * 0.5;
    vec2 u = p - pool(uur / 12.0 * TAU, R); float maan = length(u) - R * 0.085;
    v *= smoothstep(0.0, 3.0, maan);
    s = max(s, vlak(maan + R * 0.028) * zicht); v = max(v, lijn(maan, 1.3) * zicht);
    float sa = seconde / 60.0, ach = fract(sa - h + 1.0);
    s.x = max(s.x, (1.0 - smoothstep(0.6, 1.6, abs(d - R * 1.165))) * exp(-ach * 9.0) * zicht);
    s = max(s, vlak(length(p - pool(sa * TAU, R * 1.165)) - 3.4) * zicht);
    s *= smoothstep(0.0, 0.12, zicht);
    float binnen = smoothstep(R * 1.02, R * 0.6, d) * 0.74 * zicht;
    fragColor = vec4(kleur.rgb * min(v.x + v.y, 1.0) + accent.rgb * min(s.x + s.y, 1.1), clamp(max(max(v.x, s.x), binnen), 0.0, 1.0)) * qt_Opacity;
}
