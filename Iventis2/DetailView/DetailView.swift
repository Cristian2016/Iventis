//
//  BubbleDetailView.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 02.11.2024.
//⚠️ 1 must ignore keyboard safe area, else it fucks up layout

import SwiftUI
import SwiftData
import MyPackage

struct DetailView: View {
    @AppStorage("showSessionCellHint") private var showSessionCellHint = true
    
    @Environment(ViewModel.self) private var viewModel
    @Environment(\.verticalSizeClass) private var sizeClass
            
    @State private var needlePosition:Int
    
    static var needleInitialValue = 1
    
    private var bubble:Bubble
        
    //MARK: -
    var body: some View {
        let secretary = viewModel.secretary
        let isPortrait = sizeClass == .regular
        
        if isPortrait {
            VStack {
                DetailBubbleCell
                
                DetailViewTabs(
                    needlePosition: $needlePosition,
                    bubble: bubble
                )
            }
            .ignoresSafeArea(edges: [.bottom])
            .navigationTitle(title)
            .overlay(alignment: .bottom) {
                SessionMovesOverlay(secretary.showLatestSessionMove)
            }
            .onDisappear {
                if showSessionCellHint {
                    showSessionCellHint = false
                }
            }
            .blur(radius: bluriness)
        } else {
            MaxBubbleCell(bubble: bubble)
        }
    }

    private var bluriness:CGFloat {
        viewModel.secretary.overlays.isEmpty ? 0.0 : 4.0
    }

    //MARK: -
    private var DetailBubbleCell:some View {
        BubbleCell(bubble: bubble)
            .listRowInsets(insets)
            .swipeActionable()
    }
    
    //MARK: -
    private let insets = EdgeInsets(top: 14, leading: 6, bottom: 14, trailing: 6)
            
    private var title:String {
        bubble.color.displayName
    }
    
    private var isPortrait:Bool { sizeClass == .regular }
    
    private let sync = "arrow.trianglehead.2.clockwise.rotate.90.circle.fill"
    
    //MARK: -
    init(bubble: Bubble) {
        self.bubble = bubble
        
        let index = bubble.days?.endIndex ?? -1
        _needlePosition = State(initialValue: index)
        
        Self.needleInitialValue = index
    }
}

extension DetailView {
    struct InlineInfoView:View {
        var body: some View {
            VStack {
                Text("\(Image.active) \(String.openSession.uppercased()) SESSION")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .font(.title2)
                
                Divider()
                
                Text("On counter start a session will open. Long tap the counter to \(String.closeSession) session.")
            }
            .modifier(DashedBorder())
        }
    }
}

struct DashedBorder:ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background {
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(.tertiary, style: .init(lineWidth: 1, lineCap: .butt, lineJoin: .round, dash: [5, 2], dashPhase: 1))
            }
            .padding(10)
    }
}

#Preview {
    let bubble = Bubble(.stopwatch, .red)
    DetailView(bubble: bubble)
        .environment(ViewModel.shared)
}
