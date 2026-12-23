@group(0) @binding(0)
var<storage, read> objects: array<vec4<f32>>;

@group(0) @binding(1)
var circle_texture: texture_2d<f32>;

@group(0) @binding(2)
var circle_sampler: sampler;

struct VertexOutput {
    @builtin(position) position: vec4<f32>,
    @location(0) uv: vec2<f32>,
    @location(1) hue: f32,
};

@vertex
fn vs_main(
    @builtin(vertex_index) vertex_id: u32,
    @builtin(instance_index) object_id: u32,
) -> VertexOutput {
    var out: VertexOutput;
    var corner: vec2<f32>;
    var uv: vec2<f32>;

    switch vertex_id {
        case 0u: {
            corner = vec2<f32>(-1.0, -1.0);
            uv = vec2<f32>(0.0, 1.0);
        }
        case 1u: {
            corner = vec2<f32>(1.0, -1.0);
            uv = vec2<f32>(1.0, 1.0);
        }
        case 2u: {
            corner = vec2<f32>(1.0, 1.0);
            uv = vec2<f32>(1.0, 0.0);
        }
        case 3u: {
            corner = vec2<f32>(-1.0, -1.0);
            uv = vec2<f32>(0.0, 1.0);
        }
        case 4u: {
            corner = vec2<f32>(1.0, 1.0);
            uv = vec2<f32>(1.0, 0.0);
        }
        default: {
            corner = vec2<f32>(-1.0, 1.0);
            uv = vec2<f32>(0.0, 0.0);
        }
    }

    let object_index = object_id * 2u;
    let object = objects[object_index];
    let position = object.xy + corner * object.zw;
    out.position = vec4<f32>(position, 0.0, 1.0);
    out.uv = uv;
    out.hue = objects[object_index + 1u].x;
    return out;
}

fn hue_to_rgb(hue: f32) -> vec3<f32> {
    let h = fract(hue / 360.0);
    return clamp(
        abs(fract(h + vec3<f32>(0.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0) - 1.0,
        vec3<f32>(0.0),
        vec3<f32>(1.0),
    );
}

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let texel = textureSample(circle_texture, circle_sampler, in.uv);
    return vec4<f32>(texel.rgb * hue_to_rgb(in.hue), texel.a);
}
