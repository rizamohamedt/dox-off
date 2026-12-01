import SwiftUI
import CoreText

@main
struct ScreenVeilApp: App {
    @StateObject private var capture = CaptureController()

    init() {
        if let font = Bundle.main.url(forResource: "InstrumentSerif-Regular", withExtension: "ttf") {
            CTFontManagerRegisterFontsForURL(font as CFURL, .process, nil)
        }
    }

    var body: some Scene {
        WindowGroup("Dox Off", id: "main") {
            ContentView()
                .environmentObject(capture)
                .frame(minWidth: 1100, minHeight: 680)
        }
        .windowStyle(.titleBar)

        Window("Safe View", id: "safeView") {
            SafeView()
                .environmentObject(capture)
                .frame(minWidth: 640, minHeight: 400)
        }
        .defaultSize(width: 900, height: 600)

        MenuBarExtra("Dox Off", systemImage: "line.3.horizontal") {
            MenuControls()
                .environmentObject(capture)
        }
    }
}

private struct SafeView: View {
    @EnvironmentObject private var capture: CaptureController
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        ZStack {
            Color.black
            if let frame = capture.frame {
                Image(nsImage: frame)
                    .resizable()
                    .interpolation(.none)
                    .scaledToFit()
                    .accessibilityLabel("Redacted view of selected window")
            } else {
                Text(capture.isCapturing ? "Checking the first frame…" : "Protection is off")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
        .onAppear {
            if !capture.isCapturing { openWindow(id: "main") }
        }
    }
}

private struct MenuControls: View {
    @EnvironmentObject private var capture: CaptureController
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Text(capture.isCapturing ? "Protecting \(capture.sourceName)" : "Protection is off")
        Button(capture.isChoosingWindow ? "Cancel picker" : "Choose window or display…") {
            if capture.isChoosingWindow {
                capture.cancelPicker()
            } else {
                Task {
                    if capture.isCapturing { await capture.stop() }
                    capture.chooseWindow()
                }
            }
        }
        if capture.hasSource {
            Button(capture.isCapturing ? "Stop protection" : "Resume protection") {
                Task {
                    if capture.isCapturing { await capture.stop() }
                    else { await capture.start() }
                }
            }
        }
        Button("Show Safe View") { openWindow(id: "safeView") }
            .disabled(!capture.isCapturing)
        Button("Offer Safe View to call") {
            Task { await SafeShare.offer(using: openWindow, capture: capture) }
        }
        .disabled(!capture.firstFrameReady)
        Divider()
        Button("Open Dox Off") { openWindow(id: "main") }
        .onChange(of: capture.isCapturing) { _, active in
            if active { openWindow(id: "safeView") }
        }
    }
}
