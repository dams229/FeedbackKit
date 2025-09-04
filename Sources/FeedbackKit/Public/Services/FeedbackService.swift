//
//  FeedbackService.swift
//  FeedbackKit
//
//  Created by Damien Dorizy on 02/09/2025.
//

import UIKit
import SwiftUI

/// A service class that provides methods to display feedback collection interfaces in iOS apps.
/// 
/// FeedbackService offers two presentation modes:
/// - Full-screen modal feedback collection
/// - Toast-style notification that expands to full feedback
public final class FeedbackService {
    let shared = FeedbackService()
    
    private init() {
        
    }
    
    /// Displays a full-screen feedback modal that allows users to provide reactions and text feedback.
    ///
    /// This method presents a modal interface that slides up from the bottom of the screen with a background overlay.
    /// Users can select multiple emoji reactions and optionally provide text feedback.
    ///
    /// - Parameters:
    ///   - configuration: A builder object that configures the feedback interface appearance and behavior
    ///   - completion: A closure that is called when the user submits feedback or dismisses the interface.
    ///     The closure receives a `FeedbackData` object if feedback was submitted, or `nil` if dismissed.
    ///
    /// - Note: This method must be called from the main thread and will automatically handle window management.
    ///
    /// Example:
    /// ```swift
    /// FeedbackService.showFeedback(
    ///     configuration: FeedbackViewConfigurationBuilder()
    ///         .headerBackground {
    ///             LinearGradient(colors: [.blue, .clear], startPoint: .top, endPoint: .bottom)
    ///         }
    /// ) { feedbackData in
    ///     if let feedback = feedbackData {
    ///         print("Reactions: \(feedback.reactions)")
    ///         print("Text: \(feedback.feedback)")
    ///     }
    /// }
    /// ```
    @MainActor
    public static func showFeedback<Header: View>(configuration: FeedbackViewConfigurationBuilder<Header>, completion: @escaping ((_ feedback: FeedbackData?) -> Void)) {
        guard let window = UIApplication.shared.mainWindow else { return }
        let feedbackViewModel = FeedbackViewModel(configuration: configuration.build(), completionHandler: completion)
        let feedbackView = FeedbackView(viewModel: feedbackViewModel)
        
        let viewController = UIHostingController(rootView: feedbackView)
        window.addSubview(viewController.view)
        viewController.view.frame = window.frame
        viewController.view.backgroundColor = .clear

        feedbackViewModel.displayedView = viewController.view
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            feedbackViewModel.showFeedbackView()
        }
    }
    
    /// Displays a toast-style notification that expands to a full feedback interface when tapped.
    ///
    /// This method presents a compact notification at the bottom of the screen that can be tapped to expand
    /// into the full feedback collection interface. The notification provides a preview of the feedback request
    /// and smoothly animates to the full interface when interacted with.
    ///
    /// - Parameters:
    ///   - configuration: A builder object that configures the feedback interface appearance and behavior
    ///   - completion: A closure that is called when the user submits feedback or dismisses the interface.
    ///     The closure receives a `FeedbackData` object if feedback was submitted, or `nil` if dismissed.
    ///
    /// - Note: This method must be called from the main thread and will automatically handle window management.
    ///
    /// Example:
    /// ```swift
    /// FeedbackService.showToast(
    ///     configuration: FeedbackViewConfigurationBuilder()
    ///         .toastTitle("How was your experience?")
    ///         .headerBackground {
    ///             LinearGradient(colors: [.green, .clear], startPoint: .top, endPoint: .bottom)
    ///         }
    /// ) { feedbackData in
    ///     if let feedback = feedbackData {
    ///         print("Reactions: \(feedback.reactions)")
    ///         print("Text: \(feedback.feedback)")
    ///     }
    /// }
    /// ```
    @MainActor
    public static func showToast<Header: View>(configuration: FeedbackViewConfigurationBuilder<Header>, completion: @escaping ((_ feedback: FeedbackData?) -> Void)) {
        guard let window = UIApplication.shared.mainWindow else { return }
        let feedbackViewModel = FeedbackViewModel(configuration: configuration.build(), completionHandler: completion)
        let notificationViewModel = FeedbackNotificationViewModel(feedbackViewModel: feedbackViewModel)
        let feedbackView = FeedbackNotificationView(viewModel: notificationViewModel)
        
        let hosting = UIHostingController(rootView: feedbackView)
        hosting.view.backgroundColor = .clear
        
        // 3) Add as a SMALL view (not full-screen) using Auto Layout
        guard let container = hosting.view else { return }
        container.translatesAutoresizingMaskIntoConstraints = false
        window.addSubview(container)
        
        // Position at bottom with insets. Only this rect intercepts touches.
        let smallHeightAnchor = container.heightAnchor.constraint(equalToConstant: 100)
        let fullHeightAnchor = container.heightAnchor.constraint(equalTo: window.heightAnchor)
        let bottomSafeAreaAnchor = container.bottomAnchor.constraint(equalTo: window.safeAreaLayoutGuide.bottomAnchor, constant: -70)
        let bottomAnchor = container.bottomAnchor.constraint(equalTo: window.bottomAnchor, constant: 0)
        NSLayoutConstraint.activate([
            smallHeightAnchor,
            container.leadingAnchor.constraint(equalTo: window.leadingAnchor),
            container.trailingAnchor.constraint(lessThanOrEqualTo: window.trailingAnchor),
            container.centerXAnchor.constraint(equalTo: window.centerXAnchor),
            bottomSafeAreaAnchor
        ])
        notificationViewModel.expandHandler = { expand in
            smallHeightAnchor.isActive = false
            fullHeightAnchor.isActive = true
            bottomSafeAreaAnchor.isActive = false
            bottomAnchor.isActive = true
        }
        
        // Keep a reference for later removal
        notificationViewModel.displayedView = container
        feedbackViewModel.displayedView = container
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            notificationViewModel.animateNotification()
        }
    }
    
}

private extension UIApplication {
    var mainWindow: UIWindow? {
        return UIApplication.shared.connectedScenes
            .first(where: { $0 is UIWindowScene })
            .flatMap({ $0 as? UIWindowScene })?.windows
            .first(where: \.isKeyWindow)
    }
}
