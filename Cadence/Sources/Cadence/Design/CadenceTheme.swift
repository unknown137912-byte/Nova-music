import SwiftUI

enum CadenceTheme {
    static let cornerRadius: CGFloat = 18
    static let compactCornerRadius: CGFloat = 12
    static let contentMaxWidth: CGFloat = 1_480
}

extension Color {
    static let cadenceCanvas = Color(red: 0.055, green: 0.06, blue: 0.085)
    static let cadenceSurface = Color(red: 0.095, green: 0.105, blue: 0.145)
    static let cadenceSurfaceRaised = Color(red: 0.14, green: 0.15, blue: 0.20)
    static let cadenceInk = Color.white.opacity(0.94)
    static let cadenceMutedInk = Color.white.opacity(0.60)
    static let cadenceAccent = Color(red: 0.46, green: 0.55, blue: 1.0)
    static let cadenceAccentWarm = Color(red: 1.0, green: 0.49, blue: 0.43)
}

extension ArtworkTone {
    var colors: [Color] {
        switch self {
        case .ember: [.orange, .red.opacity(0.85), .pink.opacity(0.72)]
        case .violet: [.purple, .indigo, .blue.opacity(0.70)]
        case .ocean: [.cyan, .blue.opacity(0.92), .indigo.opacity(0.72)]
        case .moss: [.green, .teal.opacity(0.90), .mint.opacity(0.60)]
        case .rose: [.pink, .red.opacity(0.80), .purple.opacity(0.62)]
        case .gold: [.yellow, .orange.opacity(0.88), .red.opacity(0.60)]
        case .midnight: [.indigo, .black.opacity(0.88), .purple.opacity(0.60)]
        case .cloud: [.gray.opacity(0.96), .blue.opacity(0.62), .mint.opacity(0.52)]
        }
    }
}

struct SurfaceCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(16)
            .background(Color.cadenceSurface.opacity(0.82), in: RoundedRectangle(cornerRadius: CadenceTheme.cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: CadenceTheme.cornerRadius, style: .continuous)
                    .strokeBorder(.white.opacity(0.075), lineWidth: 1)
            }
    }
}

struct PrimaryActionButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.cadenceAccent.opacity(configuration.isPressed ? 0.72 : 1), in: Capsule())
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.16), value: configuration.isPressed)
    }
}

struct CircularControlStyle: ButtonStyle {
    var prominent = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(prominent ? Color.cadenceCanvas : Color.cadenceInk)
            .frame(width: prominent ? 44 : 36, height: prominent ? 44 : 36)
            .background(prominent ? Color.cadenceInk : Color.white.opacity(configuration.isPressed ? 0.16 : 0.09), in: Circle())
            .scaleEffect(configuration.isPressed ? 0.93 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
