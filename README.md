# FeedbackKit

A beautiful, interactive feedback system for iOS apps built with SwiftUI. FeedbackKit provides an elegant way to collect user feedback through reactions and text input, with both full-screen modal and toast-style presentations using a fluent builder API.

<!--<div align="center">-->
<!--  <img src="demo.gif" alt="FeedbackKit Demo" width="300">-->
<!--</div>-->

## Features

- 🎯 **Dual Presentation Modes**: Full-screen modal or toast-style feedback collection
- 🎨 **Customizable Header**: Beautiful gradient or custom header backgrounds
- 📱 **Interactive Reactions**: Multi-select emoji reactions with haptic feedback
- ✍️ **Text Feedback**: Optional text input for detailed feedback
- 🎭 **Smooth Animations**: Fluid transitions and matched geometry effects
- 📱 **Keyboard Aware**: Automatic keyboard handling and scroll adjustments
- 🎪 **Toast Flow**: Expandable toast notification that transforms into full feedback view
- 🏗️ **Builder Pattern**: Fluent API for easy configuration and customization
- 🏗️ **SwiftUI Native**: Built entirely with SwiftUI for modern iOS development
- 📦 **Swift Package**: Easy to integrate into any iOS project

## Installation

### Swift Package Manager

1. In Xcode, go to **File** → **Add Package Dependencies**
2. Enter the repository URL: `https://github.com/Luni-Apps/FeedbackKit.git`
3. Select the version you want to use
4. Click **Add Package**

### Manual Installation

1. Download the source code
2. Add the `FeedbackKit` folder to your Xcode project
3. Make sure to include the assets in your target

## Quick Start

### Full-Screen Feedback Modal

```swift
import SwiftUI
import FeedbackKit

struct ContentView: View {
    var body: some View {
        Button("Show Feedback") {
            FeedbackService.showFeedback(
                configuration: FeedbackViewConfigurationBuilder()
                    .headerBackground {
                        LinearGradient(
                            colors: [.purple, .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 278)
                    }
            ) { feedbackData in
                // Handle the feedback
                if let feedback = feedbackData {
                    print("Reactions: \(feedback.reactions)")
                    print("Text: \(feedback.feedback)")
                }
            }
        }
    }
}
```

### Toast-Style Feedback

```swift
import SwiftUI
import FeedbackKit

struct ContentView: View {
    var body: some View {
        Button("Show Feedback Toast") {
            FeedbackService.showToast(
                configuration: FeedbackViewConfigurationBuilder()
                    .toastTitle("How was your experience?")
                    .headerBackground {
                        LinearGradient(
                            colors: [.blue, .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 278)
                    }
            ) { feedbackData in
                // Handle the feedback
                if let feedback = feedbackData {
                    print("Reactions: \(feedback.reactions)")
                    print("Text: \(feedback.feedback)")
                }
            }
        }
    }
}
```

## Usage Guide

### Basic Full-Screen Feedback

The simplest way to show feedback collection:

```swift
FeedbackService.showFeedback(
    configuration: FeedbackViewConfigurationBuilder()
) { feedbackData in
    // Handle feedback submission
    if let feedback = feedbackData {
        // User submitted feedback
        processFeedback(feedback)
    } else {
        // User dismissed without submitting
    }
}
```

### With Custom Header Background

Customize the header with your own design:

```swift
FeedbackService.showFeedback(
    configuration: FeedbackViewConfigurationBuilder()
        .headerBackground {
            ZStack {
                LinearGradient(
                    colors: [.orange, .red, .clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image("your-logo")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 100)
            }
            .frame(height: 300)
        }
) { feedbackData in
    // Handle feedback
}
```

### Toast-Style Feedback

Show a compact toast notification that expands to full feedback:

```swift
FeedbackService.showToast(
    configuration: FeedbackViewConfigurationBuilder()
        .toastTitle("How was your experience?")
        .reactionsTitle("Rate your experience")
        .headerBackground {
            LinearGradient(
                colors: [.green, .clear],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 200)
        }
) { feedbackData in
    // Handle feedback
}
```

### Complete Example

Here's a complete example showing both presentation modes:

