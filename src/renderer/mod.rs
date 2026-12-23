pub mod gpu;

use nannou::{
    Frame, wgpu::{Device, Queue},
};

use crate::{renderer::gpu::GpuState, PhysicsSolver};

pub struct Renderer {
    gpu_state: GpuState,
    objects: Vec<[f32; 8]>,
}

impl Renderer {
    pub fn new(device: &Device, queue: &Queue, msaa_samples: u32) -> Renderer {
        let gpu_state = GpuState::new(device, queue, msaa_samples);
        let objects = Vec::new();

        Renderer {
            gpu_state,
            objects,
        }
    }

    pub fn update(&mut self, device: &Device, queue: &Queue, solver: &PhysicsSolver) {
        let bounds = solver.world;
        let width = bounds.w();
        let height = bounds.h();
        let left = bounds.left();
        let bottom = bounds.bottom();

        self.objects.clear();
        self.objects.reserve(solver.objects.len());
        for obj in &solver.objects {
            let center_x = 2.0 * (obj.position.x - left) / width - 1.0;
            let center_y = 2.0 * (obj.position.y - bottom) / height - 1.0;
            let radius_x = 2.0 * obj.radius / width;
            let radius_y = 2.0 * obj.radius / height;
            self.objects.push([
                center_x,
                center_y,
                radius_x,
                radius_y,
                obj.hue,
                0.0,
                0.0,
                0.0,
            ]);
        }
        self.gpu_state.upload_objects(device, queue, &self.objects);
    }

    pub fn draw(&self, device: &Device, queue: &Queue, frame: &Frame) {
        self.gpu_state
            .render(device, queue, frame.texture_view(), self.objects.len());
    }
}
