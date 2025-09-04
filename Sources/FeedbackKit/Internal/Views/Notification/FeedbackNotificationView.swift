//
//  FeedbackNotificationView.swift
//  FeedbackKit
//
//  Created by Damien Dorizy on 04/09/2025.
//

import SwiftUI

final class FeedbackNotificationViewModel<Header: View>: ObservableObject, @unchecked Sendable {
    
    @Published var showNotification = false
    let feedbackViewModel: FeedbackViewModel<Header>
    var expandHandler: ((_ expand: Bool) -> Void)?
    
    init(feedbackViewModel: FeedbackViewModel<Header>) {
        self.feedbackViewModel = feedbackViewModel
    }
    var displayedView: UIView?
    
    func animateNotification() {
        withAnimation(.bouncy) {
            self.showNotification = true
        }
    }
    
    func hideNotification() {
        withAnimation(.bouncy) {
            showNotification = false
        }
        let displayedView = self.displayedView
        self.displayedView = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            displayedView?.removeFromSuperview()
        }
    }
    
}

struct FeedbackNotificationView<Header: View>: View {
    
    @State private var showFeedback = false
    @State private var hasBottomMargin = false
    @Namespace private var feedbackAnimation
    @Namespace private var feedbackCard
    
    @ObservedObject private var viewModel: FeedbackNotificationViewModel<Header>
    @ObservedObject private var feedbackViewModel: FeedbackViewModel<Header>
    
    init(viewModel: FeedbackNotificationViewModel<Header>) {
        self.viewModel = viewModel
        self.feedbackViewModel = viewModel.feedbackViewModel
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.clear.edgesIgnoringSafeArea(.all)
            ZStack(alignment: .center) {
                Color.textPrimary
                    .ignoresSafeArea()
                    .opacity(feedbackViewModel.showBackground ? 0.7 : 0)
                if feedbackViewModel.showView {
                    FeedbackCardView(viewModel: viewModel.feedbackViewModel)
                        .matchedGeometryEffect(id: feedbackCard, in: feedbackAnimation)
                }
            }
            if !feedbackViewModel.showView {
                if viewModel.showNotification {
                    Button(action: {
                        viewModel.expandHandler?(true)
                        withAnimation(.linear(duration: 0)) {
                            hasBottomMargin = true
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                            feedbackViewModel.showFeedbackView()
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                            viewModel.showNotification = false
                        }
                    }, label: {
                        HStack(spacing: 12) {
                            Image(.feedbackIcon)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(feedbackViewModel.configuration.toastTitle ?? "How do you feel about your last experience?")
                                    .font(.body.bold())
                                    .foregroundStyle(Color.textPrimary)
                                    .fixedSize(horizontal: false, vertical: true)
                                Text("Give feedback")
                                    .font(.body.bold())
                                    .foregroundStyle(Color.accentColor)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            Button(action: {
                                viewModel.hideNotification()
                            }, label: {
                                Image(systemName: "xmark")
                                    .font(.body)
                                    .foregroundStyle(Color.textSecondary)
                            })
                            .animatedButton()
                        }
                        .padding()
                        .background {
                            RoundedRectangle(cornerRadius: 20)
                                .foregroundStyle(Color.white)
                                .shadow(color: Color(red: 34/255, green: 31/255, blue: 51/255).opacity(0.14), radius: 28)
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color(red: 247/255, green: 245/255, blue: 250/255), lineWidth: 1)
                        }
                    })
                    .animatedButton()
                    .padding(.horizontal)
                    .padding(.bottom, hasBottomMargin ? 70 : 0)
                    .transition(.offset(y: 100).combined(with: .opacity))
                    .matchedGeometryEffect(id: feedbackCard, in: feedbackAnimation)
                }
            }
        }
    }
}

#Preview {
    ZStack(alignment: .top) {
        Color.cyan.edgesIgnoringSafeArea(.all)
        Button("Hello", action: {})
        FeedbackNotificationView(viewModel: .init(feedbackViewModel: .init(configuration: .init(headerBackground: {
            LinearGradient(colors: [.purple, .clear], startPoint: .top, endPoint: .bottom)
                .frame(height: 278)
        }), completionHandler: { _ in })))
    }
}
