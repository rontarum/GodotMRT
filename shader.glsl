#[vertex]
#version 450

layout(push_constant, std430) uniform DrawParameters {
    vec4 rect_pixels;
    vec4 resolution_pixels;
    vec4 fill_color;
    vec4 emission_color;
    vec4 uv_rect;
} draw_parameters;

layout(set = 1, binding = 0, std140) uniform FrameData {
    vec4 camera_top_left;
} frame_data;

layout(location = 0) out vec4 vertex_color;
layout(location = 1) out vec4 vertex_emission;
layout(location = 2) flat out uint vertex_object_id;
layout(location = 3) out vec2 vertex_uv;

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
    
    vec2 resolution = draw_parameters.resolution_pixels.xy;

    vec2 camera_position = frame_data.camera_top_left.xy;
    vec2 world_position = rect_position + corner * rect_size;
    vec2 pixel_position = world_position - camera_position;
    vec2 normalized_position = pixel_position / resolution;
    vec2 clip_position = normalized_position * 2.0 - 1.0;

    float depth = draw_parameters.resolution_pixels.z;
    gl_Position = vec4(clip_position, depth, 1.0);
    
    vertex_color = draw_parameters.fill_color;
    vertex_emission = draw_parameters.emission_color;
    vertex_object_id = uint(draw_parameters.resolution_pixels.w);

    vertex_uv = draw_parameters.uv_rect.xy + corner * draw_parameters.uv_rect.zw;

}

//-------------------------------------------------------
#[fragment]
#version 450

layout(set = 0, binding = 0) uniform sampler2D albedo_map;

layout(location = 0) in vec4 vertex_color;
layout(location = 1) in vec4 vertex_emission;
layout(location = 2) flat in uint vertex_object_id;
layout(location = 3) in vec2 vertex_uv;

layout(location = 0) out vec4 out_color;
layout(location = 1) out vec4 out_normal;
layout(location = 2) out vec4 out_emission;
layout(location = 3) out uint out_object_id;

void main() {
    vec4 albedo = texture(albedo_map, vertex_uv);
    if (albedo.a < 0.5) {
        discard;
    }

    out_color = albedo * vertex_color;

    vec3 surface_normal = vec3(0.0, 0.0, 1.0);
    out_normal = vec4(surface_normal * 0.5 + 0.5, 1.0);
    out_emission = vertex_emission;
    out_object_id = vertex_object_id;
}