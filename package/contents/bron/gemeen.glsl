layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
#define TAU 6.28318530718
float hash(float n) { return fract(sin(n * 127.1) * 43758.5453); }
float hash2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
mat2 rot(float a) { float c = cos(a), s = sin(a); return mat2(c, s, -s, c); }
// 0..1 rechtsom vanaf boven
float hoek(vec2 p) { return fract(atan(p.x, -p.y) / TAU + 1.0); }
vec2 pool(float a, float r) { return vec2(sin(a), -cos(a)) * r; }
// lijn op afstand d met halve dikte w: x = lijn, y = gloed
vec2 lijn(float d, float w) {
    d = abs(d) - w;
    return vec2(1.0 - smoothstep(-0.6, 0.7, d), 0.34 * exp(-max(d, 0.0) / 5.5));
}
vec2 vlak(float d) { return vec2(1.0 - smoothstep(-0.6, 0.7, d), 0.34 * exp(-max(d, 0.0) / 7.0)); }
float stuk(vec2 p, vec2 a, vec2 b) {
    vec2 q = p - a, r = b - a;
    return length(q - r * clamp(dot(q, r) / dot(r, r), 0.0, 1.0));
}
// zichzelf tekenen: deel van de cirkel dat al zichtbaar is
float onthul(vec2 p, float v) { return v >= 1.0 ? 1.0 : 1.0 - smoothstep(v * 1.06 - 0.03, v * 1.06, hoek(p)); }
// Gallifreyaans 'woord': cirkel met happen, manen, binnencirkels en stippen
vec2 woord(vec2 p, float R, float w, int n, float zaad) {
    vec2 uit = vec2(0.0);
    float buiten = length(p) - R;
    float open = 1.0;
    for (int i = 0; i < n; i++) {
        float f = float(i), h = hash(zaad + f * 3.7);
        float a = (f + 0.28 * (h - 0.5)) / float(n) * TAU;
        float r = R * (0.12 + 0.10 * hash(zaad + f * 1.9));
        int s = int(mod(f + floor(zaad), 4.0));
        vec2 c = pool(a, s == 0 ? R * 0.99 : s == 1 ? R - r * 0.72 : s == 2 ? R - r - w * 3.5 : R);
        float d = length(p - c) - r;
        if (s <= 1) {                     // hap uit de cirkel
            open *= smoothstep(-0.8, 0.8, d);
            uit = max(uit, lijn(d, w * 0.75) * (1.0 - smoothstep(-0.8, 0.8, buiten)));
        } else if (s == 2) {              // cirkel binnenin, met kern
            uit = max(uit, lijn(d, w * 0.6));
            uit = max(uit, lijn(d + r * 0.45, w * 0.45));
        } else {                          // cirkel op de lijn
            uit = max(uit, lijn(length(p - c) - r * 0.62, w * 0.6));
        }
        int st = int(floor(h * 4.0));     // stippen naast de letter
        for (int k = 0; k < st; k++) {
            float b = a + (float(k) - float(st - 1) * 0.5) * 0.17;
            uit = max(uit, vlak(length(p - pool(b, R - 2.2 * r)) - w * 1.15));
        }
    }
    vec2 rand = lijn(buiten, w);
    return max(uit, vec2(rand.x * open, rand.y * mix(0.4, 1.0, open)));
}
// meetboog van 0..v rechtsom vanaf boven, met streepjes voor de rest
vec2 boog(vec2 p, float R, float w, float v, out float kop) {
    float h = hoek(p), d = length(p) - R;
    vec2 l = lijn(d, w);
    float aa = 0.7 / (TAU * R);
    float hs = h > 0.5 + 0.5 * v ? h - 1.0 : h;           // beide uiteinden zacht laten uitvloeien
    float langs = max(max(hs - v, -hs), 0.0) * TAU * R;
    float aan = (1.0 - smoothstep(v - aa, v + aa, hs)) * smoothstep(-aa, aa, hs) * step(0.0005, v);
    float gl = 0.34 * exp(-length(vec2(langs, max(abs(d) - w, 0.0))) / 5.5) * step(0.0005, v);
    kop = exp(-length(p - pool(v * TAU, R)) / 7.0) * step(0.002, v);
    float st = smoothstep(0.32, 0.2, abs(fract(h * 72.0) - 0.5)) * 0.2;
    return vec2(l.x * max(aan, st), gl * 1.5);
}
// ruimte vrijhouden voor de tekst
float vrij(vec2 p, float R) { return mix(0.06, 1.0, smoothstep(R * 0.50, R * 0.72, length(p * vec2(0.92, 1.18))));
}
