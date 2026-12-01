import AppKit
import SwiftUI

struct DemoPreview: View {
    @EnvironmentObject private var capture: CaptureController

    private var mask: Int {
        (capture.hideEmails ? 1 : 0)
        | (capture.hideNumbers ? 2 : 0)
        | (capture.hideAddresses ? 4 : 0)
        | (capture.hideMoney ? 8 : 0)
    }

    var body: some View {
        Group {
            if let url = Bundle.main.url(forResource: "demo-\(mask)", withExtension: "png"),
               let image = NSImage(contentsOf: url) {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFit()
                    .accessibilityLabel("Fictional inbox with selected details hidden")
            } else {
                ContentUnavailableView("Demo unavailable", systemImage: "doc.text")
            }
        }
    }
}
