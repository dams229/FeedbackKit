//
//  FeedbackData.swift
//  FeedbackKit
//
//  Created by Damien Dorizy on 01/09/2025.
//

/// A data structure that contains the feedback collected from the user.
///
/// This struct encapsulates both the emoji reactions selected by the user and any text feedback they provided.
/// It is passed to the completion handler when the user submits their feedback.
public struct FeedbackData {
    /// An array of emoji strings representing the reactions selected by the user.
    /// 
    /// The reactions are predefined emoji strings such as "🥱", "😒", "🤨", "🤔", "😄", "🤯", "❤️".
    /// Users can select multiple reactions, and this array will contain all selected emojis.
    public let reactions: [String]
    
    /// The text feedback provided by the user.
    /// 
    /// This string contains any written feedback the user entered in the text field.
    /// It will be an empty string if the user did not provide any text feedback.
    public let feedback: String
}
