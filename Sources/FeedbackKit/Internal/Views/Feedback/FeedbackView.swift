//
//  FeedbackView.swift
//  FeedbackKit
//
//  Created by Damien Dorizy on 01/09/2025.
//

import SwiftUI
import Combine

struct FeedbackView<Header: View>: View {
    @ObservedObject private var viewModel: FeedbackViewModel<Header>
    
    init(viewModel: FeedbackViewModel<Header>) {
        self.viewModel = viewModel
    }
    
    var body: some View {
        ZStack {
            Color.textPrimary
                .opacity(0.7)
                .ignoresSafeArea()
                .opacity(viewModel.showBackground ? 1 : 0)
            
            if viewModel.showView {
                FeedbackCardView<Header>(viewModel: viewModel)
            }
        }
        .backport.sensoryFeedback(.success, trigger: viewModel.feedbackSuccess)
    }
}

struct FeedbackCardView<Header: View>: View {
    @ObservedObject private var viewModel: FeedbackViewModel<Header>
    
    @State private var keyboardHeight: CGFloat = 0
    @State private var keyboardShown: Bool = false
    @State private var cancellables = Set<AnyCancellable>()
    @State private var scrollContentHeight: CGFloat = 100
    @State private var scrollOffsetY: CGFloat = 0
    
    @FocusState var isFeedbackFieldFocus: Bool
    
    @State private var cancellable: AnyCancellable?
    private let bottomId = "bottomItemId"
    
    init(viewModel: FeedbackViewModel<Header>) {
        self.viewModel = viewModel
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            viewModel.configuration.headerBackground()
                .offset(y: min(0, -scrollOffsetY))
            ZStack(alignment: .topTrailing) {
                ScrollViewReader { proxy in
                    ScrollView(.vertical) {
                        VStack(alignment: .leading, spacing: 16) {
                            Rectangle()
                                .foregroundStyle(Color.clear)
                                .padding(-16)
                                .aspectRatio(2.2, contentMode: .fit)
                            VStack(spacing: 30) {
                                if let reactionsPickerViewModel = viewModel.reactionsPickerViewModel {
                                    makeReactionsSection(reactionsPickerViewModel: reactionsPickerViewModel)
                                }
                                makeTextSection()
                            }
                            Button(action: {
                                isFeedbackFieldFocus = false
                                viewModel.sendFeedback()
                            }, label: {
                                RoundedRectangle(cornerRadius: 16)
                                    .foregroundStyle(viewModel.canSendFeedback ? Color.accentColor : Color.buttonDisabledBackground)
                                    .frame(height: 56)
                                    .overlay {
                                        Text("Send feedback")
                                            .font(.headline)
                                            .foregroundStyle(viewModel.canSendFeedback ? Color.white : .textDisabled)
                                    }
                            })
                            .animatedButton()
                            .disabled(!viewModel.canSendFeedback)
                            .id(bottomId)
                        }
                        .scrollOffsetY { offset in
                            scrollOffsetY = offset
                        }
                        .size { size in
                            self.scrollContentHeight = size.height
                        }
                    }
                    .coordinateSpace(name: CoordinateSpace.scroll)
                    .scrollIndicators(.hidden)
                    .scrollDismissesKeyboard(.immediately)
                    .frame(maxHeight: scrollContentHeight)
                    .onReceive(keyboardPublisher) { isKeyboardDisplayed in
                        if isKeyboardDisplayed {
                            scrollToBottom(proxy: proxy)
                        }
                    }
                }
                Button(action: {
                    viewModel.hide()
                }, label: {
                    if #available(iOS 26.0, *) {
                        Circle()
                            .fill(Color.clear)
                            .frame(width: 38)
                            .glassEffect()
                            .overlay {
                                Image(systemName: "xmark")
                                    .font(.system(.subheadline, weight: .medium))
                                    .foregroundStyle(Color.textPrimary)
                            }
                    } else {
                        Circle()
                        .fill(Color.textPrimary.opacity(0.1))
                            .frame(width: 38)
                            .overlay {
                                Image(systemName: "xmark")
                                    .font(.system(.subheadline, weight: .medium))
                                    .foregroundStyle(Color.textPrimary)
                            }
                    }
                })
                .animatedButton()
            }
            .padding()
        }
        .background(
            Color.white
        )
        .clipShape(RoundedRectangle(cornerRadius: 30))
        .overlay(content: {
            RoundedRectangle(cornerRadius: 30).stroke(Color(red: 247/255, green: 245/255, blue: 250/255), lineWidth: 1)
        })
        .shadow(radius: 10)
        .padding(.horizontal)
        // Keyboard-aware bottom padding so the card moves up
        .padding(.bottom, keyboardHeight)
        .animation(.easeOut(duration: 0.25), value: keyboardHeight)
        .transition(.opacity.combined(with: .offset(y: 100)))
        .onAppear {
            observeKeyboard()
        }
        .onDisappear {
            cancellables.removeAll()
        }
    }
    
    private func scrollToBottom(proxy: ScrollViewProxy) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            cancellable?.cancel()
            
            let workItem = DispatchWorkItem {
                withAnimation {
                    proxy.scrollTo(bottomId, anchor: .bottom)
                }
            }
            
            workItem.perform()
            
            cancellable = AnyCancellable {
                workItem.cancel()
            }
        }
    }
}

