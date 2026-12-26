#[vertex]
#version 450

struct SpriteData {
    vec4 color;

    vec2 axis_x;
    vec2 axis_y;
    vec2 origin;
    
    float is_flat;
    float elevation;
};

layout(push_constant, std430) uniform DrawParameters {
    vec4 camera_and_resolution;
    vec4 uv_rect;
} draw_parameters;

layout(set = 0, binding = 0, std430) readonly buffer Sprites {
    SpriteData sprites[];
};

layout(location = 0) out vec4 vertex_color;
layout(location = 1) out vec4 vertex_emission;
layout(location = 2) flat out uint vertex_object_id;
layout(location = 3) out vec2 vertex_uv;
layout(location = 4) out vec2 vertex_height;

const vec2 CORNERS[4] = vec2[4](
    vec2(0.0, 0.0),
    vec2(1.0, 0.0),
    vec2(0.0, 1.0),
    vec2(1.0, 1.0)
);

void main() {
    vec2 corner = CORNERS[gl_VertexIndex];

    SpriteData sprite = sprites[gl_InstanceIndex];

    //vec2 local_position = tex_size * corner;
    
    vec2 camera_position = draw_parameters.camera_and_resolution.xy;
    vec2 resolution = draw_parameters.camera_and_resolution.zw;

    bool flat_sprite = sprite.is_flat > 0.5;
    float vertical_corner = flat_sprite ? corner.y - 1.0 : corner.y;
    vec2 world_position = sprite.origin + sprite.axis_x * corner.x + sprite.axis_y * vertical_corner;
    vec2 pixel_position = world_position - camera_position;
    vec2 normalized_position = pixel_position / resolution;
    vec2 clip_position = normalized_position * 2.0 - 1.0;

    float margin = resolution.y * 0.5;
    float depth_span = resolution.y + 2.0 * margin;
    float sprite_height = length(sprite.axis_y);
    float height_value = flat_sprite ? 32.0 : sprite_height * (1.0 - corner.y);
    float depth_y = world_position.y + height_value;
    float depth = clamp((camera_position.y + resolution.y + margin - depth_y) / depth_span, 0.0, 1.0);
    gl_Position = vec4(clip_position, depth, 1.0);
    
    vertex_color = sprite.color;
    vertex_emission = vec4(1.0);
    vertex_object_id = uint(gl_InstanceIndex);

    vertex_uv = draw_parameters.uv_rect.xy + corner * draw_parameters.uv_rect.zw;
    vertex_height = vec2(height_value, sprite.elevation);

}

//-------------------------------------------------------
#[fragment]
#version 450

layout(set = 0, binding = 1) uniform sampler2D albedo_map;

layout(location = 0) in vec4 vertex_color;
layout(location = 1) in vec4 vertex_emission;
layout(location = 2) flat in uint vertex_object_id;
layout(location = 3) in vec2 vertex_uv;
layout(location = 4) in vec2 vertex_height;

layout(location = 0) out vec4 out_color;
layout(location = 1) out vec4 out_normal;
layout(location = 2) out vec4 out_emission;
layout(location = 3) out uint out_object_id;
layout(location = 4) out vec2 out_height;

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
    out_height = vertex_height;
}