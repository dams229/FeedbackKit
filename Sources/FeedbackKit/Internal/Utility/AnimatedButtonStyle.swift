//
//  AnimatedButtonStyle.swift
//  FeedbackKit
//
//  Created by Damien Dorizy on 03/09/2025.
//

import SwiftUI

struct AnimatedButtonStyle: ButtonStyle {

    init() { }

    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .contentShape(Rectangle())
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

extension Button {
    @MainActor func animatedButton() -> some View {
        buttonStyle(AnimatedButtonStyle())
    }
}
