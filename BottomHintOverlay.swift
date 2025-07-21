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

    private let array = [Info(title: "Create calendar events", detail: "1. Counter has an \(Image.active) active session\n2. Auto-cal label has a \(Image.roundCheckmark) green checkmark\n3. Long tap the counter to end the active session and create the calendar event.", image: "autocal"), .init(title: "Show counter on lock screen", detail: "")]

    //MARK: -
    var body: some View {
        if let hint, isPortrait {
            NavigationStack {
                List {
                    Section {
                        Text("IOIOI")
                    }

                    Section {
                        ForEach(array) { item in
                            NavigationLink(value: item) {
                                Text(item.title)
                            }
                        }
                    } header: {
                        Text("How To")
                    }
                }
                .navigationDestination(for: Info.self) { item in
                    ScrollView {
                        Text(item.detail)
                    }
                    .frame(maxHeight: .infinity, alignment: .top)
                    .navigationTitle(item.title)
                    .padding()
                }
            }
            .frame(height: 250)
            .padding(4)
            .background(in: .containerRelative)
            .onOpenURL {
                if $0.absoluteString.contains("switchRunMode") {
                    withAnimation {
                        showPopover.toggle()
                    }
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
        -1: "Info\n- Enable 'Auto-Cal' to automatically create calendar events when sessions end. A counter saves events to the default calendar, unless you choose otherwise. \n- Tap or long tap \(Image.roundCheckmark) symbol to toggle Auto-Cal. \n- Long tap days to delete. Long tap sections, run modes, or laps for more options.\n[Shake device](ez://showMoreHelp) to hide info.",
         0 : "Hints\nLong tap:\n- counter to end \(Image.active) active session\n- next to counter to add note\n- note to delete\n\n[Shake device for more](ez://showMoreHelp).\nDrag hints panel up/down.",
         1 : "Run Modes.\nA counter can run as a stopwatch or timer. Set an initial run mode, [change it](ez://switchRunMode) later, if needed. Long tap durations in 'Recents' to delete.",
         2 : "Long tap display to clear. [Shake device](ez://showMoreHelp) to hide hints.",
         3 : "\(Image.bubbleDelete) Delete \(Image.reset) Reset\n\(Image.one) Change counter run mode.\n\(Text("ex: If a counter runs in stopwatch mode, select 'Timer' > enter a new duration. The counter will run in timer mode.").foregroundStyle(.secondary))\n\(Image.two) Deleting or resetting a counter will not remove calendar events.",
         4: "Select counter to move the session to.\nTo cancel session move, tap outside panel. Move operation will be delayed if source and target counters still have active sessions. \n[Shake device](ez://showMoreHelp) to hide hints.",
         5 : "Add counter note. Tap outside panel to cancel.\n[Shake device](ez://showMoreHelp) to hide hints.",
         6 : "By default, lock screen shows the most recently used counter. Select a different counter to display instead. [Shake device](ez://showMoreHelp) to hide hints.",
         7: "Delay & Color\n\(Image.one) **Delay Counter Start** by seconds. Long tap display to clear.\n\(Image.two) **Change Counter Color**\n[Shake device](ez://showMoreHelp) to hide hints.",
         8: "Counter Control\n\(Image.one) **Change Run Mode.** Run a counter either as a stopwatch or timer.\n\(Text("Example: Run the counter in timer mode: select 'Presets' > choose duration.").foregroundStyle(.secondary))\n\(Image.two) **\(Image.bubbleDelete) Delete \(Image.reset) Reset.** Reset clears counter activity. Deleting or resetting a counter will not remove calendar events!\n[Shake device](ez://showMoreHelp) to hide hints."
    ]
        
    private var hint:LocalizedStringKey? {
        if secretary.path.isEmpty {
            dict[-1]
        } else {
            dict[0]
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
