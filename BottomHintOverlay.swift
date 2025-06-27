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
                            Image(systemName: "arrow.up.forward.and.arrow.down.backward")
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
        -1: "Hints\nLong tap days to delete. Long tap sections, run modes, or laps for more options.\n[Shake device](ez://showMoreHelp) to hide hints.",
         0 : "Hints\nSwipe on counters for options.\n\nLong tap:\n- counter to end its \(Image.active) active session\n- next to counter to add note or edit Lock Screen Banner\n- note to delete\n- \(Image.lockScreen) symbol to edit Lock Screen Banner\n[Shake device for more](ez://showMoreHelp).",
         1 : "Run Modes.\nA counter can run as a stopwatch or timer. Set an initial run mode, [change it](ez://switchRunMode) later, if you want to. Long tap durations in 'Recents' to delete.",
         2 : "Drag panel down to save. Long tap display to clear. [Shake device](ez://showMoreHelp) to hide hints.",
         3 : "\(Image.bubbleDelete) Delete \(Image.reset) Reset\n\(Image.one) Change counter run mode.\n\(Text("ex: If a counter runs in stopwatch mode, select 'Timer' > enter a new duration. The counter will run in timer mode.").foregroundStyle(.secondary))\n\(Image.two) Deleting or resetting a counter will not remove calendar events.",
         4: "Select counter to move the session to, then drag panel down to move.\nTo cancel session move, tap outside panel. Move operation will be delayed if source and target counters still have active sessions. \n[Shake device](ez://showMoreHelp) to hide hints.",
         5 : "Swipe between tabs.\nTab \(Image.one): Set counter note. Drag panel down to save. Tab \(Image.two): Select a counter to display on device's lock screen. [Shake device](ez://showMoreHelp) to hide hints.",
         6 : "By default, lock screen shows the most recently used counter. Select a different counter to display instead. [Shake device](ez://showMoreHelp) to hide hints.",
         7: "Delay & Color\n\(Image.one) **Delay Counter Start** by seconds. Drag panel down to save. Long tap display to clear.\n\(Image.two) **Change Counter Color**\n[Shake device](ez://showMoreHelp) to hide hints.",
         8: "Control\n\(Image.one) **Change Run Mode.** A counter may run as a stopwatch or timer. Switch run mode with ease.\n\(Text("Example: Select 'Timer' > Enter duration > Drag panel down to save. Up next the counter will run in timer mode with chosen duration.").foregroundStyle(.secondary))\n\(Image.two) **\(Image.bubbleDelete) Delete \(Image.reset) Reset.** Reset clears all counter activity. Delete or reset will not remove calendar events!\n[Shake device](ez://showMoreHelp) to hide hints."
    ]
        
    private var hint:LocalizedStringKey? {
        guard !secretary.overlays.isEmpty else {
            return dict[viewModel.secretary.path.isEmpty ? 0 : -1]
        }
        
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
                    default: return dict[8]
                }
                
            case .delayAndColor:
                return dict[7]

            case .moveOverlay:
                return dict[4]
                
            case .note:
                let show = secretary.notesBubble != nil
                return show ? dict[5] : nil
                
            case .compactBubbleList:
                return dict[6]
                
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
