import SwiftUI

extension Color {
    // Primary colors (blue)
    static let primary50 = Color(red: 0.94, green: 0.96, blue: 1.0)
    static let primary100 = Color(red: 0.86, green: 0.92, blue: 1.0)
    static let primary200 = Color(red: 0.75, green: 0.86, blue: 1.0)
    static let primary300 = Color(red: 0.58, green: 0.77, blue: 0.99)
    static let primary400 = Color(red: 0.38, green: 0.65, blue: 0.98)
    static let primary500 = Color(red: 0.23, green: 0.51, blue: 0.96)
    static let primary600 = Color(red: 0.15, green: 0.39, blue: 0.92)
    static let primary700 = Color(red: 0.11, green: 0.31, blue: 0.85)
    static let primary800 = Color(red: 0.12, green: 0.25, blue: 0.69)
    static let primary900 = Color(red: 0.12, green: 0.23, blue: 0.54)

    // Secondary colors (slate)
    static let secondary50 = Color(red: 0.97, green: 0.98, blue: 0.99)
    static let secondary100 = Color(red: 0.95, green: 0.96, blue: 0.97)
    static let secondary200 = Color(red: 0.89, green: 0.91, blue: 0.94)
    static let secondary300 = Color(red: 0.80, green: 0.84, blue: 0.88)
    static let secondary400 = Color(red: 0.58, green: 0.64, blue: 0.72)
    static let secondary500 = Color(red: 0.39, green: 0.45, blue: 0.55)
    static let secondary600 = Color(red: 0.28, green: 0.33, blue: 0.41)
    static let secondary700 = Color(red: 0.20, green: 0.25, blue: 0.33)
    static let secondary800 = Color(red: 0.12, green: 0.16, blue: 0.23)
    static let secondary900 = Color(red: 0.06, green: 0.09, blue: 0.16)

    // Status colors
    static let success = Color(red: 0.13, green: 0.77, blue: 0.37)
    static let warning = Color(red: 0.96, green: 0.62, blue: 0.04)
    static let error = Color(red: 0.94, green: 0.27, blue: 0.27)
}

struct AppButtonStyle: ButtonStyle {
    var isPrimary: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(isPrimary ? Color.primary600 : Color.secondary100)
            .foregroundColor(isPrimary ? .white : Color.secondary700)
            .cornerRadius(12)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardStyle())
    }
}
