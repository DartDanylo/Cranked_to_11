
shader_type canvas_item;

uniform float rotation_x = 0.0;
uniform float perspective : hint_range(0.0, 1.0) = 0.3;

void fragment() {
    float angle = rotation_x;

    float compression = abs(cos(angle));

    vec2 uv = UV;
    uv.y = (uv.y - 0.5) / max(compression, 0.05) + 0.5;

    if (uv.y < 0.0 || uv.y > 1.0) {
        discard;
    }

    vec4 color = texture(TEXTURE, uv);

    float lighting = 0.75 + 0.25 * sin(angle);

    COLOR = color * vec4(vec3(lighting), 1.0);
}
