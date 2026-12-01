import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var capture: CaptureController
    @State private var step = 0
    let onComplete: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Brand()
                    Spacer()
                    SectionLabel(title: "0\(step + 1) / 02")
                }
                .padding(.top, 56)
                Spacer(minLength: 20)
                Text(step == 0 ? "A little less\noversharing." : "Choose what\ndisappears.")
                    .font(.custom("Instrument Serif", size: 64))
                    .foregroundStyle(Palette.ink)
                Text(step == 0
                     ? "Dox Off makes a private view of a window or display, so an email or address doesn't slip into your call."
                     : "Cover the details you care about. Your choices stay on this Mac and update the sample instantly.")
                    .font(.system(size: 15))
                    .foregroundStyle(Palette.muted)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                if step == 1 {
                    VStack(spacing: 0) {
                        rule("Email addresses", value: $capture.hideEmails)
                        rule("Phone numbers and IDs", value: $capture.hideNumbers)
                        rule("Addresses and units", value: $capture.hideAddresses)
                        rule("Money amounts", value: $capture.hideMoney)
                    }
                    .padding(16)
                    .modifier(LiquidPanel(radius: 18))
                }
                Spacer(minLength: 20)
                HStack(spacing: 12) {
                    if step > 0 {
                        Button("Back") { step = 0 }
                            .buttonStyle(.plain)
                            .frame(minWidth: 64, minHeight: 48)
                    }
                    PrimaryButton(title: step == 0 ? "Continue" : "Open studio", icon: "arrow.right") {
                        if step == 0 { step = 1 } else { onComplete() }
                    }
                }
                .padding(.bottom, 42)
            }
            .frame(width: 400, alignment: .leading)
            .padding(.horizontal, 56)
            .background(.white)

            ZStack {
                RadialGradient(colors: [Palette.pale, .white], center: .center, startRadius: 30, endRadius: 520)
                VStack(spacing: 15) {
                    DemoPreview()
                        .padding(9)
                        .modifier(LiquidPanel(radius: 20))
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Palette.line))
                    Text("Fictional sample · updates with your rules")
                        .font(.system(size: 12))
                        .foregroundStyle(Palette.muted)
                }
                .padding(36)
            }
        }
        .frame(minWidth: 900, minHeight: 640)
    }

    private func rule(_ title: String, value: Binding<Bool>) -> some View {
        HStack {
            Text(title).font(.system(size: 13, weight: .medium))
            Spacer()
            Toggle(title, isOn: value)
                .labelsHidden()
                .toggleStyle(.switch)
                .tint(Palette.accent)
        }
        .frame(minHeight: 50)
        .overlay(alignment: .bottom) { Palette.line.frame(height: 1) }
    }
}
