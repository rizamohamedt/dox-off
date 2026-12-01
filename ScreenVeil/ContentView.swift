import SwiftUI
import AppKit

private enum Palette {
    static let canvas = Color.white
    static let ink = Color(red: 0.14, green: 0.14, blue: 0.13)
    static let muted = Color(red: 0.45, green: 0.45, blue: 0.43)
    static let accent = Color(red: 0.27, green: 0.48, blue: 0.70)
    static let pale = Color(red: 0.89, green: 0.94, blue: 0.99)
    static let line = Color(red: 0.87, green: 0.89, blue: 0.92)
}

private struct LiquidPanel: ViewModifier {
    let radius: CGFloat
    func body(content: Content) -> some View {
        if #available(macOS 26.0, *) {
            content.glassEffect(.regular, in: RoundedRectangle(cornerRadius: radius))
        } else {
            content.background(.regularMaterial, in: RoundedRectangle(cornerRadius: radius))
        }
    }
}

private struct LiquidButton: ViewModifier {
    func body(content: Content) -> some View {
        if #available(macOS 26.0, *) {
            content
                .background(LinearGradient(colors: [Color(red: 0.86, green: 0.94, blue: 1), Color(red: 0.72, green: 0.85, blue: 0.96)], startPoint: .top, endPoint: .bottom), in: RoundedRectangle(cornerRadius: 17))
                .glassEffect(.regular.tint(Color(red: 0.77, green: 0.89, blue: 0.99)).interactive(), in: RoundedRectangle(cornerRadius: 17))
        } else {
            content.background(LinearGradient(colors: [Color(red: 0.90, green: 0.96, blue: 1), Color(red: 0.75, green: 0.86, blue: 0.96)], startPoint: .top, endPoint: .bottom), in: RoundedRectangle(cornerRadius: 17))
        }
    }
}

private struct Brand: View {
    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                RoundedRectangle(cornerRadius: 2).fill(Palette.ink).frame(width: 22, height: 5)
                RoundedRectangle(cornerRadius: 2).fill(Palette.ink).frame(width: 16, height: 5)
                RoundedRectangle(cornerRadius: 2).fill(Palette.ink).frame(width: 20, height: 5)
            }
            .frame(width: 38, height: 38)
            .background(.white, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Palette.ink, lineWidth: 2))
            Text("dox off")
                .font(.system(size: 24, weight: .heavy, design: .rounded))
                .tracking(-1.1)
                .foregroundStyle(Palette.ink)
        }
        .accessibilityElement(children: .combine)
    }
}

private struct PrimaryButton: View {
    let title: String
    let icon: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(title)
                Image(systemName: icon)
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Color(red: 0.13, green: 0.28, blue: 0.44))
            .frame(minHeight: 52)
            .padding(.horizontal, 24)
            .modifier(LiquidButton())
            .overlay(RoundedRectangle(cornerRadius: 17).stroke(.white.opacity(0.9), lineWidth: 1.5))
            .shadow(color: Palette.accent.opacity(0.14), radius: 8, y: 5)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}

private struct Surface<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View {
        content
            .padding(22)
            .modifier(LiquidPanel(radius: 22))
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(Palette.line.opacity(0.65)))
    }
}

struct ContentView: View {
    @EnvironmentObject private var capture: CaptureController
    @Environment(\.openWindow) private var openWindow
    @StateObject private var launchAtLogin = LaunchAtLogin()
    @AppStorage("DoxOff.onboardingComplete") private var onboardingComplete = false
    @State private var page: MainPage = .studio
    @State private var step = 0

    private enum MainPage: String, CaseIterable {
        case studio = "Studio"
        case protection = "Protection"
        case settings = "Settings"
        var icon: String {
            switch self {
            case .studio: "rectangle.on.rectangle"
            case .protection: "hand.raised"
            case .settings: "slider.horizontal.3"
            }
        }
    }

