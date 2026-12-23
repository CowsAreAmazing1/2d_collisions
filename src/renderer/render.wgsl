@group(0) @binding(0)
var<storage, read> objects: array<vec4<f32>>;

@group(0) @binding(1)
var circle_texture: texture_2d<f32>;

@group(0) @binding(2)
var circle_sampler: sampler;

struct VertexOutput {
    @builtin(position) position: vec4<f32>,
    @location(0) uv: vec2<f32>,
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

    let object = objects[object_id];
    let position = object.xy + corner * object.zw;
    out.position = vec4<f32>(position, 0.0, 1.0);
    out.uv = uv;
    return out;
}

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    return textureSample(circle_texture, circle_sampler, in.uv);
}
