//
//  CountersOverlay1.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 13.11.2024.
//

import SwiftUI
import MyPackage

extension CountersOverlay1 {
    struct Display: View {
        @Environment(\.verticalSizeClass) private var verticalSizeClass
        var manager:DurationPickerOverlay.Manager
        
        @State private var show = true
        
        // MARK: - Body
        var body: some View {
            HStack {
                if !manager.digits.isEmpty {
                    Text(manager.display)
                } else {
                    VanishingHintView(show: $show) {
                        Text("Set")
                    } _: {
                        Text("Duration")
                    }
                }
                // SmallCheckmark(manager: manager)
            }
            .frame(maxWidth: .infinity)
            .padding([.leading, .trailing])
        }
    }
}

struct CountersOverlay1: View {
    @Binding var colorSelection:Bubble.Color?
    let manager = DurationPickerOverlay.Manager(.createTimer(.red))
    @Environment(ViewModel.self) private var viewModel
    
    private var stopwatchButton:some View {
        Button {
            createStopwatch()
            UserFeedback.singleHaptic(.medium)
        } label: {
            Label("Stopwatch", systemImage: "stopwatch")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .transition(.asymmetric(insertion: .slide, removal: .move(edge: .leading)))
    }
    
    private var timerButton:some View {
        Button {
            UserFeedback.singleHaptic(.medium)
            createTimer()
        } label: {
            Label("Timer", systemImage: "timer")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .disabled(manager!.isDurationValid ? false : true)
    }
    
    private var timerDuration:some View {
        Display(manager: manager!)
    }
    
    var body: some View {
        let color = Color((colorSelection ?? .claret).name)
        
        AdaptableOverlay {
            VStack {
                HStack {
                    stopwatchButton
                    timerButton
                }
                .labelStyle(VStyle())
                .foregroundStyle(.white)
                .buttonStyle(.borderedProminent)
                .tint(color)
                .frame(height: 80)
                                
                Display(manager: manager!)
            }
            .font(.overlayTitle)
        } bottom: {
            DurationPickerOverlay.Digits(manager: manager!)
        } dragAction: {
            colorSelection = nil
        }
    }
    
    private func createStopwatch() {
        guard let colorSelection else { return }
        
        Task {
            let _ = await viewModel.create(.stopwatch, color: colorSelection)
            dismiss()
        }
    }
    
    private func createTimer() {
        guard let manager = manager, manager.isDurationValid else { return }
        
        Task {
            let limit = await Double(manager.computeLimit)
            let _ = await viewModel.create(.timer(limit), color: colorSelection!)
            viewModel.saveRecentDuration(limit)
        }
        
        dismiss()
    }
    
    private func dismiss(delay: Double = 0.1) {
        delayExecution(.seconds(delay)) {
            viewModel.secretary.toggleDurationOverlay(nil)
            viewModel.secretary.pallete(.hide)
        }
    }
    
    init?(colorSelection: Binding<Bubble.Color?>) {
        guard colorSelection.wrappedValue != nil else { return nil }
        _colorSelection = colorSelection
    }
}

#Preview {
    CountersOverlay1(colorSelection: .constant(.claret))
        .environment(ViewModel.shared)
}
