//
//  ControlOverlay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 20.10.2024.
//

import SwiftUI
import MyPackage

struct ControlOverlay: View {
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(ViewModel.self) private var viewModel
    let bubble:Bubble
    
    //MARK: - Lego
    var body: some View {
        AdaptableOverlay(transition: .trailing, .control) {
            VStack {
                CapsuleTitle(.bubble(bubble))
                buttons
            }
        } bottom: {
            EditCountersOverlay(bubble: bubble)
        } dragAction: {
            viewModel.secretary.stripOverlay()
        }
    }
    
    //MARK: -
    private var buttons:some View {
        HStack {
            Button {
                viewModel.delete(bubble)
                viewModel.secretary.control(.hide, for: nil)
            } label: {
                Label.init("Delete", systemImage: "trash")
                    .modifier(ControlModifier(.red))
            }
            
            Button {
                viewModel.reset(bubble)
                viewModel.secretary.control(.hide, for: nil)
            } label: {
                Label.init("Reset", systemImage: "arrow.circlepath")
                    .modifier(ControlModifier(.blue))
            }
            .opacity(bubble.isBrandNew ? 0.4 : 1.0)
            .disabled(bubble.isBrandNew ? true : false)
        }
        .font(.overlayTitle)
        .foregroundStyle(.white)
    }
    
    //MARK: - Methods
    private var width:CGFloat {
        verticalSizeClass == .regular ? 400 : 700
    }
    
    private var layout:AnyLayout {
        verticalSizeClass == .regular ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout())
    }
}

struct ControlModifier:ViewModifier {
    enum Kind {
        case red
        case blue
    }
    
    init(_ kind: Kind = .red) {
        self.kind = kind
    }
    
    private let kind:Kind
    
    func body(content: Content) -> some View {
        let color = kind == .red ? Color.lightRed : .lightBlue
        
        return content
            .labelStyle(.titleOnly)
            .frame(maxWidth: .infinity)
            .frame(height: 74)
            .background(color, in: .rect(cornerRadius: 4))
    }
}

extension ControlOverlay {
    struct MinutesGrid:View {
        @AppStorage(Storagekey.controlFirstTime) private var firstTime = true
        @Binding private var selectedTab:String
        
        @Environment(ViewModel.self) private var viewModel
        private let bubble:Bubble
        
        //MARK: -
        var body: some View {
            Grid(horizontalSpacing: 1, verticalSpacing: 1) {
                CounterSymbols()
                Presets()
            }
            .font(.system(size: .textSizeBig))
            .buttonStyle(GridDigit())
        }
        
        //MARK: -
        init(_ bubble: Bubble, _ selectedTab:Binding<String> ) {
            self.bubble = bubble
            _selectedTab = selectedTab
        }
        
        //MARK: -
        private func handleTimerButtonTapped() {
            
        }
                
        @ViewBuilder
        private func digitLabel(for digit:Int) -> some View {
            switch digit {
                case -2: Image(systemName: "stopwatch")
                case -1: Image(systemName: "timer")
                default: Text(String(digit))
            }
        }
        
        private func underLabelText(_ digit:Int) -> String? {
            guard digit < 6 else { return nil }
            
            switch digit {
                case -2: return nil // "Stopwatch"
                case -1: return nil // "Timer"
                default: return "Min"
            }
        }
        
        struct SmallCheckmark: View {
            var body: some View {
                Label("Tap", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .font(.system(size: 22, weight: .bold))
                    .labelStyle(.iconOnly)
                    .allowsHitTesting(false)
                    .padding(4)
            }
        }
        
        @ViewBuilder
        private var underLabel:some View {
            if firstTime {
                Text("Swipe \(Image.leftSwipe)")
                    .font(.system(size: 18))
                    .padding(.top, 4)
                    .foregroundStyle(.secondary)
            }
        }
        
        //MARK: -
        private let minutes = [
            [5, 10, 15, 20], [25, 30, 35, 40], [45, 50, 55, 60]
        ]
    }
}

extension ControlOverlay {
    struct CounterSymbols:View {
        var body: some View {
            GridRow {
                Button {
                    print("change to stopwatch")
                } label: {
                    Label("Stopwatch", systemImage: "stopwatch")
                }
                
                Button {
                    print("change to Timer")
                } label: {
                    Label("Timer", systemImage: "timer")
                }
            }
            .labelStyle(VStyle())
            .gridCellColumns(2)
        }
    }
    
    //preset timer durations (minutes)
    struct Presets:View {
        private let minutes = [
            [5, 10, 15, 20], [25, 30, 35, 40], [45, 50, 55, 60]
        ]
        
        var body: some View {
            ForEach(minutes, id:\.self) { row in
                GridRow {
                    ForEach(row, id:\.self) { digit in
                        Button {
                            print("digit \(digit) tapped")
                        } label: {
                            Text("\(digit)")
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    let bubble = Bubble(.stopwatch, .cayenne)
    ControlOverlay(bubble: bubble)
        .environment(ViewModel.shared)
}
