import AppKit
import Vision

struct RedactionOptions {
    var hideEmails: Bool
    var hideNumbers: Bool
    var hideAddresses: Bool
    var hideMoney: Bool
    var customTerms: [String]
}

enum Redactor {
    private static let email = try! NSRegularExpression(pattern: #"[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}"#, options: .caseInsensitive)
    private static let phone = try! NSRegularExpression(pattern: #"(?:\+?\d[\d\s().-]{8,}\d)"#)
    private static let longID = try! NSRegularExpression(pattern: #"\b[A-Z]{0,4}\d{8,}[A-Z0-9]*\b"#, options: .caseInsensitive)
    private static let street = try! NSRegularExpression(pattern: #"\b\d{1,6}\s+(?:[NSEW]\.?\s+|North\s+|South\s+|East\s+|West\s+)?[\w\s.-]{2,35}\s+(?:St(?:reet)?|Ave(?:nue)?|Rd|Road|Blvd|Drive|Dr|Lane|Ln|Way|Court|Ct)\b"#, options: .caseInsensitive)
    private static let unit = try! NSRegularExpression(pattern: #"\b(?:Unit|Apt|Apartment|Suite|Room|Flat|Floor)\s*[:#-]?\s*[A-Z0-9-]+\b"#, options: .caseInsensitive)
    private static let residence = try! NSRegularExpression(pattern: #"\b\d{1,6}\s+[\w\s.-]{2,35}\s+(?:Residences?|Condos?|Apartments?)\b"#, options: .caseInsensitive)
    private static let money = try! NSRegularExpression(pattern: #"(?:[$£€₹]\s?\d[\d,]*(?:\.\d{2})?|\b\d[\d,]*(?:\.\d{2})?\s?(?:USD|GBP|EUR|INR)\b)"#, options: .caseInsensitive)

    static func redact(_ image: CGImage, options: RedactionOptions) -> NSImage? {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = false
        do {
            try VNImageRequestHandler(cgImage: image).perform([request])
        } catch {
            return nil // A failed scan never exposes an unchecked frame.
        }

        let width = image.width
        let height = image.height
        guard let context = CGContext(
            data: nil, width: width, height: height,
            bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }

        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        context.setFillColor(NSColor.black.cgColor)

        for observation in request.results ?? [] {
            guard let text = observation.topCandidates(1).first?.string else { continue }
            if shouldHide(text, options: options) {
                let box = observation.boundingBox
                let padding: CGFloat = 5
                context.fill(CGRect(
                    x: max(0, box.minX * CGFloat(width) - padding),
                    y: max(0, box.minY * CGFloat(height) - padding),
                    width: min(CGFloat(width), box.width * CGFloat(width) + 2 * padding),
                    height: min(CGFloat(height), box.height * CGFloat(height) + 2 * padding)
                ))
            }
        }

        guard let result = context.makeImage() else { return nil }
        return NSImage(cgImage: result, size: NSSize(width: width, height: height))
    }

    private static func shouldHide(_ text: String, options: RedactionOptions) -> Bool {
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        func matches(_ expression: NSRegularExpression) -> Bool {
            expression.firstMatch(in: text, range: range) != nil
        }
        if options.hideEmails && matches(email) { return true }
        if options.hideNumbers && (matches(phone) || matches(longID)) { return true }
        if options.hideAddresses && (matches(street) || matches(unit) || matches(residence)) { return true }
        if options.hideMoney && matches(money) { return true }
        return options.customTerms.contains { term in
            !term.isEmpty && text.localizedCaseInsensitiveContains(term)
        }
    }
}
