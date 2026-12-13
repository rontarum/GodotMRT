#[vertex]
#version 450

layout(push_constant, std430) uniform DrawParameters {
    vec4 rect_pixels;
    vec4 target_size_pixels;
    vec4 fill_color;
} draw_parameters;

layout(location = 0) out vec4 vertex_color;

const vec2 CORNERS[4] = vec2[4](
    vec2(0.0, 0.0),
    vec2(1.0, 0.0),
    vec2(0.0, 1.0),
    vec2(1.0, 1.0)
);

void main() {
    vec2 corner = CORNERS[gl_VertexIndex];

    vec2 rect_position = draw_parameters.rect_pixels.xy;
    vec2 rect_size = draw_parameters.rect_pixels.zw;
    vec2 target_size = draw_parameters.target_size_pixels.xy;

    vec2 pixel_position = rect_position + corner * rect_size;
    vec2 normalized_position = pixel_position / target_size;
    vec2 clip_position = normalized_position * 2.0 - 1.0;

    gl_Position = vec4(clip_position, 0.0, 1.0);
    vertex_color = draw_parameters.fill_color;

}

//-------------------------------------------------------
#[fragment]
#version 450

layout(location = 0) in vec4 vertex_color;
layout(location = 0) out vec4 out_color;
layout(location = 1) out vec4 out_normal;

void main() {
    out_color = vertex_color;

    vec3 surface_normal = vec3(0.0, 0.0, 1.0);
    out_normal = vec4(surface_normal * 0.5 + 0.5, 1.0);
}