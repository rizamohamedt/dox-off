import AppKit
import SwiftUI

struct StudioView: View {
    @EnvironmentObject private var capture: CaptureController
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 30) {
            VStack(alignment: .leading, spacing: 8) {
                SectionLabel(title: "STUDIO")
                Text("Share without the slip.")
                    .font(.custom("Instrument Serif", size: 60))
                    .foregroundStyle(Palette.ink)
                Text("Pick what to show. Dox Off makes a separate view with matching details covered.")
                    .font(.system(size: 15))
                    .foregroundStyle(Palette.muted)
            }

            HStack(alignment: .top, spacing: 30) {
                VStack(alignment: .leading, spacing: 20) {
                    Surface {
                        VStack(alignment: .leading, spacing: 17) {
                            SectionLabel(title: "YOUR SOURCE")
                            Text(capture.hasSource ? capture.sourceName : "Nothing selected yet")
                                .font(.system(size: 19, weight: .semibold))
                                .lineLimit(2)
                            PrimaryButton(
                                title: primaryTitle,
                                icon: capture.isCapturing ? "stop.fill" : (capture.hasSource ? "arrow.up.right" : "rectangle.on.rectangle")
                            ) {
                                primaryAction()
                            }
                            if capture.hasSource && !capture.isCapturing {
                                Button("Change source") { capture.chooseWindow() }
                                    .buttonStyle(.plain)
                                    .font(.system(size: 13, weight: .medium))
                                    .frame(minHeight: 44)
                                    .padding(.horizontal, 14)
                                    .modifier(LiquidPanel(radius: 14))
                            }
                            Text(capture.status)
                                .font(.system(size: 12))
                                .foregroundStyle(capture.hasError ? Color.red : Palette.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Never share the original screen or source window. Only Safe View has black bars.")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Palette.ink)
                        if !capture.sharingMessage.isEmpty {
                            Text(capture.sharingMessage)
                                .font(.system(size: 12))
                                .foregroundStyle(Palette.muted)
                        }
                        if capture.firstFrameReady {
                            Button("Offer Safe View to call again") {
                                Task { await SafeShare.offer(using: openWindow, capture: capture) }
                            }
                            .frame(minHeight: 44)
                            .accessibilityLabel("Offer Safe View to current call again")
                        }
                        if capture.isDisplaySource {
                            Text("For an entire display, move Safe View to another monitor to prevent a mirror loop.")
                                .font(.system(size: 12))
                                .foregroundStyle(Palette.muted)
                        }
                    }
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(width: 315)

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(capture.frame == nil ? "Sample preview" : "Safe View ready")
                            .font(.system(size: 15, weight: .semibold))
                        Spacer()
                        if capture.isCapturing {
                            Button("Open Safe View") { openWindow(id: "safeView") }
                                .font(.system(size: 12))
                        }
                    }
                    Group {
                        if let frame = capture.frame {
                            Image(nsImage: frame)
                                .resizable()
                                .interpolation(.none)
                                .scaledToFit()
                                .accessibilityLabel("Redacted live preview")
                        } else {
                            DemoPreview()
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(9)
                    .modifier(LiquidPanel(radius: 20))
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Palette.line))
                    Text(capture.frame == nil ? "Fictional sample. Change the rules in Settings to update it." : "Only the separate Safe View window should be shared.")
                        .font(.system(size: 12))
                        .foregroundStyle(Palette.muted)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var primaryTitle: String {
        if capture.isChoosingWindow { return "Cancel picker" }
        if capture.isCapturing { return "Stop protection" }
        return capture.hasSource ? "Launch Safe View" : "Choose what to share"
    }

    private func primaryAction() {
        if capture.isChoosingWindow {
            capture.cancelPicker()
        } else if capture.isCapturing {
            Task { await capture.stop() }
        } else if capture.hasSource {
            Task { await capture.start() }
        } else {
            capture.chooseWindow()
        }
    }
}