    var body: some View {
        Group {
            if onboardingComplete { shell }
            else { onboarding }
        }
        .background(Palette.canvas)
        .preferredColorScheme(.light)
        .onChange(of: capture.isCapturing) { _, isCapturing in
            if isCapturing { openWindow(id: "safeView") }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            launchAtLogin.refresh()
        }
    }

    private var shell: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Brand().padding(.bottom, 42)
                if #available(macOS 26.0, *) {
                    GlassEffectContainer(spacing: 8) {
                        ForEach(MainPage.allCases, id: \.self) { item in navigationButton(item) }
                    }
                } else {
                    ForEach(MainPage.allCases, id: \.self) { item in navigationButton(item) }
                }
                Spacer()
                HStack(spacing: 8) {
                    Circle().fill(capture.isCapturing ? Color.green : Palette.muted).frame(width: 8, height: 8)
                    Text(capture.isCapturing ? "Preview live" : "Preview off")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Palette.muted)
                }
                .padding(.horizontal, 15)
            }
            .padding(24)
            .frame(width: 235)
            .background(Color(red: 0.96, green: 0.975, blue: 0.99))
            Rectangle().fill(Palette.line).frame(width: 1)
            ScrollView {
                Group {
                    switch page {
                    case .studio: studio
                    case .protection: protection
                    case .settings: settings
                    }
                }
                .frame(maxWidth: 1050)
                .frame(maxWidth: .infinity)
                .padding(34)
            }
            .background(Palette.canvas)
        }
    }

    private func navigationButton(_ item: MainPage) -> some View {
        Button { page = item } label: {
            HStack(spacing: 14) {
                Image(systemName: item.icon).frame(width: 20)
                Text(item.rawValue)
                Spacer()
            }
            .font(.system(size: 15, weight: page == item ? .semibold : .medium))
            .foregroundStyle(page == item ? Palette.ink : Palette.muted)
            .padding(.horizontal, 15)
            .frame(height: 48)
            .modifier(LiquidPanel(radius: 14))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.rawValue)
    }

    private var studio: some View {
        VStack(alignment: .leading, spacing: 32) {
            VStack(alignment: .leading, spacing: 8) {
                label("DOX OFF / STUDIO")
                Text("Share the window.\nKeep the secrets.")
                    .font(.custom("Instrument Serif", size: 57))
                    .tracking(-1.5)
                    .foregroundStyle(Palette.ink)
                Text("A private view for the moments you need to show your screen.")
                    .font(.system(size: 14))
                    .foregroundStyle(Palette.muted)
            }
            HStack(alignment: .top, spacing: 32) {
                VStack(alignment: .leading, spacing: 26) {
                    VStack(alignment: .leading, spacing: 13) {
                        label("SOURCE WINDOW")
                        Text(capture.sourceName)
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(Palette.ink)
                            .lineLimit(2)
                        Text("Choose one window or an entire display with the macOS picker.")
                            .font(.system(size: 13))
                            .foregroundStyle(Palette.muted)
                        Button {
                            if capture.isChoosingWindow {
                                capture.cancelPicker()
                            } else {
                                Task { if capture.isCapturing { await capture.stop() }; capture.chooseWindow() }
                            }
                        } label: {
                            Label(capture.isChoosingWindow ? "Cancel picker" : (capture.hasSource ? "Change source" : "Choose source"), systemImage: capture.isChoosingWindow ? "xmark" : "rectangle.on.rectangle")
                                .font(.system(size: 14, weight: .semibold))
                                .frame(minHeight: 48)
                                .padding(.horizontal, 16)
                                .modifier(LiquidPanel(radius: 15))
                        }
                        .buttonStyle(.plain)
                    }
                    Rectangle().fill(Palette.line).frame(height: 1)
                    VStack(alignment: .leading, spacing: 14) {
                        label("SAFE VIEW")
                        Text("Cover it. Then share it.")
                            .font(.custom("Instrument Serif", size: 32))
                            .foregroundStyle(Palette.ink)
                        PrimaryButton(title: capture.isCapturing ? "Stop protection" : "Launch Safe View",
                                      icon: capture.isCapturing ? "stop.fill" : "arrow.up.right") {
                            Task { if capture.isCapturing { await capture.stop() } else { await capture.start() } }
                        }
                        .disabled(!capture.isCapturing && !capture.hasSource)
                        .opacity(!capture.isCapturing && !capture.hasSource ? 0.5 : 1)
                        Text(capture.status)
                            .font(.system(size: 12))
                            .foregroundStyle(capture.hasError ? Color.red : Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 20)
                    Text(capture.isDisplaySource ? "For an entire display, keep Safe View on another monitor to avoid capturing it inside itself. Share Safe View in Discord." : "In Discord, choose the separate Dox Off Safe View window. Check the result before going live.")
                        .font(.system(size: 12))
                        .foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(width: 280, alignment: .leading)
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text(capture.isCapturing ? "Your safe view" : "See how it works")
                            .font(.system(size: 15, weight: .semibold))
                        Spacer()
                        Text(capture.isCapturing ? "LIVE" : "SAMPLE")
                            .font(.system(size: 10, weight: .bold))
                            .tracking(1.2)
                            .foregroundStyle(Palette.muted)
                    }
                    Group {
                        if let frame = capture.frame {
                            Image(nsImage: frame)
                                .resizable()
                                .interpolation(.none)
                                .scaledToFit()
                                .accessibilityLabel("Redacted preview of selected window")
                        } else if let url = Bundle.main.url(forResource: "demo-\(demoMask)", withExtension: "png"),
                                  let screenshot = NSImage(contentsOf: url) {
                            Image(nsImage: screenshot)
                                .resizable()
                                .scaledToFit()
                                .accessibilityLabel("Sample inbox showing the current redaction rules")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(10)
                    .modifier(LiquidPanel(radius: 20))
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Palette.line))
                    Text(capture.isCapturing ? "Only this redacted window is ready to share." : "Sample content. Change the rules in Protection to see them update here.")
                        .font(.system(size: 12))
                        .foregroundStyle(Palette.muted)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var protection: some View {
        VStack(alignment: .leading, spacing: 23) {
            heading(kicker: "YOUR RULES", title: "What stays off screen?", subtitle: "Choose the kinds of text Dox Off should cover. Changes apply when you next start a preview.")
            Surface {
                VStack(alignment: .leading, spacing: 6) {
                    rule("Email addresses", detail: "Personal and work inboxes", icon: "envelope", value: $capture.hideEmails)
                    rule("Phone numbers and long IDs", detail: "Numbers that may identify someone", icon: "number", value: $capture.hideNumbers)
                    rule("Addresses and unit numbers", detail: "Street, apartment and delivery details", icon: "house", value: $capture.hideAddresses)
                    rule("Money amounts", detail: "Balances, payments and prices", icon: "creditcard", value: $capture.hideMoney)
                }
                .disabled(capture.isCapturing)
            }
            Surface {
                VStack(alignment: .leading, spacing: 12) {
                    label("YOUR OWN WORDS")
                    Text("Anything else to hide?")
                        .font(.system(size: 21, weight: .semibold, design: .rounded))
                    TextField("Names, company names, account labels…", text: $capture.customTerms)
                        .textFieldStyle(.roundedBorder)
                        .disabled(capture.isCapturing)
                    Text("Separate words or phrases with commas. These stay on this Mac.")
                        .font(.system(size: 12)).foregroundStyle(Palette.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Text("OCR can miss text. Check the safe view before you share it.")
                .font(.system(size: 12)).foregroundStyle(Palette.muted)
        }
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 23) {
            heading(kicker: "PREFERENCES", title: "Make it yours.", subtitle: "The useful stuff, all in one place.")
            Surface {
                VStack(alignment: .leading, spacing: 18) {
                    label("SYSTEM")
                    HStack(spacing: 14) {
                        Image(systemName: "rectangle.dashed.badge.record")
                            .font(.system(size: 22)).foregroundStyle(Palette.accent).frame(width: 36)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Window source").font(.system(size: 15, weight: .semibold))
                            Text(capture.hasSource ? capture.sourceName : "Choose a window or display with the macOS picker")
                                .font(.system(size: 12)).foregroundStyle(Palette.muted)
                        }
                        Spacer()
                        Button(capture.isChoosingWindow ? "Cancel picker" : "Choose source") {
                            if capture.isChoosingWindow { capture.cancelPicker() }
                            else { capture.chooseWindow() }
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 13, weight: .semibold))
                        .frame(minHeight: 44)
                        .padding(.horizontal, 14)
                        .modifier(LiquidPanel(radius: 14))
                    }
                    Divider()
                    Text("The native picker selects one window or display. Review it before launching Safe View.")
                        .font(.system(size: 12)).foregroundStyle(Palette.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Surface {
                VStack(alignment: .leading, spacing: 17) {
                    label("PRIVACY")
                    settingRow("Processing", value: "On this Mac")
                    Divider()
                    settingRow("Cloud upload", value: "None")
                    Divider()
                    settingRow("History", value: "No frames saved")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Surface {
                VStack(alignment: .leading, spacing: 14) {
                    label("STARTUP")
                    Toggle(isOn: Binding(
                        get: { launchAtLogin.enabled },
                        set: { launchAtLogin.setEnabled($0) }
                    )) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Launch at login").font(.system(size: 15, weight: .semibold))
                            Text("Keep Dox Off in the menu bar, ready when a call starts.")
                                .font(.system(size: 12)).foregroundStyle(Palette.muted)
                        }
                    }
                    .toggleStyle(.switch)
                    if let error = launchAtLogin.errorMessage {
                        Text(error).font(.system(size: 12)).foregroundStyle(Palette.accent)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Surface {
                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        label("GETTING STARTED")
                        Text("Take the tour again")
                            .font(.system(size: 17, weight: .semibold))
                    }
                    Spacer()
                    Button("Restart tour") { step = 0; onboardingComplete = false }
                        .buttonStyle(.plain)
                        .font(.system(size: 13, weight: .semibold))
                        .frame(minHeight: 44)
                        .padding(.horizontal, 14)
                        .modifier(LiquidPanel(radius: 14))
                }
            }
        }
    }

    private var onboarding: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 22) {
                    Brand()
                        .padding(.top, 86)
                        .padding(.bottom, 8)
                    Text(["A little less oversharing.", "Where do secrets slip?", "Choose what disappears.", "Choose your source.", "You're ready to go." ][step])
                        .font(.custom("Instrument Serif", size: 67))
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(["Screen share without the accidental address reveal. Dox Off makes a private view, ready for your call or recording.", "An inbox pops open. A delivery address flashes by. A balance sits in a tab. It only takes a second.", "Pick the details you want covered. Your rules stay on this Mac.", "Choose a window or an entire display with macOS’s native picker. Dox Off opens a redacted view for sharing.", "In Discord, share the Dox Off Safe View window. Your source stays private in the background."][step])
                        .font(.system(size: 16))
                        .foregroundStyle(Palette.muted)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                    if step == 3 {
                        HStack(spacing: 13) {
                            Image(systemName: "rectangle.dashed.badge.record")
                                .font(.system(size: 21))
                                .frame(width: 30)
                            VStack(alignment: .leading, spacing: 4) {
                            Text("Choose a source")
                                    .font(.system(size: 15, weight: .semibold))
                            Text(capture.hasSource ? capture.sourceName : "The macOS picker opens when you click")
                                    .font(.system(size: 12))
                                    .foregroundStyle(Palette.muted)
                            }
                            Spacer()
                            if capture.hasSource {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                            } else {
                                Button(capture.isChoosingWindow ? "Cancel" : "Choose") {
                                    if capture.isChoosingWindow { capture.cancelPicker() }
                                    else { capture.chooseWindow() }
                                }
                                .buttonStyle(.plain)
                                .font(.system(size: 13, weight: .semibold))
                                .frame(minHeight: 44)
                                .padding(.horizontal, 14)
                                .modifier(LiquidPanel(radius: 14))
                            }
                        }
                        .padding(17)
                        .modifier(LiquidPanel(radius: 15))
                        .overlay(RoundedRectangle(cornerRadius: 15).stroke(Palette.line))
                        if capture.hasError {
                            Text(capture.status)
                                .font(.system(size: 11))
                                .foregroundStyle(Palette.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    if step == 2 {
                        VStack(alignment: .leading, spacing: 0) {
                            onboardingRule("Email addresses", value: $capture.hideEmails)
                            onboardingRule("Phone numbers and IDs", value: $capture.hideNumbers)
                            onboardingRule("Street addresses", value: $capture.hideAddresses)
                            onboardingRule("Money amounts", value: $capture.hideMoney)
                        }
                        .frame(maxWidth: 370)
                        .padding(16)
                        .modifier(LiquidPanel(radius: 20))
                    }
                    Spacer()
                    HStack(spacing: 14) {
                        if step > 0 {
                            Button("Back") { step -= 1 }
                                .buttonStyle(.plain)
                                .frame(minWidth: 60, minHeight: 48)
                        }
                        PrimaryButton(title: step == 4 ? "Open the studio" : "Continue", icon: "arrow.right") {
                            if step < 4 { step += 1 }
                            else { onboardingComplete = true }
                        }
                    }
                    .padding(.bottom, 42)
                }
                .frame(maxWidth: 440, alignment: .leading)
                .padding(.leading, 70)
                .padding(.trailing, 30)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .background(.white)
                illustration
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(minWidth: 900, minHeight: 640)
    }

    private var illustration: some View {
        ZStack {
            Color.white
            RadialGradient(colors: [Palette.pale.opacity(0.8), .white], center: .center, startRadius: 40, endRadius: 550)
            VStack(spacing: 18) {
                if let url = Bundle.main.url(forResource: "demo-\(demoMask)", withExtension: "png"),
                   let screenshot = NSImage(contentsOf: url) {
                    Image(nsImage: screenshot)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 610)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(0.85), lineWidth: 2))
                        .padding(8)
                        .modifier(LiquidPanel(radius: 18))
                        .shadow(color: Palette.ink.opacity(0.09), radius: 28, y: 14)
                }
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.shield")
                    Text("Demo inbox · toggles update this view")
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Palette.muted)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .modifier(LiquidPanel(radius: 20))
            }
            .padding(38)
        }
        .clipped()
    }

    private var demoMask: Int {
        (capture.hideEmails ? 1 : 0)
        | (capture.hideNumbers ? 2 : 0)
        | (capture.hideAddresses ? 4 : 0)
        | (capture.hideMoney ? 8 : 0)
    }

    private func label(_ text: String) -> some View {
        Text(text).font(.system(size: 10, weight: .bold)).tracking(1.7).foregroundStyle(Palette.accent)
    }

    private func onboardingRule(_ title: String, value: Binding<Bool>) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Palette.ink)
            Spacer()
            Toggle(title, isOn: value)
                .labelsHidden()
                .toggleStyle(.switch)
                .tint(Palette.accent)
        }
        .frame(minHeight: 54)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    private func heading(kicker: String, title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            label(kicker)
            Text(title).font(.custom("Instrument Serif", size: 50)).foregroundStyle(Palette.ink)
            Text(subtitle).font(.system(size: 14)).foregroundStyle(Palette.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func rule(_ title: String, detail: String, icon: String, value: Binding<Bool>) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.system(size: 17)).frame(width: 30).foregroundStyle(Palette.accent)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(size: 15, weight: .semibold)).foregroundStyle(Palette.ink)
                Text(detail).font(.system(size: 12)).foregroundStyle(Palette.muted)
            }
            Spacer()
            Toggle(title, isOn: value).labelsHidden().toggleStyle(.switch)
        }
        .frame(minHeight: 65)
        .accessibilityElement(children: .combine)
    }

    private func settingRow(_ name: String, value: String) -> some View {
        HStack {
            Text(name).font(.system(size: 14, weight: .medium))
            Spacer()
            Text(value).font(.system(size: 13)).foregroundStyle(Palette.muted)
        }
    }

}
