//
//  Backport.swift
//  FeedbackKit
//
//  Created by Damien Dorizy on 03/09/2025.
//

import SwiftUI

struct Backport<Content> {
    public let content: Content

    public init(_ content: Content) {
        self.content = content
    }
}

extension View {
    var backport: Backport<Self> { Backport(self) }
}

enum SensoryFeedbackType {
    case selection
    case success

    @available(iOS 17, *)
    var sensoryFeedback: SensoryFeedback {
        switch self {
        case .selection: return .selection
        case .success: return .success
        }
    }
}

extension Backport where Content: View {
        
    @ViewBuilder
    func sensoryFeedback<T>(_ type: SensoryFeedbackType, trigger: T) -> some View where T : Equatable {
        if #available(iOS 17, *) {
            content.sensoryFeedback(type.sensoryFeedback, trigger: trigger)
        } else {
            content
        }
    }

}
