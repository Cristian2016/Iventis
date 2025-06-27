//
//  TestView12.swift
//  EZ
//
//  Created by Cristian Lapusan on 30.05.2025.
//

import SwiftUI
import MyPackage

struct CalendarToggle: View {
    @Namespace private var calToggle
    
    @AppStorage(.Key.showBottomHint) private var showHints = true
    
    @State private var isCalToggleExpanded = false
    @State private var showAlert = false //each time the user touches the toggle
    @State private var isToggleOn:Bool
    
    private var bubble:Bubble
    
    @State private var alertText:String?
        
    //MARK: -
    var body: some View {
        XYDraggableView {
            CalToggle
                .alert(alertText ?? "Pula", isPresented: $showAlert) {
                    Button(role: .cancel) {
                        
                    } label: {
                        Text("OK")
                    }
                }
        }
        .padding()
        .padding(.bottom)
        .onLongPressGesture {
            UserFeedback.singleHaptic(.medium)
            isToggleOn.toggle()
        }
    }
    
    //MARK: -
    private var CalToggle:some View {
        VStack {
            if isCalToggleExpanded {
                Toggle(isOn: $isToggleOn) {
                    HStack {
                        Image(image)
                            .foregroundStyle(color, .primary)
                        Label("Auto-Cal", image: image)
                            .labelStyle(.titleOnly)
                        
                        Image.info
                            .onTapGesture {
                                withAnimation {
                                    alertText = "Enable 'Auto-Cal' to save ended sessions as calendar events automatically."
                                    showAlert.toggle()
                                }
                            }
                    }
                    .matchedGeometryEffect(id: "toggle", in: calToggle)
                }
                .padding(14)
                .background(.regularMaterial, in: .capsule)
                .onTapGesture {
                    toggleExpand()
                }
            }
            else {
                Image(image)
                    .matchedGeometryEffect(id: "toggle", in: calToggle)
                    .foregroundStyle(color, .primary)
                    .padding(14)
                    .background(.regularMaterial, in: .circle)
                    .onTapGesture {
                        toggleExpand()
                    }
            }
        }
        .font(.title)
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .environment(\.colorScheme, .dark)
        .interceptsGestures()
        .onChange(of: isToggleOn) { oldValue, newValue in
            toggleCal()
        }
    }
    
    //MARK: -
    private var content:PopoverView.Content {
        bubble.hasCalendar ? .calendarToggleON : .calendarToggleOFF
    }
    
    private func toggleCal() {
        withAnimation {
            bubble.hasCalendar.toggle()
            
            if bubble.hasCalendar {
                alertText = "Ended sessions will be saved as calendar events automatically."
                showAlert.toggle()
            }
        }
    }
    
    private func toggleExpand() {
        withAnimation {
            isCalToggleExpanded.toggle()
        }
    }
                    
    private var color:Color {
        bubble.hasCalendar ? .green : .primary
    }
    
    private var image:String {
        bubble.hasCalendar ? "calendar.enabled" : "calendar.disabled"
    }
    
    //MARK: -
    init(_ bubble:Bubble) {
        self.bubble = bubble
        _isToggleOn = State(initialValue: bubble.hasCalendar)
    }
}

#Preview {
    let bubble = Bubble(.stopwatch, .red)
    CalendarToggle(bubble)
        .environment(ViewModel.shared)
}
