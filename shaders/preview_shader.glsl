#[vertex]
#version 450

const vec2 CORNERS[4] = vec2[4](
    vec2(0.0, 0.0),
    vec2(1.0, 0.0),
    vec2(0.0, 1.0),
    vec2(1.0, 1.0)
);

void main() {
    vec2 corner = CORNERS[gl_VertexIndex];
    gl_Position = vec4(corner * 2.0 - 1.0, 0.0, 1.0);
}

//-------------------------------------------------------------
#[fragment]
#version 450

layout(set = 0, binding = 0) uniform sampler2D color_buffer;
layout(set = 0, binding = 1) uniform sampler2D normal_buffer;
layout(set = 0, binding = 2) uniform sampler2D emission_buffer;
layout(set = 0, binding = 3) uniform usampler2D object_id_buffer;
layout(set = 0, binding = 4) uniform sampler2D height_buffer;
layout(set = 0, binding = 5) uniform sampler2D depth_buffer;

layout(push_constant, std430) uniform ViewParameters {
    ivec4 view_mode;
} data;

layout(location = 0) out vec4 out_color;

void main() {
    ivec2 pixel = ivec2(gl_FragCoord.xy);
    int mode = data.view_mode.x;
    vec3 color = vec3(0.0);

    switch (mode) {
        case 0:
            color = texelFetch(color_buffer, pixel, 0).rgb;
            break;
        case 1:
            color = texelFetch(normal_buffer, pixel, 0).rgb;
            break;
        case 2:
            vec3 emission = texelFetch(emission_buffer, pixel, 0).rgb;
            color = emission / (1.0 + emission);
            break;
        case 3:
            uint id = texelFetch(object_id_buffer, pixel, 0).r;
            color = vec3(

                float((id * 37u) % 256u),
                float((id * 91u) % 256u),
                float((id * 151u) % 256u)
            ) / 255.0;
            break;
        case 4:
            vec2 height = texelFetch(height_buffer, pixel, 0).rg;
            color = vec3(height.x / 256.0, height.y / 256.0, 0.0);
            break;
        case 5:
            float depth = texelFetch(depth_buffer, pixel, 0).r;
            color = vec3(1.0 - depth);        
            break;
        default:
            break;
    }

    out_color = vec4(color, 1.0);

}