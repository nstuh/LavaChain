#version 440
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float zicht;
    float maat;
    vec4 kleur;
    vec4 accent;
    float soort; float straal; float dik; float zaad; float r3; float aantal;
};
//GEMEEN
#define PLEK(f) (((f) + 0.62 * (hash(zaad + (f) * 8.3) - 0.5)) / aantal * TAU)
void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * maat; float R = straal, w = dik, d = length(p);
    vec2 v = vec2(0.0);
    // buiten de ring valt niets te tekenen: meteen klaar
    if (soort < 0.5 ? abs(d - R) > R * 0.17 + 32.0 : soort > 1.5 && soort < 2.5 && (d < R * 0.54 - 36.0 || d > R * 1.22 + 32.0)) { fragColor = vec4(0.0); return; }
    if (soort < 0.5) {                       // tandring: dikke ring met happen en cirkels op de lijn
        float open = 1.0; int n = int(aantal);
        for (int i = 0; i < 6; i++) {
            if (i >= n) break;
            float f = float(i), h = hash(zaad + f * 2.3), a = (f + 0.5 * h) / aantal * TAU, r = R * (0.09 + 0.07 * hash(zaad + f * 5.1));
            float e = length(p - pool(a, R)) - r;
            open *= smoothstep(-0.8, 0.8, e);
            v = max(v, lijn(e, w * 0.5));
            if (h > 0.45) v = max(v, lijn(length(p - pool(a, R) - pool(r3 + f, r * 0.42)) - r * 0.4, w * 0.35));
        }
        vec2 q = lijn(d - R, w); v = max(v, q * open);
    } else if (soort < 1.5) {                // segmentring: dunne bogen met bolletjes aan de uiteinden
        float g = 0.028 * TAU, sect = TAU / aantal, a = hoek(p) * TAU, m = mod(a, sect);
        float lang = max(g - m, m - sect + g);
        float aan = 1.0 - smoothstep(-0.7, 0.7, lang * d);
        vec2 q = lijn(d - R, w); v = vec2(q.x * aan, q.y * mix(0.15, 1.0, aan));
        float k = floor(a / sect) * sect;
        v = max(v, vlak(min(length(p - pool(k + g, R)), length(p - pool(k + sect - g, R))) - w * 1.7));
        v = max(v, lijn(length(p - pool(0.0, R)) - R * 0.028, w * 0.8));
    } else if (soort < 2.5) {                // woord: letters met rondgaande kernen
        float open = 1.0; int n = int(aantal);
        for (int i = 0; i < 9; i++) {
            if (i >= n) break;
            float f = float(i), h = hash(zaad + f * 3.7), a = (f + 0.28 * (h - 0.5)) / aantal * TAU, r = R * (0.13 + 0.09 * hash(zaad + f * 1.9));
            float s = mod(f + floor(zaad), 3.0);
            vec2 c = pool(a, s < 0.5 ? R * 0.99 : s < 1.5 ? R - r - w * 3.0 : R);
            float e = length(p - c) - r;
            if (s < 0.5) { open *= smoothstep(-0.8, 0.8, e); v = max(v, lijn(e, w * 0.8) * (1.0 - smoothstep(-0.8, 0.8, d - R))); }
            else if (s < 1.5) { v = max(v, lijn(e, w * 0.7)); v = max(v, lijn(length(p - c - pool(r3 * (h > 0.5 ? 1.0 : -1.0) + f, r * 0.38)) - r * 0.45, w * 0.5)); }
            else { v = max(v, lijn(length(p - c) - r * 0.6, w * 0.7)); v = max(v, vlak(length(p - c - pool(-r3 + f, r * 0.6)) - w * 1.6)); }
        }
        vec2 q = lijn(d - R, w); v = max(v, vec2(q.x * open, q.y * mix(0.4, 1.0, open)));
    } else if (soort < 3.5) {                // spaak: lijnen van binnen naar buiten
        for (int i = 0; i < 3; i++) {
            if (float(i) >= aantal) break;
            float a = float(i) * TAU * 0.37 + hash(zaad + float(i)) * 0.6, u = R * (0.92 + 0.2 * hash(zaad + float(i) * 7.0));
            v = max(v, lijn(stuk(p, pool(a, R * 0.62), pool(a, u)), w * 0.55));
            float br = R * (0.03 + 0.035 * hash(zaad + float(i) * 3.0)), e = length(p - pool(a, u + br)) - br;
            v = max(v, i == 0 ? vlak(e) : lijn(e, w * 0.6));
        }
    } else if (soort > 10.5) {               // halve manen op de lijn
        for (int i = 0; i < 4; i++) {
            if (float(i) >= aantal) break;
            float f = float(i), h = hash(zaad + f * 2.9), a = PLEK(f), r = R * (0.06 + 0.055 * h), b = hash(zaad + f * 6.1) * TAU;
            float e = length(p - pool(a, R)) - r, g = length(p - pool(a, R) - pool(b, r * 0.3)) - r * 0.7;
            v = max(v, lijn(e, w * 0.7)); v = max(v, lijn(g, w * 0.5));
            v.x = max(v.x, 0.55 * (1.0 - smoothstep(-0.7, 0.7, max(e, -g))));
        }
    } else if (soort > 9.5) {                // stippen in groepjes boven een los boogje
        for (int i = 0; i < 6; i++) {
            if (float(i) >= aantal) break;
            float f = float(i), h = hash(zaad + f * 4.3), a = PLEK(f), n = 1.0 + floor(h * 3.99);
            for (int k = 0; k < 4; k++) if (float(k) < n) v = max(v, vlak(length(p - pool(a + (float(k) - (n - 1.0) * 0.5) * 0.075, R)) - w * (k == 0 ? 2.8 : 1.9)));
            float q = abs(fract(hoek(p) - a / TAU + 0.5) - 0.5) * TAU;
            v = max(v, lijn(d - R * 0.965, w * 0.6) * (1.0 - smoothstep(0.22, 0.24, q)));
        }
    } else if (soort > 8.5) {                // grote happen uit de ring, met stippen erin
        float open = 1.0;
        for (int i = 0; i < 5; i++) {
            if (float(i) >= aantal) break;
            float f = float(i), h = hash(zaad + f * 3.1), a = PLEK(f), r = R * (0.11 + 0.10 * h), e = length(p - pool(a, R * 1.02)) - r;
            open *= smoothstep(-0.8, 0.8, e);
            v = max(v, lijn(e, w * 0.8) * (1.0 - smoothstep(-0.8, 0.8, d - R)));
            float n = floor(hash(zaad + f * 7.7) * 3.99);
            for (int k = 0; k < 3; k++) if (float(k) < n) v = max(v, vlak(length(p - pool(a + (float(k) - (n - 1.0) * 0.5) * 0.085, R * 0.985)) - w * 1.5));
        }
        vec2 q = lijn(d - R, w); v = max(v, vec2(q.x * open, q.y * mix(0.4, 1.0, open)));
    } else if (soort > 7.5) {                // verbindingen: rechte lijnen tussen cirkels op de ring
        float open = 1.0;
        for (int i = 0; i < 9; i++) {
            if (float(i) >= aantal) break;
            float f = float(i), g = mod(f + 1.0, aantal), h = hash(zaad + f * 5.3);
            float r = R * (0.035 + 0.075 * hash(zaad + f * 1.7)), r2 = R * (0.035 + 0.075 * hash(zaad + g * 1.7));
            vec2 a = pool(PLEK(f), R), b = pool(PLEK(g), R), u = normalize(b - a);
            float e = length(p - a) - r;
            open *= smoothstep(-0.8, 0.8, e); v = max(v, lijn(e, w * 0.8));
            if (h > 0.6) v = max(v, lijn(e + r * 0.45, w * 0.5));
            if (h < 0.55) v = max(v, lijn(stuk(p, a + u * r, b - u * r2), w * 0.45));
        }
        v = max(v, lijn(d - R, w * 0.8) * open);
    } else if (soort > 6.5) {                // nest: ringen die elkaar van binnen raken
        for (int i = 0; i < 3; i++) {
            float f = float(i), r = R * (1.0 - 0.06 * f), a = (hash(zaad) + f * 0.31) * TAU;
            v = max(v, lijn(length(p - pool(a, R - r)) - r, w * (1.0 - 0.22 * f)));
        }
        float a = hash(zaad + 4.0) * TAU, e = length(p - pool(a, R * 0.86)) - R * 0.12;
        v *= smoothstep(-0.8, 0.8, e); v = max(v, lijn(e, w * 0.8)); v = max(v, vlak(e + R * 0.075));
    } else if (soort > 5.5) {                // dubbele ring met openingen, in elke opening een cirkeltje
        float open = 1.0;
        for (int i = 0; i < 4; i++) {
            if (float(i) >= aantal) break;
            float f = float(i), a = PLEK(f), r = R * (0.03 + 0.03 * hash(zaad + f * 2.2)), e = length(p - pool(a, R * 1.02)) - r;
            open *= smoothstep(-0.8, 0.8, e - R * 0.035);
            v = max(v, lijn(e, w * 0.9));
        }
        v = max(v, max(lijn(d - R, w), lijn(d - R * 1.045, w * 0.5)) * open);
    } else if (soort > 4.5) {                // woord: grote en kleine cirkels door elkaar op een dikke lijn
        float open = 1.0;
        for (int i = 0; i < 6; i++) {
            if (float(i) >= aantal) break;
            float f = float(i), h = hash(zaad + f * 2.7), a = PLEK(f), r = R * (0.05 + 0.13 * h * h), e = length(p - pool(a, R - r * 0.55 * step(0.5, h))) - r;
            open *= smoothstep(-0.8, 0.8, e);
            v = max(v, lijn(e, w * 0.7));
            v = max(v, h > 0.35 ? lijn(e + r * 0.38, w * 0.45) : vlak(e + r * 0.6));
        }
        v = max(v, lijn(d - R, w) * open); v = max(v, lijn(d - R * 0.955, w * 0.35) * open);
    } else {                                 // maan: dubbele cirkel met een kleintje op de binnenbaan
        v = lijn(d - R, w); v = max(v, lijn(d - R * 0.62, w * 0.6));
        float e = length(p - pool(r3, R * 0.62)) - R * 0.2;
        v *= smoothstep(-0.8, 0.8, e); v = max(v, lijn(e, w * 0.6));
    }
    v *= zicht;
    fragColor = vec4(kleur.rgb * min(v.x + v.y, 1.0), clamp(v.x, 0.0, 1.0)) * qt_Opacity;
}
