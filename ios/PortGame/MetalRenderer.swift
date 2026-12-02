import Foundation
import Metal
import MetalKit

final class MetalRenderer: NSObject, MTKViewDelegate {
    private var commandQueue: MTLCommandQueue?

    func attach(to view: MTKView) {
        guard let device = view.device else { return }
        commandQueue = device.makeCommandQueue()
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard
            let commandQueue,
            let drawable = view.currentDrawable,
            let commandBuffer = commandQueue.makeCommandBuffer()
        else { return }

        // First milestone: prove a stable on-device Metal presentation loop.
        // Game rendering and translated game code are not connected yet.
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}
