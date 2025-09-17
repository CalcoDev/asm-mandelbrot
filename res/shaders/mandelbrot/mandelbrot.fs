#version 330 core

out vec4 FragColor;

uniform vec2 u_position;
uniform vec2 u_screen_center;
uniform int u_iterations;
uniform float u_treshold;
uniform float u_zoom;

const vec4 black = vec4(0.0, 0.0, 0.0, 1.0);
const vec4 blue = vec4(0.2, 0.1, 0.7, 1.0);

vec2 f(vec2 z, vec2 c) {
    float a = z.x;
    float b = z.y;
    return vec2(a * a - b * b, 2.0 * a * b) + c;
}

vec4 calc_stability_color(vec2 c) {
    int i = 1;
    vec2 z = vec2(0.0, 0.0);

    while (i <= u_iterations) {
        z = f(z, c);
        if (distance(c, z) > u_treshold)
            break;
        i++;
    }

    if (i >= u_iterations)
        return black;

    float a = float(i) / u_iterations;
    vec4 col = 2.0 * a * blue;

    return col;
}

void main() {
    vec2 coord = (gl_FragCoord.xy - u_screen_center) / u_zoom - u_position;
    FragColor = calc_stability_color(coord);
    // FragColor = vec4(1.0, 0.0, 0.0, 1.0);
}