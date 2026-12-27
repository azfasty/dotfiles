#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float t;
    float aspect;
};
layout(binding = 1) uniform sampler2D source;

void main() {
    vec2 p = qt_TexCoord0 * 2.0 - 1.0;
    float jolt = smoothstep(0.0, 0.10, t);
    float a = smoothstep(0.08, 0.50, t); a = a * a * a;
    float b = smoothstep(0.52, 0.78, t); b = b * b;
    float c = smoothstep(0.78, 1.0, t);
    p *= 1.0 + 0.05 * jolt * p.yx * p.yx;
    float h = mix(1.0, 0.0022, a), w = mix(1.0 + 0.05 * a, 0.0025, b);
    vec2 q = p / vec2(w, h);
    q.x += sin(q.y * 9.0 + t * 60.0) * 0.012 * jolt * (1.0 - a);
    vec2 s = q * 0.5 + 0.5;
    vec2 split = vec2(0.0028 * jolt, 0.0);
    vec3 col = vec3(texture(source, s + split).r, texture(source, s).g, texture(source, s - split).b);
    float in_ = step(abs(q.x), 1.0) * step(abs(q.y), 1.0);
    col *= 1.0 - 0.22 * jolt * (0.5 + 0.5 * sin(qt_TexCoord0.y * 1700.0));
    col = mix(col * (1.0 + 0.5 * jolt), vec3(1.0), smoothstep(0.25, 1.0, a) * 0.95);
    col *= in_ * (1.0 - c);
    float reach = 1.0 - smoothstep(w * 0.75, w * 1.05 + 0.02, abs(p.x));
    float line = exp(-abs(p.y) * 70.0) * 0.55 + exp(-abs(p.y) * 14.0) * 0.14;
    float r = length(p * vec2(aspect, 1.0));
    float dot_ = (exp(-r * r * 5000.0) * 1.4 + exp(-r * 16.0) * 0.45) * b * (1.0 - c);
    vec3 glow = vec3(0.82, 0.91, 1.0) * (line * smoothstep(0.35, 0.9, a) * reach * (1.0 - b) + dot_);
    fragColor = vec4(col + glow, 1.0) * qt_Opacity;
}
