//
//  ContentView.swift
//  ScratchCardExample
//
//  Created by Damien Dorizy on 13/08/2025.
//

import SwiftUI
import FeedbackKit

struct ContentView: View {
    var body: some View {
        let configurationBuilder = FeedbackViewConfigurationBuilder(headerBackground: buildHeader)
            .toastTitle("Liked the experience?")
            .reactionsTitle("How would you consider your experience?")
        VStack {
            Spacer()
            Button("Show Toast", action: {
                FeedbackService.showToast(configuration: configurationBuilder, completion: { data in
                    
                })
            })
            Button("Show Feedback", action: {
                FeedbackService.showFeedback(configuration: configurationBuilder, completion: { data in
                    
                })
            })
            .padding(.bottom)
        }
    }
    
    @ViewBuilder
    private func buildHeader() -> some View {
        LinearGradient(colors: [.purple, .clear], startPoint: .top, endPoint: .bottom)
            .frame(height: 278)
    }
}

#Preview {
    ContentView()
}

