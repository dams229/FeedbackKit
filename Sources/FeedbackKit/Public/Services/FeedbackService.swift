//
//  FeedbackService.swift
//  FeedbackKit
//
//  Created by Damien Dorizy on 02/09/2025.
//

import UIKit
import SwiftUI

public final class FeedbackService {
    let shared = FeedbackService()
    
    private init() {
        
    }
    
    @MainActor
    public static func showFeedback<Header: View>(configuration: FeedbackViewConfiguration<Header>, completion: @escaping ((_ feedback: FeedbackData?) -> Void)) {
        guard let window = UIApplication.shared.mainWindow else { return }
        let feedbackViewModel = FeedbackViewModel(configuration: configuration, completionHandler: completion)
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
    
    @MainActor
    public static func showNotification<Header: View>(configuration: FeedbackViewConfiguration<Header>, completion: @escaping ((_ feedback: FeedbackData?) -> Void)) {
        guard let window = UIApplication.shared.mainWindow else { return }
        let feedbackViewModel = FeedbackViewModel(configuration: configuration, completionHandler: completion)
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
