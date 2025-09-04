//
//  FeedbackViewModel.swift
//  FeedbackKit
//
//  Created by Damien Dorizy on 03/09/2025.
//

import SwiftUI

public struct FeedbackViewConfiguration<Header: View> {
    @ViewBuilder var headerBeackground: (() -> Header)
    
    public init(headerBeackground: @escaping () -> Header = { EmptyView() }) {
        self.headerBeackground = headerBeackground
    }
}

final class FeedbackViewModel<Header: View>: ObservableObject {
    @Published var feedback: String = ""
    @Published var reactionsPickerViewModel: ReactionsPickerViewModel? = ReactionsPickerViewModel()
    
    @Published var showBackground: Bool = false
    @Published var showView: Bool = false
    @Published var feedbackSuccess = false
    
    @Published var hasReactions = false
    
    var displayedView: UIView?
    
    let configuration: FeedbackViewConfiguration<Header>
    let completionHandler: (_ feedbackData: FeedbackData) -> Void
    
    init(configuration: FeedbackViewConfiguration<Header>, completionHandler: @escaping (_: FeedbackData) -> Void) {
        self.configuration = configuration
        self.completionHandler = completionHandler
    }
    
    var canSendFeedback: Bool {
        return !feedback.isEmpty || hasReactions
    }
    
    func showFeedbackView() {
        withAnimation(.easeInOut(duration: 0.2)) {
            showBackground = true
        }
        withAnimation(.bouncy) {
            showView = true
        }
    }
    
    func hide() {
        withAnimation(.easeInOut(duration: 0.3).delay(0.1)) {
            showBackground = false
        }
        withAnimation(.bouncy) {
            showView = false
        }
        
        let displayedView = self.displayedView
        self.displayedView = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { [weak self] in
            displayedView?.removeFromSuperview()
        }
    }
    
    func sendFeedback() {
        completionHandler(FeedbackData(reactions: reactionsPickerViewModel.map { Array($0.selectedReactions) } ?? [],
                                       feedback: feedback))
        feedbackSuccess.toggle()
        hide()
    }
}
