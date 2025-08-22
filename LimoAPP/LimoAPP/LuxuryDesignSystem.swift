import SwiftUI

// MARK: - Luxury Color Palette
struct LuxuryColors {
    // Primary Colors
    static let deepBlack = Color(red: 0.05, green: 0.05, blue: 0.05)
    static let richBlack = Color(red: 0.08, green: 0.08, blue: 0.08)
    static let charcoal = Color(red: 0.15, green: 0.15, blue: 0.15)
    
    // Gold Accents
    static let gold = Color(red: 0.85, green: 0.65, blue: 0.13)
    static let lightGold = Color(red: 0.95, green: 0.80, blue: 0.30)
    static let darkGold = Color(red: 0.70, green: 0.52, blue: 0.10)
    
    // Platinum Highlights
    static let platinum = Color(red: 0.90, green: 0.90, blue: 0.90)
    static let silver = Color(red: 0.75, green: 0.75, blue: 0.75)
    static let lightSilver = Color(red: 0.85, green: 0.85, blue: 0.85)
    static let onyx = Color(red: 0.12, green: 0.12, blue: 0.12)
    
    // Glass Effects
    static let glassWhite = Color.white.opacity(0.1)
    static let glassBlack = Color.black.opacity(0.3)
    static let glassBorder = Color.white.opacity(0.2)
    
    // Status Colors
    static let success = Color(red: 0.20, green: 0.78, blue: 0.35)
    static let warning = Color(red: 0.95, green: 0.77, blue: 0.06)
    static let error = Color(red: 0.96, green: 0.26, blue: 0.21)
}

// MARK: - Typography System
struct LuxuryFonts {
    // Headings
    static let largeTitle = Font.system(size: 34, weight: .thin, design: .default)
    static let title1 = Font.system(size: 28, weight: .ultraLight, design: .default)
    static let title2 = Font.system(size: 22, weight: .thin, design: .default)
    static let title3 = Font.system(size: 20, weight: .light, design: .default)
    
    // Body Text
    static let body = Font.system(size: 17, weight: .light, design: .default)
    static let bodyBold = Font.system(size: 17, weight: .regular, design: .default)
    static let callout = Font.system(size: 16, weight: .light, design: .default)
    static let headline = Font.system(size: 17, weight: .semibold, design: .default)
    
    // Small Text
    static let subheadline = Font.system(size: 15, weight: .light, design: .default)
    static let footnote = Font.system(size: 13, weight: .light, design: .default)
    static let caption = Font.system(size: 12, weight: .light, design: .default)
    
    // Custom Luxury Fonts
    static let elegantDisplay = Font.system(size: 32, weight: .thin, design: .serif)
    static let luxuryButton = Font.system(size: 18, weight: .medium, design: .default)
}

// MARK: - Luxury Gradients
struct LuxuryGradients {
    static let goldGradient = LinearGradient(
        colors: [LuxuryColors.lightGold, LuxuryColors.darkGold],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let blackGradient = LinearGradient(
        colors: [LuxuryColors.richBlack, LuxuryColors.deepBlack],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let glassGradient = LinearGradient(
        colors: [LuxuryColors.glassWhite, LuxuryColors.glassBlack],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let premiumOverlay = LinearGradient(
        colors: [Color.clear, LuxuryColors.deepBlack.opacity(0.7)],
        startPoint: .top,
        endPoint: .bottom
    )
}

// MARK: - Luxury Button Styles
struct LuxuryButtonStyle: ButtonStyle {
    let variant: Variant
    let size: Size
    
    enum Variant {
        case primary
        case secondary
        case ghost
    }
    
    enum Size {
        case small
        case medium
        case large
        
        var padding: EdgeInsets {
            switch self {
            case .small: return EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16)
            case .medium: return EdgeInsets(top: 12, leading: 24, bottom: 12, trailing: 24)
            case .large: return EdgeInsets(top: 16, leading: 32, bottom: 16, trailing: 32)
            }
        }
        
        var cornerRadius: CGFloat {
            switch self {
            case .small: return 8
            case .medium: return 12
            case .large: return 16
            }
        }
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(LuxuryFonts.luxuryButton)
            .foregroundColor(foregroundColor)
            .padding(size.padding)
            .background(backgroundView)
            .cornerRadius(size.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: size.cornerRadius)
                    .stroke(borderColor, lineWidth: variant == .ghost ? 1 : 0)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .animation(.easeInOut(duration: 0.2), value: configuration.isPressed)
    }
    
    private var backgroundView: some View {
        Group {
            switch variant {
            case .primary:
                LuxuryGradients.goldGradient
            case .secondary:
                LuxuryGradients.glassGradient
            case .ghost:
                Color.clear
            }
        }
    }
    
    private var foregroundColor: Color {
        switch variant {
        case .primary: return LuxuryColors.deepBlack
        case .secondary, .ghost: return LuxuryColors.platinum
        }
    }
    
    private var borderColor: Color {
        variant == .ghost ? LuxuryColors.glassBorder : Color.clear
    }
}

// MARK: - Glass Card Style
struct LuxuryCardStyle: ViewModifier {
    let variant: Variant
    
    enum Variant {
        case subtle
        case prominent
        case elevated
    }
    
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(LuxuryGradients.glassGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(LuxuryColors.glassBorder, lineWidth: 1)
                    )
            )
            .shadow(
                color: shadowColor,
                radius: shadowRadius,
                x: 0,
                y: shadowOffset
            )
    }
    
    private var shadowColor: Color {
        switch variant {
        case .subtle: return Color.black.opacity(0.1)
        case .prominent: return Color.black.opacity(0.2)
        case .elevated: return Color.black.opacity(0.3)
        }
    }
    
    private var shadowRadius: CGFloat {
        switch variant {
        case .subtle: return 5
        case .prominent: return 10
        case .elevated: return 20
        }
    }
    
    private var shadowOffset: CGFloat {
        switch variant {
        case .subtle: return 2
        case .prominent: return 4
        case .elevated: return 8
        }
    }
}

// MARK: - Convenience Extensions
extension View {
    func luxuryCard(variant: LuxuryCardStyle.Variant = .subtle) -> some View {
        self.modifier(LuxuryCardStyle(variant: variant))
    }
    
    func luxuryButton(variant: LuxuryButtonStyle.Variant = .primary, size: LuxuryButtonStyle.Size = .medium) -> some View {
        self.buttonStyle(LuxuryButtonStyle(variant: variant, size: size))
    }
}

// MARK: - Custom Haptic Feedback
class LuxuryHaptics {
    static func light() {
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
    }
    
    static func medium() {
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
    
    static func success() {
        let notificationFeedback = UINotificationFeedbackGenerator()
        notificationFeedback.notificationOccurred(.success)
    }
    
    static func error() {
        let notificationFeedback = UINotificationFeedbackGenerator()
        notificationFeedback.notificationOccurred(.error)
    }
}