extension FeedbackCardView {
    @ViewBuilder
    private func makeReactionsSection(reactionsPickerViewModel: ReactionsPickerViewModel) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(viewModel.configuration.reactionsTitle ?? "How do you feel about your experience?")
                .font(.body.weight(.semibold))
                .foregroundStyle(Color.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Text("Pick as many as you’d like.")
                .font(.footnote)
                .foregroundStyle(Color.textSecondary)
            ReactionsPickerView(viewModel: reactionsPickerViewModel, onReactionsChange: { reactionsCount in
                viewModel.hasReactions = reactionsCount > 0
            })
                .padding(.top, 12)
        }
    }
    
    @ViewBuilder
    private func makeTextSection() -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Anything we could do better?")
                .font(.body.weight(.semibold))
                .foregroundStyle(Color.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            TextField("", text: $viewModel.feedback, prompt: Text("Write your thoughts...").foregroundColor(.textDisabled), axis: .vertical)
                .font(.footnote)
                .foregroundStyle(Color.textPrimary)
                .lineLimit(3, reservesSpace: true)
                .submitLabel(.done)
                .focused($isFeedbackFieldFocus)
                .onSubmit {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background {
                    RoundedRectangle(cornerRadius: 16)
                        .foregroundStyle(Color.surfaceNeutralTertiary)
                }
                .padding(.top, 8)
        }
    }
}

private extension FeedbackCardView {
    func observeKeyboard() {
        let willChange = NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)
        let willHide = NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)
        
        willChange
            .merge(with: willHide)
            .receive(on: RunLoop.main)
            .sink { notification in
                guard let window = UIApplication.shared.connectedScenes
                    .compactMap({ ($0 as? UIWindowScene)?.keyWindow })
                    .last
                else { return }
                
                let endFrame = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect) ?? .zero
                let keyboardInWindow = window.convert(endFrame, from: nil)
                let overlap = max(0, window.bounds.maxY - keyboardInWindow.minY)
                
                self.keyboardHeight = overlap
            }
            .store(in: &cancellables)
    }
}

#Preview {
    let viewModel = FeedbackViewModel(configuration: .init(headerBackground: {
        LinearGradient(colors: [.purple, .clear], startPoint: .top, endPoint: .bottom)
            .frame(height: 278)
    }), completionHandler: { _ in })
    ZStack {
        Color.cyan.edgesIgnoringSafeArea(.all)
        Button("Show Feedback") {
            viewModel.showFeedbackView()
        }
        FeedbackView(viewModel: viewModel)
    }
}
