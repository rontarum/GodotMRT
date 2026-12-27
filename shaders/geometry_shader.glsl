#[vertex]
#version 450

struct SpriteData {
    vec4 color;

    vec2 axis_x;
    vec2 axis_y;
    vec2 origin;
    
    float is_flat;
    float elevation;
    vec2 anchor;
    vec2 offset;
};

layout(push_constant, std430) uniform DrawParameters {
    vec4 camera_and_resolution;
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

void main() {
    SpriteData sprite = sprites[gl_InstanceIndex];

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
    vertex_object_id = uint(gl_InstanceIndex);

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