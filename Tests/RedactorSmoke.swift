import AppKit

@main
enum RedactorSmoke {
    static func main() {
        let size = NSSize(width: 1000, height: 180)
        guard let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: Int(size.width), pixelsHigh: Int(size.height),
            bitsPerSample: 8, samplesPerPixel: 4,
            hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
            bytesPerRow: 0, bitsPerPixel: 0
        ), let graphics = NSGraphicsContext(bitmapImageRep: bitmap) else { fatalError("Bitmap setup failed") }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = graphics
        NSColor.white.setFill()
        NSRect(origin: .zero, size: size).fill()
        let text = "Package at 801 S Miami Ave, Unit 5804. Email alex@example.com"
        text.draw(at: NSPoint(x: 20, y: 65), withAttributes: [
            .font: NSFont.systemFont(ofSize: 31), .foregroundColor: NSColor.black
        ])
        graphics.flushGraphics()
        NSGraphicsContext.restoreGraphicsState()

        guard let source = bitmap.cgImage,
              let result = Redactor.redact(source, options: .init(
                hideEmails: true, hideNumbers: true, hideAddresses: true,
                hideMoney: true, customTerms: []
              )),
              let output = result.cgImage(forProposedRect: nil, context: nil, hints: nil)
        else { fatalError("Redaction failed") }

        func blackCount(_ image: CGImage) -> Int {
            let rep = NSBitmapImageRep(cgImage: image)
            var count = 0
            for y in stride(from: 0, to: rep.pixelsHigh, by: 4) {
                for x in stride(from: 0, to: rep.pixelsWide, by: 4) {
                    if let color = rep.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB),
                       color.redComponent < 0.05, color.greenComponent < 0.05,
                       color.blueComponent < 0.05 { count += 1 }
                }
            }
            return count
        }
        let before = blackCount(source)
        let after = blackCount(output)
        print("Black sampled pixels: before=\(before), after=\(after)")
        guard after > before * 2 else { fatalError("Sensitive line was not masked") }
        print("Redaction smoke check passed")
    }
}
