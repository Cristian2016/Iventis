//
//  DPOverlay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 19.12.2024.
//

import SwiftUI
import MyPackage

struct WheelsStack: View {
    @Environment(ViewModel.self) private var viewModel
    
    @State private var hours = 0
    @State private var minutes = 0
    @State private var seconds = 0
    
    private let manager:DurationPickerView.Manager
    private let bubbleColor:Bubble.Color
    private let reason:DurationPickerView.Manager.Reason
    
    var body: some View {
        wheels
            .onChange(of: hours) {
                let string = String(format: "%.2d", $1)
                manager.digits[0...1] = ArraySlice(string.map { Int(String($0))! })
            }
            .onChange(of: minutes) {
                let string = String(format: "%.2d", $1)
                guard manager.digits.endIndex > 3 else { return }
                
                manager.digits[2...3] = ArraySlice(string.map { Int(String($0))! })
            }
            .onChange(of: seconds) {
                let string = String(format: "%.2d", $1)
                manager.digits[4...5] = ArraySlice(string.map { Int(String($0))! })
            }
            .onAppear {
                manager.digits = [0,0,0,0,0,0]
            }
            .onChange(of: manager.isWheelReset) { _, newValue in
                resetWheel(newValue)
            }
    }
    
    private func resetWheel(_ yes:Bool) {
        if yes {
            withAnimation {
                hours = 0
                minutes = 0
                seconds = 0
            }
            
            manager.isWheelReset = false
        }
    }
    
    private var wheels:some View {
        VStack {
            HStack {
                Text("Hr")
                    .frame(maxWidth: .infinity)
                Text("Min")
                    .frame(maxWidth: .infinity)
                Text("Sec")
                    .frame(maxWidth: .infinity)
            }
            .foregroundStyle(.secondary)

            HStack {
                Picker("Hr", selection: $hours) {
                    ForEach(0..<49) { value in
                        Text("\(value)")
                    }
                }

                Picker("Min", selection: $minutes) {
                    ForEach(0..<60) { value in
                        Text("\(value)")
                    }
                }

                Picker("Sec", selection: $seconds) {
                    ForEach(0..<60) { value in
                        Text("\(value)")
                    }
                }
            }
        }
        .pickerStyle(.wheel)
        .font(.minOverlayTitle)
    }
    
    private func createTimer() {
        guard manager.isDurationValid else { return }
        
        Task {
            let limit = await Double(manager.computeLimit)
            let _ = await viewModel.createBubble(.timer(limit), color: bubbleColor)
            viewModel.saveRecentDuration(limit)
        }
    }
    
    //MARK: - init
    init?(_ manager:DurationPickerView.Manager) {
        self.reason = manager.reason
        self.manager = manager
        
        switch reason {
            case .changeToTimer(let bubble):
                self.bubbleColor = bubble.color
            case .createTimer(let bubbleColor):
                self.bubbleColor = bubbleColor
        }
    }
}
