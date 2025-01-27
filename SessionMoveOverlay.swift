//
//  BubbleCkeckmarkList.swift
//  EZ
//
//  Created by Cristian Lapusan on 08.05.2025.
//

import SwiftUI
import SwiftData
import MyPackage

struct SessionMoveOverlay: View {
    @Environment(ViewModel.self) private var viewModel
    @Environment(\.modelContext) private var modelContext
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    
    @Query(animation: .default) private var bubbles:[Bubble]
    
    @State private var targetBubble:Bubble?
    private let session:Session
    
    private let sourceBubble:Bubble
    
    var body: some View {
        let content:HeaderView.Content = targetBubble == nil ? .moveSession : .moveSessionTo(targetBubble?.displayName)
        
        AdaptableOverlay1 {
            VStack {
                Handle()
                
                HeaderView(content: content)
                
                ScrollView {
                    LazyVGrid(columns: columns) {
                        ForEach(bubbles) {
                            CircleButton(for: $0)
                        }
                    }
                }
                .frame(height: 250)
                .safeAreaInset(edge: .bottom) {
                    if targetBubble != nil {
                        Text("Drag panel down to move.")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                            .background(
                                .regularMaterial, in: .rect(cornerRadius: 30)
                            )
                    }
                }
            }
        } bottom: {
            
        } dragAction: {
            if !viewModel.secretary.userTappedBackground {
                viewModel.move(session, to: targetBubble)
            }
            viewModel.secretary.sessionMoveOverlay(.dismiss)
        }
        .onDisappear {
            delayExecution(.now() + 0.3) {
                viewModel.secretary.userTappedBackground = false
            }
        }
    }
    
    private func CircleButton(for bubble:Bubble) -> some View {
        let color = Color(bubble.color.name)
        let isSiriCounter = targetBubble?.color == .siri
        
        return Button {
            UserFeedback.singleHaptic(.medium)
            targetBubble = bubble
        } label: {
            VStack {
                Circle()
                    .fill(color)
                    .overlay {
                        if bubble.color == .siri {
                            Circle().strokeBorder(.tertiary)
                        }
                        
                        if targetBubble == bubble {
                            let color = isSiriCounter ? Color.primary : .white
                            Image.checkmark
                                .foregroundStyle(color)
                                .font(.system(size: 34, weight: .medium))
                        }
                    }
                
                Text(bubble.displayName)
                    .padding(4)
                    .background {
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(.tertiary)
                    }
                    .font(.title2)
            }
        }
        .tint(.primary)
    }
    
    private var isPortrait:Bool {
        verticalSizeClass == .regular
    }
    
    private var columns:[GridItem] {
        Array(repeating: GridItem(), count: isPortrait ? 3 : 5)
    }
    
    private var maxHeight:CGFloat {
        isPortrait ? 350 : 320
    }
    
    init?(_ session:Session?) {
        guard let session,
              let bubble = session.day?.bubble else { return nil }
        
        self.sourceBubble = bubble
        self.session = session
        
        let bubbleID = bubble.persistentModelID
        
        let predicate = #Predicate<Bubble> {
            $0.persistentModelID != bubbleID
        }
        
        let sort = SortDescriptor(\Bubble.rank, order: .reverse)
        
        _bubbles = Query(filter: predicate, sort: [sort], animation: .default)
    }
}

#Preview {
    SessionMoveOverlay(nil)
        .environment(ViewModel.shared)
}
