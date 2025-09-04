//
//  View+Extensions.swift
//  FeedbackKit
//
//  Created by Damien Dorizy on 03/09/2025.
//

import SwiftUI
import Combine

extension View {
    var keyboardPublisher: AnyPublisher<Bool, Never> {
        Publishers
            .Merge(
                NotificationCenter
                    .default
                    .publisher(for: UIResponder.keyboardWillShowNotification)
                    .map { _ in true },
                NotificationCenter
                    .default
                    .publisher(for: UIResponder.keyboardWillHideNotification)
                    .map { _ in false })
            .eraseToAnyPublisher()
    }
    
    func scrollOffsetY(in coordinateSpace: CoordinateSpace = .named(CoordinateSpace.scroll), onChange: @escaping (CGFloat) -> Void) -> some View {
        background(
            GeometryReader { proxy in
                let offset = -proxy.frame(in: coordinateSpace).origin.y
                Color.clear.preference(key: ScrollViewOffsetPreferenceKey.self,
                                       value: offset)
            }
        )
        .onPreferenceChange(ScrollViewOffsetPreferenceKey.self, perform: onChange)
    }
    
    func size(onChange: @escaping (CGSize) -> Void) -> some View {
        background(
            GeometryReader { geometryProxy in
                Color.clear
                    .preference(key: SizePreferenceKey.self, value: geometryProxy.size)
            }
        )
        .onPreferenceChange(SizePreferenceKey.self, perform: onChange)
    }
}

extension CoordinateSpace {
    static let scroll = "scroll"
}

private struct ScrollViewOffsetPreferenceKey: PreferenceKey {
    typealias Value = CGFloat
    nonisolated(unsafe) static var defaultValue = CGFloat.zero
    static func reduce(value: inout Value, nextValue: () -> Value) {
        value += nextValue()
    }
}

private struct SizePreferenceKey: PreferenceKey {
    nonisolated(unsafe) static var defaultValue: CGSize = .zero
    static func reduce(value: inout CGSize, nextValue: () -> CGSize) {}
}
