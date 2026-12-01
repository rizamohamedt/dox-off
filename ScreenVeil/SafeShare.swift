import SwiftUI

@MainActor
enum SafeShare {
    static func offer(using openWindow: OpenWindowAction, capture: CaptureController) async {
        guard capture.firstFrameReady else { return }
        if #available(macOS 15.0, *) {
            do {
                try await openWindow(id: "safeView", sharingBehavior: .required)
                guard capture.firstFrameReady else { return }
                capture.sharingMessage = "Safe View was offered to your call. Check the outgoing preview and stop any earlier screen share."
                return
            } catch {
                // Only an app with an available ScreenCaptureKit sharing session can accept this offer.
            }
        }
        guard capture.firstFrameReady else { return }
        openWindow(id: "safeView")
        capture.sharingMessage = "Direct sharing is unavailable in this call. Stop your current share, then select Dox Off Safe View as a window in the meeting app."
    }
}
