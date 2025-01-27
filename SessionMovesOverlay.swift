//
//  LatestSessionMoveOverlay1.swift
//  EZ
//
//  Created by Cristian Lapusan on 31.05.2025.
//

import SwiftUI
import SwiftData
import MyPackage

struct SessionMovesOverlay: View {
    @Environment(ViewModel.self) private var viewModel
    @Environment(\.modelContext) private var modelContext
    
    @Query private var sessionMoves:[SessionMove]
    @State private var showLatestOnly = true
    
    private var height:CGFloat {
        showLatestOnly ? 150 : 300
    }
        
    //MARK: -
    var body: some View {
        if !sessionMoves.isEmpty {
            DismissableXDraggableView {
                Content
            } action: {
                viewModel.secretary.latestSessionMove(.dismiss)
            }
        }
    }
    
    //MARK: -
    private var Content:some View {
        VStack {
            ButtonsStack
            
            List {
                ForEach(sessionMoves) {
                    Cell(sessionMove: $0)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(edgeInsets)
            }
            .listStyle(.plain)
            .refreshable {
                withAnimation {
                    showLatestOnly = true
                }
            }
        }
        .tint(.primary)
        .padding(.vertical)
        .background(
            .regularMaterial.opacity(0.93), in: .rect(cornerRadius: 30)
        )
        .frame(minWidth: 360, maxWidth: 500, maxHeight: height)
        .padding(.horizontal, 10)
        .environment(\.colorScheme, .dark)
    }
    
    private var ButtonsStack:some View {
        HStack {
            Button {
                UserFeedback.singleHaptic(.medium)
                try? modelContext.delete(model: SessionMove.self)
            } label: {
                Label("Clear All", systemImage: "xmark")
                    .labelStyle(.titleOnly)
            }
            
            Spacer()
            
            Button {
                withAnimation {
                    showLatestOnly.toggle()
                }
            } label: {
                let image = showLatestOnly ? "arrow.down.left.and.arrow.up.right" : "arrow.up.right.and.arrow.down.left"
                
                Label("Minimize", systemImage: image)
                    .labelStyle(.iconOnly)
            }
        }
        .padding(.horizontal)
        .font(.system(size: 18))
    }
        
    //MARK: -
    private var image:String {
        sessionMoves.first?.moveStatus == .willMove ? "markedToMove" : "sessionMoved"
    }
    
    private var color:Color {
        sessionMoves.first?.moveStatus == .willMove ? Color.yellow : .green
    }
    
    private var title:String {
        sessionMoves.first?.moveStatus == .willMove ? "will move" : "moved"
    }
    
    private var source:String {
        sessionMoves.first?.sourceName ?? "No Name"
    }
    
    private var target:String {
        sessionMoves.first?.targetName ?? "No Name"
    }
    
    private let edgeInsets = EdgeInsets.init(top: 4, leading: 0, bottom: 4, trailing: 0)
    
    //MARK: -
    init?(_ show:Bool) {
        guard show else { return nil }
        
        let sort = SortDescriptor(\SessionMove.date, order: .reverse)
        _sessionMoves = Query(sort: [sort], animation: .default)
    }
}

extension SessionMovesOverlay {
    struct Cell:View {
        @Environment(\.modelContext) private var modelContext
        
        let sessionMove:SessionMove
        
        //MARK: -
        var body: some View {
            HStack {
                Image(image)
                    .font(.system(size: 34))
                    .foregroundStyle(color, .primary)
                    .padding(.trailing)
                                
                Text("'\(source)' Session \(title) to '\(target)'")
                    .font(.system(size: 24))
                    .minimumScaleFactor(0.2)
                
                Spacer()
                
                if sessionMove.moveStatus == .willMove {
                    CancelButton {
                        UserFeedback.singleHaptic(.medium)
                        removeSessionMove()
                    }
                }
            }
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity)
            .frame(maxHeight: 70)
            .modifier(Background1())
        }
        
        private func removeSessionMove() {
            sessionMove.session?.moveStatus = nil
            modelContext.delete(sessionMove)
        }
        
        private var title:String {
            sessionMove.moveStatus == .willMove ? "will move" : "moved"
        }
        
        private var source:String { sessionMove.sourceName }
        
        private var target:String { sessionMove.targetName }
        
        private var image:String {
            sessionMove.moveStatus == .willMove ? "markedToMove" : "sessionMoved"
        }
        
        private var color:Color {
            sessionMove.moveStatus == .willMove ? Color.yellow : .green
        }
    }
}

struct ListButton:View {
    let action:() -> ()
    
    var body: some View {
        Button {
            action()
        } label: {
            Label("Show All", systemImage: "list.bullet")
                .labelStyle(.iconOnly)
                .imageScale(.large)
        }
        .tint(.primary)
    }
    
    init(_ action: @escaping () -> Void) {
        self.action = action
    }
}

struct CancelButton:View {
    let action:() -> ()
    
    var body: some View {
        Button {
            action()
        } label: {
            Label("Cancel", image: "cancelled")
                .labelStyle(.iconOnly)
                .foregroundStyle(.red)
        }
        .tint(.red)
        .font(.system(size: 24))
    }
    
    init(_ action: @escaping () -> Void) {
        self.action = action
    }
}

struct Background1:ViewModifier {
    private let cornerRadius:CGFloat
    private let colorScheme:ColorScheme
    
    init(cornerRadius:CGFloat = 20, colorScheme:ColorScheme = .dark) {
        self.cornerRadius = cornerRadius
        self.colorScheme = colorScheme
    }
    
    func body(content: Content) -> some View {
        content
            .padding(10)
            .frame(minWidth: 300, maxWidth: 500)
            .background(.regularMaterial, in: .rect(cornerRadius: cornerRadius))
            .environment(\.colorScheme, colorScheme)
            .padding(.horizontal, 10)
    }
}
