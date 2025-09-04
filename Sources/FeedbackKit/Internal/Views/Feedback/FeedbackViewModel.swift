//
//  FeedbackViewModel.swift
//  FeedbackKit
//
//  Created by Damien Dorizy on 03/09/2025.
//

import SwiftUI

internal struct FeedbackViewConfiguration<Header: View> {
    let reactionsTitle: String?
    let toastTitle: String?
    @ViewBuilder var headerBackground: (() -> Header)
    
    public init(reactionsTitle: String? = nil, toastTitle: String? = nil, headerBackground: @escaping () -> Header) {
        self.reactionsTitle = reactionsTitle
        self.toastTitle = toastTitle
        self.headerBackground = headerBackground
    }
}

/// A builder class for configuring the appearance and behavior of feedback interfaces.
///
/// This builder provides a fluent API for customizing various aspects of the feedback collection interface,
/// including header backgrounds, titles, and other visual elements.
public class FeedbackViewConfigurationBuilder<Header: View> {
    private var reactionsTitle: String?
    private var toastTitle: String?
    var headerBackground: (() -> Header)

    /// Creates a new builder instance with default configuration values.
    ///
    /// - Parameter headerBackground: A closure that returns the header background view. Defaults to `EmptyView()`.
    public init(headerBackground: @escaping () -> Header = { EmptyView() }) {
        self.headerBackground = headerBackground
    }
    
    /// Sets the header background view for the feedback interface.
    ///
    /// - Parameter headerBackground: A closure that returns a SwiftUI view to be used as the header background.
    /// - Returns: The builder instance for method chaining.
    ///
    /// Example:
    /// ```swift
    /// .headerBackground {
    ///     LinearGradient(colors: [.blue, .purple], startPoint: .top, endPoint: .bottom)
    ///         .frame(height: 300)
    /// }
    /// ```
    @discardableResult
    public func headerBackground(_ headerBackground: @escaping (() -> Header)) -> FeedbackViewConfigurationBuilder {
        self.headerBackground = headerBackground
        return self
    }

    /// Sets the title text displayed above the reactions picker.
    ///
    /// - Parameter reactionsTitle: The title text to display above the emoji reactions section.
    /// - Returns: The builder instance for method chaining.
    ///
    /// Example:
    /// ```swift
    /// .reactionsTitle("How do you feel about this feature?")
    /// ```
    @discardableResult
    public func reactionsTitle(_ reactionsTitle: String) -> FeedbackViewConfigurationBuilder {
        self.reactionsTitle = reactionsTitle
        return self
    }
    
    /// Sets the title text displayed in the toast notification.
    ///
    /// - Parameter toastTitle: The title text to display in the compact toast notification.
    /// - Returns: The builder instance for method chaining.
    ///
    /// Example:
    /// ```swift
    /// .toastTitle("Share your thoughts")
    /// ```
    @discardableResult
    public func toastTitle(_ toastTitle: String) -> FeedbackViewConfigurationBuilder {
        self.toastTitle = toastTitle
        return self
    }
    
    internal func build() -> FeedbackViewConfiguration<Header> {
        return FeedbackViewConfiguration(reactionsTitle: reactionsTitle, toastTitle: toastTitle, headerBackground: headerBackground)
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
