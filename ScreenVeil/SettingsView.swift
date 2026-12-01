import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var capture: CaptureController
    @ObservedObject var launchAtLogin: LaunchAtLogin
    let restartTour: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 8) {
                SectionLabel(title: "SETTINGS")
                Text("What stays private.")
                    .font(.custom("Instrument Serif", size: 58))
                    .foregroundStyle(Palette.ink)
                Text("Your rules live on this Mac. Changes take effect on the next launch of Safe View.")
                    .font(.system(size: 14))
                    .foregroundStyle(Palette.muted)
            }

            Surface {
                VStack(alignment: .leading, spacing: 2) {
                    SectionLabel(title: "COVER THESE DETAILS")
                    rule("Email addresses", icon: "envelope", value: $capture.hideEmails)
                    rule("Phone numbers and long IDs", icon: "number", value: $capture.hideNumbers)
                    rule("Street addresses and units", icon: "house", value: $capture.hideAddresses)
                    rule("Money amounts", icon: "creditcard", value: $capture.hideMoney)
                    Divider().padding(.vertical, 10)
                    Text("Words and phrases")
                        .font(.system(size: 14, weight: .semibold))
                    TextField("Names or other details, separated by commas", text: $capture.customTerms)
                        .textFieldStyle(.roundedBorder)
                        .frame(minHeight: 44)
                    Text("OCR can miss text. Check Safe View before sharing.")
                        .font(.system(size: 12))
                        .foregroundStyle(Palette.muted)
                        .padding(.top, 6)
                }
                .disabled(capture.isCapturing)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: 760, alignment: .leading)

            HStack(alignment: .top, spacing: 20) {
                Surface {
                    VStack(alignment: .leading, spacing: 16) {
                        SectionLabel(title: "ON YOUR MAC")
                        Toggle("Launch at login", isOn: Binding(
                            get: { launchAtLogin.enabled },
                            set: { launchAtLogin.setEnabled($0) }
                        ))
                        .toggleStyle(.switch)
                        .frame(minHeight: 44)
                        Text("Frames are processed locally, never saved or uploaded.")
                            .font(.system(size: 12))
                            .foregroundStyle(Palette.muted)
                        if let error = launchAtLogin.errorMessage {
                            Text(error).font(.system(size: 12)).foregroundStyle(.red)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                Surface {
                    VStack(alignment: .leading, spacing: 16) {
                        SectionLabel(title: "GETTING STARTED")
                        Text("Need a quick refresher?")
                            .font(.system(size: 15, weight: .semibold))
                        Button("Replay the tour", action: restartTour)
                            .buttonStyle(.plain)
                            .font(.system(size: 13, weight: .semibold))
                            .frame(minHeight: 44)
                            .padding(.horizontal, 14)
                            .modifier(LiquidPanel(radius: 14))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    private func rule(_ title: String, icon: String, value: Binding<Bool>) -> some View {
        HStack(spacing: 14) {
            Label(title, systemImage: icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Palette.ink)
            Spacer()
            Toggle(title, isOn: value)
                .labelsHidden()
                .toggleStyle(.switch)
                .tint(Palette.accent)
        }
        .frame(minHeight: 53)
        .overlay(alignment: .bottom) { Palette.line.frame(height: 1) }
    }
}
