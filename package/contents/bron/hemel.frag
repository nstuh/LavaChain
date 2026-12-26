#version 440
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float zicht;
    float maat;
    vec4 kleur;
    vec4 accent;
    vec2 vlakte; float t;
};
//GEMEEN
void main() {
    vec2 px = qt_TexCoord0 * vlakte; vec3 c = vec3(0.0);
    for (int i = 0; i < 2; i++) {
        float s = 150.0 - 50.0 * float(i); vec2 g = px / s, id = floor(g); float h = hash2(id + float(i) * 31.0);
        if (h < 0.88) continue;            // hier staat geen ster
        vec2 q = (fract(g) - vec2(hash2(id + 3.0), hash2(id + 9.0)) * 0.8 - 0.1) * s;
        float d = length(q), tw = 0.5 + 0.5 * sin(t * (0.6 + 1.7 * h) + h * 40.0);
        c += vec3(0.9, 0.95, 1.0) * (exp(-d * d * 0.55) + 0.22 * exp(-d / 3.5) + 0.35 * exp(-abs(q.x) * 1.6) * exp(-abs(q.y) / 5.0)) * tw * 0.8;
    }
    fragColor = vec4(c, 0.0) * qt_Opacity;
}
