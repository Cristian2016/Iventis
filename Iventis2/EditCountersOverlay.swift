//
//  EditCountersOverlay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 17.11.2024.
//

import SwiftUI
import MyPackage
import SwiftData

struct EditCountersOverlay: View {
    @Environment(ViewModel.self) private var viewModel
    @State private var selectedTab:Bubble.SelectedTab
    
    private var bubble:Bubble!
    private var selectedColor:Bubble.Color
    
    //MARK: -
    var body: some View {
        if let bubble {
            VStack {
                pickerView
                TabViews(selectedTab: $selectedTab, bubble: bubble)
            }
            .onChange(of: selectedTab) { bubble.selectedTab = $1 }
        }
    }
    
    //MARK: -
    init(bubble: Bubble) {
        self.bubble = bubble
        self.selectedColor = bubble.color
        _selectedTab = State(initialValue: bubble.selectedTab)
    }
    
    //MARK: -
    private var pickerView:some View {
        Picker("More Timers", selection: $selectedTab) {
            Text(Bubble.SelectedTab.minutes.rawValue).tag(Bubble.SelectedTab.minutes)
            Text(Bubble.SelectedTab.recents.rawValue).tag(Bubble.SelectedTab.recents)
        }
        .pickerStyle(.segmented)
    }
}

extension EditCountersOverlay {
    struct TabViews: View {
        @Binding var selectedTab:Bubble.SelectedTab
        var bubble:Bubble
        
        //MARK: -
        var body: some View {
            TabView(selection: $selectedTab) {
                MinutesGrid(.constant(""), bubble: bubble)
                    .tag(Bubble.SelectedTab.minutes)
                
//                RecentsView(bubble: bubble)
//                    .tag(Bubble.SelectedTab.recents)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
    }
    
    struct MinutesGrid:View {
        @Environment(ViewModel.self) private var viewModel
        @Binding private var selectedTab:String

        var bubble:Bubble
        
        //MARK: -
        var body: some View {
            Grid(horizontalSpacing: 1, verticalSpacing: 1) {
                Presets(bubble: bubble)
            }
            .font(.gridDigit)
            .buttonStyle(GridDigit())
            .tint(.primary)
        }
        
        //MARK: -
        init(_ selectedTab:Binding<String>, bubble:Bubble) {
            self.bubble = bubble
            _selectedTab = selectedTab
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
    }
    
    struct Presets:View {
        @Environment(ViewModel.self) private var viewModel
        var bubble:Bubble
        
        private let minutes = [
            [5, 10, 15, 20], [25, 30, 35, 40], [45, 50, 55, 60]
        ]
        
        var body: some View {
            ForEach(minutes, id:\.self) { row in
                GridRow {
                    ForEach(row, id:\.self) { digit in
                        Button {
                            let limit = TimeInterval(digit * 60)
                            bubble.currentClock = limit
                            bubble.initialClock = limit
                            dismiss()
                        } label: {
                            if digit == 5 {
                                VanishingUnderlabel {
                                    Text("\(digit)")
                                } bottom: {
                                    Text("Min")
                                        .font(.system(size: 18))
                                }
                            } else {
                                Text("\(digit)")
                            }
                        }
                    }
                }
            }
        }
        
        func dismiss() {
            viewModel.secretary.toggleDurationOverlay(nil)
            viewModel.secretary.pallete(.hide)
        }
    }
}
//
//#Preview {
//    EditCountersOverlay()
//}
