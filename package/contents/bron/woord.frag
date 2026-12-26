#version 440
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float zicht;
    float maat;
    vec4 kleur;
    vec4 accent;
    float vak; float groot; float zaad;
};
//GEMEEN
// Zwakke grote 'zin' op de achtergrond, zoals in de serie: dubbele ring met happen, daarin woordcirkels van verschillende
// grootte, verbonden met rechte lijnen. Wordt een keer getekend en daarna als plaatje gedraaid.
void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * vak, v = vec2(0.0); float R = maat, z = zaad + (groot > 0.5 ? 8.7 : 4.3), d = length(p), open = 1.0;
    float n = 5.0 + floor(hash(z) * 2.99);
    for (int i = 0; i < 7; i++) {
        float f = float(i); if (f >= n) break;
        float h = hash(z + f * 3.3), a = (f + 0.5 * (h - 0.5)) / n * TAU, r = R * (0.13 + 0.13 * hash(z + f * 5.9)), l = R * (0.52 + 0.14 * hash(z + f * 7.1));
        vec2 c = pool(a, l), q = p - c;
        if (length(q) < r * 1.5 + 34.0) v = max(v, woord(q, r, 1.1, 4 + int(h * 2.99), z + f * 2.0));
        if (h > 0.4) v = max(v, lijn(stuk(p, pool(a, l + r), pool(a, R)), 0.7));                      // naar de buitenring
        float g = mod(f + 2.0, n), hg = hash(z + g * 3.3), ag = (g + 0.5 * (hg - 0.5)) / n * TAU, rg = R * (0.13 + 0.13 * hash(z + g * 5.9));
        vec2 cg = pool(ag, R * (0.52 + 0.14 * hash(z + g * 7.1))), u = normalize(cg - c);
        if (hash(z + f * 9.7) > 0.5) v = max(v, lijn(stuk(p, c + u * r, cg - u * rg), 0.6));           // naar een ander woord
        float b = (f + 0.5 + 0.4 * (hash(z + f * 4.4) - 0.5)) / n * TAU, rb = R * (0.05 + 0.08 * hash(z + f * 6.6)), e = length(p - pool(b, R)) - rb;
        if (hg > 0.45) { open *= smoothstep(-0.8, 0.8, e); v = max(v, lijn(e, 1.0) * (1.0 - smoothstep(-0.8, 0.8, d - R))); }
        else { v = max(v, lijn(e, 1.0)); v = max(v, lijn(e + rb * 0.45, 0.6)); }
    }
    v = max(v, lijn(d - R, 1.8) * open); v = max(v, lijn(d - R * 1.045, 0.7));
    v *= zicht;
    fragColor = vec4(kleur.rgb * (v.x * 0.15 + v.y * 0.10), 0.0) * qt_Opacity;
}
