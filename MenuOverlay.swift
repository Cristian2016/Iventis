//
//  ActionsOverlay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 27.01.2025.
//

import SwiftUI

struct MenuOverlay: View {
    let actionKind:MenuOverlay.ActionKind
    
    var body: some View {
        ZStack {
            Color.clear
                .contentShape(.rect)
                .onTapGesture {
                    ViewModel.shared.secretary.actionsOverlay = nil
                }
            
            VStack {
                Text(text)
                
                ForEach(actionKind.actions) { action in
                    button(for: action)
                }
            }
            .buttonStyle(.bordered)
            .padding()
            .background {
                RoundedRectangle(cornerRadius: 20)
                    .fill(.overlayBackgroundDark)
            }
            .frame(width: 220)
            .font(.system(size: 26))
            .compositingGroup()
            .standardShadow()
        }
    }
    
    func dismiss() {
        ViewModel.shared.secretary.actionsOverlay = nil
    }
    
    private var text:String {
        switch actionKind.kind {
            case .lap(_): return "Lap"
            case .counter(rank: _): return "Bubble"
            case .session(_): return "Session"
        }
    }
    
    @ViewBuilder
    func button(for action: Action) -> some View {
        switch action {
            case .delete(let action):
                Button {
                    action()
                    dismiss()
                } label: {
                    Label("Delete", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .tint(.red)
                
            case .name(let action):
                Button {
                    action()
                    dismiss()
                } label: {
                    Label("Add Name", systemImage: "plus")
                        .frame(maxWidth: .infinity)
                }
                .tint(.blue)
                
            case .move(let action):
                Button {
                    action()
                    dismiss()
                } label: {
                    Label("Move", systemImage: "arrow.up.right")
                        .frame(maxWidth: .infinity)
                }
                .tint(.blue)
        }
    }
}

extension MenuOverlay {
    struct ActionKind {
        let kind:Kind
        let actions:[Action]
    }
    
    enum Action:Identifiable {
        case name(() -> ())
        case move(() -> ())
        case delete(() -> ())
        
        var id:Int {
            switch self {
                case .name(_):
                    return 1
                case .move(_):
                    return 2
                case .delete(_):
                    return 3
            }
        }
    }
    
    enum Kind {
        case counter(rank: Int)
        case lap(Int)
        case session(Int)
    }
}

//#Preview {
//    ActionsOverlay()
//}
