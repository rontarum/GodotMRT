#[vertex]
#version 450

struct SpriteData {
    
    vec4 color;
    vec4 sprite_uv;

    vec2 anchor;
    vec2 offset;

    vec2 axis_x;
    vec2 axis_y;
    vec2 origin;
    

    vec2 frame_size_uv;
    vec2 current_frame;
    vec2 next_frame;
    float progress;

    float is_flat;
    float elevation;

};

layout(push_constant, std430) uniform DrawParameters {
    vec4 camera_and_resolution;
    // Номер первого слота в буфере sprites[] для этого draw-вызова.
    int first_sprite;
};

layout(set = 0, binding = 0, std430) readonly buffer Sprites {
    SpriteData sprites[];
};

layout(location = 0) in vec2 position;
layout(location = 1) in vec2 uv;

layout(location = 0) out vec2 vertex_uv;
layout(location = 1) out vec4 vertex_color;
layout(location = 2) out vec4 vertex_emission;
layout(location = 3) out vec2 vertex_height;
layout(location = 4) flat out uint vertex_object_id;

layout(location = 5) flat out vec4 vertex_sprite_uv;
layout(location = 6) flat out vec2 vertex_frame_size_uv;
layout(location = 7) flat out vec2 vertex_current_frame;
layout(location = 8) flat out vec2 vertex_next_frame;
layout(location = 9) flat out float vertex_progress;

void main() {
    int sprite_index = gl_InstanceIndex + first_sprite;
    SpriteData sprite = sprites[sprite_index];

    vertex_sprite_uv = sprite.sprite_uv;
    vertex_frame_size_uv = sprite.frame_size_uv;
    vertex_current_frame = sprite.current_frame;
    vertex_next_frame = sprite.next_frame;
    vertex_progress = sprite.progress;

    vec2 camera_position = camera_and_resolution.xy;
    vec2 resolution = camera_and_resolution.zw;

    vec2 world_position =
        sprite.origin
        + sprite.axis_x * (position.x + sprite.offset.x)
        + sprite.axis_y * (position.y + sprite.offset.y);
    world_position.y -= sprite.elevation;
    vec2 pixel_position = world_position - camera_position;
    vec2 normalized_position = pixel_position / resolution;
    vec2 clip_position = normalized_position * 2.0 - 1.0;

    float margin = resolution.y * 0.5;
    float depth_span = resolution.y + 2.0 * margin;

    float height_value = mix(
        sprite.anchor.y - world_position.y,
        32.0,
        sprite.is_flat
    );

    float depth_y = world_position.y + height_value;
    float depth = clamp((camera_position.y + resolution.y + margin - depth_y) / depth_span, 0.0, 1.0);
    gl_Position = vec4(clip_position, depth, 1.0);
    
    vertex_color = sprite.color;
    vertex_emission = vec4(1.0);
    vertex_object_id = uint(sprite_index);

    vertex_uv = uv;
    vertex_height = vec2(height_value, sprite.elevation);

}

//-------------------------------------------------------
#[fragment]
#version 450

layout(set = 0, binding = 1) uniform sampler2D albedo_map;

layout(location = 0) in vec2 vertex_uv;
layout(location = 1) in vec4 vertex_color;
layout(location = 2) in vec4 vertex_emission;
layout(location = 3) in vec2 vertex_height;
layout(location = 4) flat in uint vertex_object_id;

layout(location = 5) flat in vec4 vertex_sprite_uv;
layout(location = 6) flat in vec2 vertex_frame_size_uv;
layout(location = 7) flat in vec2 vertex_current_frame;
layout(location = 8) flat in vec2 vertex_next_frame;
layout(location = 9) flat in float vertex_progress;

layout(location = 0) out vec4 out_color;
layout(location = 1) out vec4 out_normal;
layout(location = 2) out vec4 out_emission;
layout(location = 3) out uint out_object_id;
layout(location = 4) out vec2 out_height;

void main() {
    vec2 current_frame_uv =
        vertex_sprite_uv.xy
        + vertex_current_frame * vertex_sprite_uv.zw
        + vertex_uv * vertex_frame_size_uv;
    vec2 next_frame_uv =
        vertex_sprite_uv.xy
        + vertex_next_frame * vertex_sprite_uv.zw
        + vertex_uv * vertex_frame_size_uv;

    vec4 current_albedo = texture(albedo_map, current_frame_uv);
    vec4 next_albedo = texture(albedo_map, next_frame_uv);
    vec4 albedo = mix(current_albedo, next_albedo, vertex_progress);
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