import AppKit
import CoreImage
import CoreMedia
import ScreenCaptureKit

final class RedactingStreamOutput: NSObject, SCStreamOutput, SCStreamDelegate {
    let options: RedactionOptions
    let onFrame: (NSImage) -> Void
    let onStop: (Error) -> Void
    private let context = CIContext(options: [.useSoftwareRenderer: false])

    init(options: RedactionOptions, onFrame: @escaping (NSImage) -> Void,
         onStop: @escaping (Error) -> Void) {
        self.options = options
        self.onFrame = onFrame
        self.onStop = onStop
    }

    func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer,
                of type: SCStreamOutputType) {
        guard type == .screen,
              CMSampleBufferIsValid(sampleBuffer),
              let pixelBuffer = sampleBuffer.imageBuffer else { return }
        let status = (CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, createIfNecessary: false) as? [[SCStreamFrameInfo: Any]])?.first?[.status] as? Int
        guard status == SCFrameStatus.complete.rawValue else { return }

        let image = CIImage(cvPixelBuffer: pixelBuffer)
        guard let cgImage = context.createCGImage(image, from: image.extent),
              let safeFrame = Redactor.redact(cgImage, options: options) else { return }
        onFrame(safeFrame)
    }

    func stream(_ stream: SCStream, didStopWithError error: Error) {
        onStop(error)
    }
}
