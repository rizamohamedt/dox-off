import AppKit
import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var capture: CaptureController
    @Environment(\.openWindow) private var openWindow
    @StateObject private var launchAtLogin = LaunchAtLogin()
    @AppStorage("DoxOff.onboardingComplete") private var onboardingComplete = false
    @State private var showsSettings = false

    var body: some View {
        Group {
            if onboardingComplete { appWindow }
            else { OnboardingView { onboardingComplete = true } }
        }
        .background(Palette.canvas)
        .preferredColorScheme(.light)
        .onChange(of: capture.firstFrameReady) { _, ready in
            guard ready, capture.claimShareOffer() else { return }
            Task { await SafeShare.offer(using: openWindow, capture: capture) }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            launchAtLogin.refresh()
        }
    }

    private var appWindow: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Brand()
                Spacer()
                navButton("Studio", icon: "rectangle.on.rectangle", selected: !showsSettings) { showsSettings = false }
                navButton("Settings", icon: "slider.horizontal.3", selected: showsSettings) { showsSettings = true }
                Circle().fill(capture.firstFrameReady ? Color.green : Palette.line).frame(width: 8, height: 8)
                    .padding(.leading, 14)
                    .accessibilityLabel(capture.firstFrameReady ? "Safe View ready; check meeting share" : "Safe View off")
            }
            .padding(.horizontal, 32)
            .padding(.vertical, 16)
            .background(Color(red: 0.97, green: 0.98, blue: 0.99))
            Rectangle().fill(Palette.line).frame(height: 1)
            ScrollView {
                Group {
                    if showsSettings {
                        SettingsView(launchAtLogin: launchAtLogin) { onboardingComplete = false }
                    } else {
                        StudioView()
                    }
                }
                .frame(maxWidth: 1100)
                .frame(maxWidth: .infinity)
                .padding(40)
            }
        }
    }

    private func navButton(_ title: String, icon: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.system(size: 14, weight: selected ? .semibold : .medium))
                .foregroundStyle(selected ? Palette.ink : Palette.muted)
                .frame(minHeight: 44)
                .padding(.horizontal, 16)
                .modifier(LiquidPanel(radius: 14))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}
