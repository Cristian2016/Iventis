//
//  BottomHintOverlay.swift
//  EZ
//
//  Created by Cristian Lapusan on 12.06.2025.
//Text("Run Mode")
//Text("\(Image.bubbleDelete) Delete | \(Image.reset) Reset")

import SwiftUI

struct BottomHintOverlay: View {
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(ViewModel.self) private var viewModel
    
    @State private var expanded = false
    @State private var showPopover = false
    
    //MARK: -
    var body: some View {
        if let hint, isPortrait {
            XYDraggableView {
                Text(hint)
                    .font(.body)
                    .padding()
                    .overlay(alignment: .topTrailing) {
                        if expanded {
                            Image(systemName: "xmark.circle.fill")
                                .allowsHitTesting(false)
                                .padding(10)
                        }
                    }
                    .overlay(.tertiary, in: .rect(cornerRadius: 30).stroke())
                    .background(.regularMaterial, in: .rect(cornerRadius: 30))
                    .padding(.horizontal)
                    .lineLimit(expanded ? nil : 1)
                    .onTapGesture {
                        withAnimation(.bouncy(extraBounce: 0.1)) {
                            expanded.toggle()
                        }
                    }
                    .onOpenURL {
                        if $0.absoluteString.contains("switchRunMode") {
                            withAnimation {
                                showPopover.toggle()
                            }
                        }
                    }
                    .popover(isPresented: $showPopover) {
                        PopoverView(content: .runModeChange)
                    }
            }
        }
    }
    
    //MARK: -
    private var isPortrait:Bool {
        verticalSizeClass == .regular
    }
    
    private var secretary:Secretary { viewModel.secretary }
    
    private let dict:[Int : LocalizedStringKey] = [
        0 : "Hints\nLong tap:\n- counter to end its \(Image.active) active session\n- next to counter to add note\n- note to delete\n- \(Image.lockScreen) symbol to edit Lock Screen\n[Shake device for more](ez://showMoreHelp).",
        1 : "Run Modes.\nA counter can run as a stopwatch or timer. Set an initial run mode, then [change it](ez://switchRunMode) later, if you want.",
        2 : "Drag panel down to save.\nLong tap display to clear.\n[Shake device for more](ez://showMoreHelp).",
        3 : "\(Image.bubbleDelete) Delete \(Image.reset) Reset\n\(Image.one) Change counter run mode.\n\(Text("ex: If a counter runs in stopwatch mode, select 'Timer' > enter a new duration. The counter will run in timer mode.").foregroundStyle(.secondary))\n\(Image.two) Deleting or resetting a counter will not remove calendar events.",
        4: " Drag panel down to move.\nTo cancel session move, tap outside panel.\n[Shake device for more](ez://showMoreHelp)"
    ]
        
    private var hint:LocalizedStringKey? {
        guard !secretary.overlays.isEmpty else { return dict[0] }
        
        switch secretary.overlays.last!.kind {
            case .palette:
                switch secretary.scrollPosition {
                    case .runModes:
                        return dict[1]
                    case .durationPicker:
                        return dict[2]
                    default:
                        return nil
                }
                
            case .control:
                switch secretary.controlScrollPosition {
                    case .durationPicker: return dict[2]
                    default: return dict[3]
                }
                
            case .delayAndColor:
                return dict[2]
                
            case .moveOverlay:
                return dict[4]
                
            default: return nil
        }
    }
    
    private var fontColor:Color {
        secretary.path.isEmpty ? .white : .primary
    }
}

extension CGSize {
    func add(_ size:CGSize) -> CGSize {
        CGSize(width: self.width + size.width,
               height: self.height + size.height
        )
    }
}

#Preview {
    BottomHintOverlay()
        .environment(ViewModel.shared)
}
