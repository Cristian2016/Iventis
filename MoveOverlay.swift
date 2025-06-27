//
//  BubbleCkeckmarkList.swift
//  EZ
//
//  Created by Cristian Lapusan on 08.05.2025.
//

import SwiftUI
import SwiftData
import MyPackage

struct MoveOverlay: View {
    @Environment(ViewModel.self) private var viewModel
    @Environment(\.modelContext) private var modelContext
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    
    @Query(animation: .default) private var bubbles:[Bubble]
    
    @State private var targetBubble:Bubble?
    private let session:Session
    
    private let sourceBubble:Bubble
    
    var body: some View {
        AdaptableOverlay1 {
            List {
                ForEach(bubbles) {
                    CircleButton(for: $0)
                }
                .listRowBackground(Color.clear)
            }
            .safeAreaInset(edge: .top) { Header }
            .safeAreaInset(edge: .bottom) { HintText }
            .listStyle(.plain)
            .frame(maxHeight: 350)
            .refreshable { viewModel.secretary.stripOverlay() }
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
    
    private var Header:some View {
        let content:HeaderView.Content = targetBubble == nil ? .moveSession : .moveSessionTo(targetBubble?.displayName)
        
        return VStack {
            Handle()
            HeaderView(content: content)
        }
        .background(.overlay) //.thinMaterial
    }
    
    @ViewBuilder
    private var HintText:some View {
        if targetBubble != nil {
            Text("Drag panel down to move.")
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
                .background(
                    .regularMaterial, in: .rect(cornerRadius: 30)
                )
        }
    }
    
    private func CircleButton(for bubble:Bubble) -> some View {
        let color = Color(bubble.color.name)
        let isSiriCounter = targetBubble?.color == .siri
        
        return HStack {
            Circle()
                .fill(color)
                .frame(height: 60)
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
        .frame(maxWidth: .infinity, alignment: .leading)
        .interceptsGestures()
        .onTapGesture {
            UserFeedback.singleHaptic(.medium)
            
            withAnimation {
                targetBubble = bubble
            }
        }
    }
    
    private var isPortrait:Bool {
        verticalSizeClass == .regular
    }
    
    private var columns:[GridItem] {
        Array(repeating: GridItem(), count: isPortrait ? 4 : 8)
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
    MoveOverlay(nil)
        .environment(ViewModel.shared)
}
