//
//  Theme.swift
//  RemindMe
//

import SwiftUI

/// Central style tokens. Keeping the palette small and consistent
/// helps reduce visual noise - good for ADHD-friendly UI.
enum Theme {
    static let accent = Color(red: 0.56, green: 0.44, blue: 0.95)
    static let background = Color(red: 0.07, green: 0.08, blue: 0.12)
    static let card = Color(red: 0.12, green: 0.13, blue: 0.18)
    static let cardElevated = Color(red: 0.16, green: 0.17, blue: 0.23)
    static let text = Color.white
    static let subtleText = Color.white.opacity(0.65)
    static let divider = Color.white.opacity(0.08)

    static let success = Color(red: 0.42, green: 0.88, blue: 0.55)
    static let warning = Color(red: 1.00, green: 0.72, blue: 0.30)
    static let danger  = Color(red: 1.00, green: 0.36, blue: 0.44)

    static let cornerRadius: CGFloat = 18
    static let bigRadius: CGFloat = 28
}

/// Rounded card container used across list rows & sheets.
struct CardBackground: ViewModifier {
    var color: Color = Theme.card
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                    .fill(color)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                    .stroke(Theme.divider, lineWidth: 1)
            )
    }
}

extension View {
    func cardStyle(_ color: Color = Theme.card) -> some View {
        modifier(CardBackground(color: color))
    }
}
