#[vertex]
#version 450

layout(push_constant, std430) uniform DrawParameters {
    vec4 rect_pixels;
    vec4 target_size_pixels;
    vec4 fill_color;
    vec4 emission_color;
} draw_parameters;

layout(location = 0) out vec4 vertex_color;
layout(location = 1) out vec4 vertex_emission;
layout(location = 2) flat out uint vertex_object_id;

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
    vertex_emission = draw_parameters.emission_color;
    vertex_object_id = uint(draw_parameters.target_size_pixels.w);

}

//-------------------------------------------------------
#[fragment]
#version 450

layout(location = 0) in vec4 vertex_color;
layout(location = 1) in vec4 vertex_emission;
layout(location = 2) flat in uint vertex_object_id;

layout(location = 0) out vec4 out_color;
layout(location = 1) out vec4 out_normal;
layout(location = 2) out vec4 out_emission;
layout(location = 3) out uint out_object_id;

void main() {
    out_color = vertex_color;

    vec3 surface_normal = vec3(0.0, 0.0, 1.0);
    out_normal = vec4(surface_normal * 0.5 + 0.5, 1.0);
    out_emission = vertex_emission;
    out_object_id = vertex_object_id;
}