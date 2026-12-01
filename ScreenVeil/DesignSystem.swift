import SwiftUI
import AppKit

enum Palette {
    static let canvas = Color.white
    static let ink = Color(red: 0.14, green: 0.14, blue: 0.13)
    static let muted = Color(red: 0.45, green: 0.45, blue: 0.43)
    static let accent = Color(red: 0.27, green: 0.48, blue: 0.70)
    static let pale = Color(red: 0.89, green: 0.94, blue: 0.99)
    static let line = Color(red: 0.87, green: 0.89, blue: 0.92)
}

struct LiquidPanel: ViewModifier {
    let radius: CGFloat
    func body(content: Content) -> some View {
        if #available(macOS 26.0, *) {
            content.glassEffect(.regular, in: RoundedRectangle(cornerRadius: radius))
        } else {
            content.background(.regularMaterial, in: RoundedRectangle(cornerRadius: radius))
        }
    }
}

struct LiquidButton: ViewModifier {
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

struct Brand: View {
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

struct PrimaryButton: View {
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

struct Surface<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View {
        content
            .padding(22)
            .modifier(LiquidPanel(radius: 22))
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(Palette.line.opacity(0.65)))
    }
}


struct SectionLabel: View {
    let title: String
    var body: some View {
        Text(title)
            .font(.system(size: 10, weight: .bold))
            .tracking(1.7)
            .foregroundStyle(Palette.accent)
    }
}
