//
//  ReactionsPickerViewModel.swift
//  FeedbackKit
//
//  Created by Damien Dorizy on 02/09/2025.
//

import SwiftUI

final class ReactionsPickerViewModel: ObservableObject {
    
    @Published var selectedReactions: Set<String> = []
    
}
