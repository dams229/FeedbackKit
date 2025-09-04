//
//  ReactionsPickerView.swift
//  FeedbackKit
//
//  Created by Damien Dorizy on 02/09/2025.
//

import SwiftUI

struct Reaction: Identifiable, Hashable {
    var id: String { emoji }
    
    let emoji: String
    let text: String
    
    init(_ emoji: String, _ text: String) {
        self.emoji = emoji
        self.text = text
    }
}

struct ReactionsPickerView: View {
    
    let reactions: [Reaction] = [
        .init("🥱", "Boring"),
        .init("😒", "Inaccurate"),
        .init("🤨", "Useless"),
        .init("🤔", "Just testing"),
        .init("😄", "Fun"),
        .init("🤯", "Accurate"),
        .init("❤️", "Love")
    ]
    
    @ObservedObject private var viewModel: ReactionsPickerViewModel
    
    var onReactionsChange: (_ count: Int) -> Void
    
    init(viewModel: ReactionsPickerViewModel, onReactionsChange: @escaping (_ count: Int) -> Void) {
        self.viewModel = viewModel
        self.onReactionsChange = onReactionsChange
    }
    
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 4)

    var body: some View {
        let rows = reactions.chunked(into: 4)
        GeometryReader { proxy in
            VStack(spacing: 10) {
                ForEach(rows.indices, id: \.self) { rowIndex in
                    HStack(spacing: 0) {
                        ForEach(rows[rowIndex]) { reaction in
                            makeReaction(reaction)
                                .frame(width: proxy.size.width / 4)
                                .onTapGesture {
                                    withAnimation(.snappy(duration: 0.2)) {
                                        if viewModel.selectedReactions.contains(reaction.emoji) {
                                            viewModel.selectedReactions.remove(reaction.emoji)
                                        } else {
                                            viewModel.selectedReactions.insert(reaction.emoji)
                                        }
                                        onReactionsChange(viewModel.selectedReactions.count)
                                    }
                                }
                        }
                    }
                }
            }
            .backport.sensoryFeedback(.selection, trigger: viewModel.selectedReactions)
        }
        .frame(height: CGFloat(70 * rows.count + 10 * (rows.count - 1)))
    }
    
    @ViewBuilder
    private func makeReaction(_ reaction: Reaction) -> some View {
        VStack(spacing: 2) {
            ZStack {
                if viewModel.selectedReactions.contains(reaction.emoji) {
                    Circle()
                        .frame(width: 54)
                        .foregroundStyle(Color.accentColor)
                        .transition(.opacity.combined(with: .scale(scale: 0.8)))
                } else {
                    Circle()
                        .frame(width: 54)
                        .foregroundStyle(Color.surfaceNeutralTertiary)
                }
                Text(reaction.emoji)
                    .font(.system(size: 30))
            }
            Text(reaction.text)
                .font(.caption)
                .foregroundStyle(Color.textSecondary)
        }
        .fixedSize(horizontal: true, vertical: true)
    }
}

#Preview {
    ZStack {
        Color.white.edgesIgnoringSafeArea(.all)
        ReactionsPickerView(viewModel: ReactionsPickerViewModel(), onReactionsChange: { _ in })
            .padding(.horizontal, 40)
    }
}
