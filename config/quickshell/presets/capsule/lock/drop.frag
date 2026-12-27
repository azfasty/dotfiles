#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float progress;
    float aspect;
    vec2 origin;
};
layout(binding = 1) uniform sampler2D before;
layout(binding = 2) uniform sampler2D after;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 p = (uv - origin) * vec2(aspect, 1.0);
    float far = length(max(origin, 1.0 - origin) * vec2(aspect, 1.0));
    float d = length(p);
    vec2 dir = p / max(d, 1e-4);
    float wob = (noise(mat2(0.8, 0.6, -0.6, 0.8) * dir * 1.7 + progress * 1.6 + 5.0) - 0.5) * 0.15 + (noise(dir * 7.0 - progress * 3.0) - 0.5) * 0.045;
    float x = progress * (far + 0.42) - 0.12 - d + wob * smoothstep(0.0, 0.9, d);
    float calm = 1.0 - smoothstep(0.8, 1.0, progress);

    float lens = exp(-x * x * 160.0);
    float wake = x > 0.0 ? sin(x * 46.0) * exp(-x * 7.0) : 0.0;
    float push = (lens * 0.055 + wake * 0.016) * calm;
    vec2 off = -dir * push / vec2(aspect, 1.0);
    float in_ = smoothstep(-0.0025, 0.0025, x);

    float zoom = 1.0 + 0.10 * (1.0 - smoothstep(0.0, 0.5, x)) * calm;
    vec2 ua = (uv - origin) / zoom + origin + off;
    vec2 ub = uv + off * 0.8;
    vec2 split = dir * lens * 0.0026 * calm;
    vec4 a = vec4(texture(after, ua + split).r, texture(after, ua).g, texture(after, ua - split).b, texture(after, ua).a);
    vec4 b = vec4(texture(before, ub + split).r, texture(before, ub).g, texture(before, ub - split).b, texture(before, ub).a);
    vec4 c = mix(b, a, in_);
    float rim = exp(-x * x * 9000.0) * 0.55 + exp(-(x - 0.02) * (x - 0.02) * 900.0) * 0.12;
    c.rgb += vec3(rim) * calm * smoothstep(0.0, 0.08, progress);
    c.a = max(c.a, rim * calm);
    c.rgb *= 1.0 - 0.35 * exp(-(x + 0.03) * (x + 0.03) * 500.0) * (1.0 - in_) * calm;
    fragColor = c * qt_Opacity;
}
