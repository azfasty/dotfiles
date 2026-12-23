#version 300 es
precision highp float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

const float STRENGTH = 1.0;
const float CURVE = 0.045 * STRENGTH;
const float VIGNETTE = 0.28 * STRENGTH;
const float RADIUS = 0.05 * STRENGTH + 0.0001;

void main() {
    vec2 res = vec2(textureSize(tex, 0));
    float aspect = res.x / res.y;
    vec2 uv = v_texcoord * 2.0 - 1.0;
    uv *= 1.0 + CURVE * (uv.yx * uv.yx);
    vec3 col = texture(tex, clamp(uv * 0.5 + 0.5, 0.0, 1.0)).rgb;

    vec2 p = uv * vec2(aspect, 1.0);
    vec2 q = abs(p) - (vec2(aspect, 1.0) - RADIUS);
    float dist = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - RADIUS;
    float px = 2.0 / res.y;
    float mask = 1.0 - smoothstep(-px, px, dist);

    float vig = mix(1.0 - VIGNETTE, 1.0, smoothstep(1.55, 0.55, length(uv * vec2(0.9, 1.0))));
    fragColor = vec4(col * vig * mask, 1.0);
}