```swift
import SwiftUI
import FeedbackKit

struct FeedbackDemo: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("FeedbackKit Demo")
                .font(.title)
                .fontWeight(.bold)
            
            Button("Show Full-Screen Feedback") {
                showFullScreenFeedback()
            }
            .buttonStyle(.borderedProminent)
            
            Button("Show Toast Feedback") {
                showToastFeedback()
            }
            .buttonStyle(.bordered)
        }
        .padding()
    }
    
    private func showFullScreenFeedback() {
        FeedbackService.showFeedback(
            configuration: FeedbackViewConfigurationBuilder()
                .reactionsTitle("How do you feel about this feature?")
                .headerBackground {
                    ZStack {
                        LinearGradient(
                            colors: [.purple, .blue, .clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        VStack {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.white)
                            Text("We value your feedback!")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                    }
                    .frame(height: 300)
                }
        ) { feedbackData in
            handleFeedback(feedbackData)
        }
    }
    
    private func showToastFeedback() {
        FeedbackService.showToast(
            configuration: FeedbackViewConfigurationBuilder()
                .toastTitle("How was your experience?")
                .reactionsTitle("Rate your experience")
                .headerBackground {
                    LinearGradient(
                        colors: [.orange, .yellow, .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 250)
                }
        ) { feedbackData in
            handleFeedback(feedbackData)
        }
    }
    
    private func handleFeedback(_ feedbackData: FeedbackData?) {
        guard let feedback = feedbackData else {
            print("Feedback dismissed")
            return
        }
        
        print("🎉 Feedback received!")
        print("Reactions: \(feedback.reactions)")
        print("Text: \(feedback.feedback)")
        
        // Process the feedback (send to server, store locally, etc.)
        // You could also show a thank you message here
    }
}
```

## API Reference

### FeedbackService

The main service class for showing feedback interfaces.

#### Methods

##### `showFeedback<Header: View>(configuration:completion:)`

Shows a full-screen feedback modal.

- **Parameters**:
  - `configuration`: A builder object that configures the feedback interface appearance and behavior
  - `completion`: Callback that receives the feedback data or nil if dismissed
- **Generic Parameter**: `Header` - The type of view for the header background

##### `showToast<Header: View>(configuration:completion:)`

Shows a toast-style notification that expands to full-screen feedback.

- **Parameters**:
  - `configuration`: A builder object that configures the feedback interface appearance and behavior
  - `completion`: Callback that receives the feedback data or nil if dismissed
- **Generic Parameter**: `Header` - The type of view for the header background

### FeedbackViewConfigurationBuilder

Builder class for configuring the appearance and behavior of feedback interfaces.

#### Methods

##### `init(headerBackground:)`

Creates a new builder instance with default configuration values.

- **Parameter**: `headerBackground` - A closure that returns the header background view (defaults to `EmptyView()`)

##### `headerBackground(_:)`

Sets the header background view for the feedback interface.

- **Parameter**: `headerBackground` - A closure that returns a SwiftUI view to be used as the header background
- **Returns**: The builder instance for method chaining

##### `reactionsTitle(_:)`

Sets the title text displayed above the reactions picker.

- **Parameter**: `reactionsTitle` - The title text to display above the emoji reactions section
- **Returns**: The builder instance for method chaining

##### `toastTitle(_:)`

Sets the title text displayed in the toast notification.

- **Parameter**: `toastTitle` - The title text to display in the compact toast notification
- **Returns**: The builder instance for method chaining

### FeedbackData

Data structure containing the collected feedback.

#### Properties

- `reactions: [String]` - Array of selected emoji reactions
- `feedback: String` - Text feedback entered by the user

## User Experience

### Full-Screen Mode

- **Presentation**: Slides up from bottom with background overlay
- **Interaction**: Users can select multiple emoji reactions and enter text
- **Submission**: "Send feedback" button is enabled when reactions or text are provided
- **Dismissal**: Tap the X button or background to dismiss

### Toast Mode

- **Initial State**: Compact toast notification at bottom of screen
- **Expansion**: Tap to expand into full feedback interface
- **Animation**: Smooth matched geometry transition between states
- **Dismissal**: Tap X on toast or dismiss the full interface

### Reactions

The feedback system includes predefined reactions:

- 🥱 Boring
- 😒 Inaccurate  
- 🤨 Useless
- 🤔 Just testing
- 😄 Fun
- 🤯 Accurate
- ❤️ Love

Users can select multiple reactions, and haptic feedback is provided for selections.

## Customization

### Header Background

The header background is fully customizable using SwiftUI views:

```swift
FeedbackViewConfigurationBuilder()
    .headerBackground {
        // Any SwiftUI view
        ZStack {
            LinearGradient(colors: [.blue, .purple], startPoint: .top, endPoint: .bottom)
            Image("your-logo")
            Text("Custom Title")
                .font(.title)
                .foregroundColor(.white)
        }
        .frame(height: 300)
    }
```

### Custom Titles

You can customize the titles for both the reactions section and toast notification:

```swift
FeedbackViewConfigurationBuilder()
    .reactionsTitle("How do you feel about this feature?")
    .toastTitle("Share your thoughts")
    .headerBackground {
        // Your custom header
    }
```

### Styling

The feedback interface uses a clean, modern design with:
- Rounded corners and subtle shadows
- Adaptive colors that work with light/dark mode
- Smooth animations and transitions
- Keyboard-aware layout adjustments

## Requirements

- iOS 16.0+
- Swift 6.1+
- Xcode 15.0+

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Support

If you encounter any issues or have questions, please open an issue on GitHub.