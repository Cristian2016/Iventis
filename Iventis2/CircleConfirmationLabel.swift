//
//  CircleConfirmationLabel.swift
//  EZ
//
//  Created by Cristian Lapusan on 29.04.2025.
//

import SwiftUI
import MyPackage

struct CircleConfirmationLabel: View {
    @Environment(ViewModel.self) private var viewModel
    private let timer = Timer.TimerPublisher(interval: 2.0, runLoop: .main, mode: .default).autoconnect()
    
    private let content:Content
    
    @State private var showImage0 = true
    
    var body: some View {
        Circle()
            .fill(.regularMaterial)
            .frame(height: 90)
            .overlay {
                VStack {
                    Image(showImage0 ? content.image0 ?? content.image : content.image)
                        .imageScale(.large)
                        .contentTransition(.symbolEffect(.replace))
                    
                    Text(content.title)
                        .font(.body)
                }
                .fontWeight(.medium)
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .padding()
            }
            .environment(\.colorScheme, .dark)
            .allowsHitTesting(false)
            .onReceive(timer) { _ in
                viewModel.secretary.confirmation(show: nil)
            }
            .transition(.scale)
            .onAppear {
                delayExecution(.now() + 0.5) {
                    withAnimation {
                        showImage0 = false
                    }
                }
            }
    }
    
    init?(_ content: Content?) {
        guard let content else { return nil }
        self.content = content
    }
}

extension CircleConfirmationLabel {
    struct Content {
        var image0:String?
        let image:String
        let title:String
        
        static let cancelled = Content(image: "cancelled", title: "Cancelled")
        
        static let sessionMoved = Content(image: "sessionMoved", title: "Moved")
//        static let sessionWillMove = Content(image: "markedToMove", title: "Will Move")
        
        static let bubbleReset = Content(image: "bubble.reset", title: "Reset")
        
        static let noteCreated = Content(image: "checkmark1", title: "Note")
        static let sessionClosing = Content(image0: "active", image: "lock", title: String.closedSession)
        static let sessionClosed = Content(image: "lock", title: String.closedSession)
        
        static let placeholderEvent = Content(image: "calendar", title: "Placeholder")
        static let event = Content(image: "calendar", title: "Event")
        static let eventRemoved = Content(image: "bubble.delete", title: "Deleted")
        
        static let timer = Content(image: "timer", title: "Timer")
        static let stopwatch = Content(image: "stopwatch", title: "Stopw")
        
        static let emptyCounter = Content(image: "emptyCounter", title: "Empty")
        
        static let calendarEnabled = Content(image: "calendar", title: "ON")
        static let calendarDisabled = Content(image: "calendarSlash", title: "OFF")
        
        static let lockScreen = Content(image: "lockScreen", title: "OK")
    }
}

#Preview {
    CircleConfirmationLabel(.sessionClosed)
        .environment(ViewModel.shared)
}
