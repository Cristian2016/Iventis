//
//  ControlOverlay2.swift
//  EZ
//
//  Created by Cristian Lapusan on 10.06.2025.
//1 nullify first the reference to the bubble, otherwise app crashes since that object no longer exists. the you can delete or whatever

import SwiftUI
import MyPackage
import SwiftData

struct RunModeView: View {
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(ViewModel.self) private var viewModel

    private var bubble:Bubble

    //MARK: -
    var body: some View {
        @Bindable var theBubble = bubble
        @Bindable var sec = viewModel.secretary
        let isTimer = bubble.isTimer

        Section {
            VStack {
                HStack {
                    Label("Stopwatch", image: isTimer ? "stopwatch" : "stopwatch.ok")
                        .frame(maxWidth: .infinity)
                        .onTapGesture {
                            stopwatchAction()
                        }
                    divider()

                    Label("Timer", image: isTimer ? "timer.ok" : "timer")
                        .frame(maxWidth: .infinity)
                        .onTapGesture {
                            viewModel.secretary.setDPManager(to: .init(.changeToTimer(bubble)))
                        }
                        .popover(isPresented: $sec.showDP) {
                            if let manager = viewModel.secretary.manager {
                                DurationPickerView(manager)
                            }
                        }
                }
                .padding(.vertical, 6)
                .foregroundStyle(.primary)
                .font(.title2)
                .fontWeight(.medium)
                .lineLimit(1)

                //⚠️ crash reason? iOS 26 only?
                SegmentedPicker(selectedTab: $theBubble.selectedTab)

                let isPresetsVisible = bubble.selectedTab == .presets

                PresetsList(bubble: bubble)
                    .opacity(isPresetsVisible ? 1.0 : 0.0)
                    .overlay {
                        RecentsList(bubble: bubble)
                            .opacity(isPresetsVisible ? 0.0 : 1.0)
                    }
                    .padding(.trailing)
                    .fontWeight(.medium)
            }
            .onDisappear {
                viewModel.secretary.setDPManager(to: nil)
            }
        } header: {
            SessionHeader(title: "Run Mode", info: "Current run mode: \(runMode). \nIn 'Recents' long tap duration to remove.\nWanna run the counter as a 5m timer instead? Go to 'Presets' > choose '5m'.")
        }
    }

    //MARK: -
    private var isPortrait:Bool {
        verticalSizeClass == .regular
    }

    private var runMode:String {
        bubble.isTimer ? "timer" : "stopwatch"
    }

    private func stopwatchAction() {
        viewModel.change(bubble, to: .stopwatch)
        viewModel.secretary.controlOverlay(.dismiss)
    }
    
    func dismiss() { viewModel.secretary.controlOverlay(.dismiss) }
    
    //MARK: -
    init?(bubble:Bubble?) {
        guard let bubble else { return nil }
        self.bubble = bubble
    }
}

struct StartDelayDisplay:View {
    @Environment(ViewModel.self) private var viewModel
    private var bubble:Bubble
    
    private let initialStartDelay:Int
    @Binding var chosenStartDelay:Int

    //MARK: -
    var body: some View {
        Section {
            content
                .onTapGesture {
                    guard initialStartDelay != chosenStartDelay else { return }

                    let startDelay = TimeInterval(chosenStartDelay)
                    viewModel.save(startDelay:startDelay, for: bubble)

                    viewModel.secretary.controlOverlay(.dismiss)
                }
                .onLongPressGesture {
                    UserFeedback.singleHaptic(.medium)
                    removeDelay()
                }
        } header: {
            SessionHeader(title: "Start Delay", info: "Delay start by a number of seconds. Tap start delay to save, or long tap to clear.")
        }
    }

    //MARK: - Lego
    private var content:some View {
        VStack {
            HStack {
                Spacer()

                if chosenStartDelay != initialStartDelay {
                    RoundCheckmark()
                }

                Text("\(chosenStartDelay)s")
                    .font(.system(size: 50, weight: .semibold))
                    .monospacedDigit()
            }
            .padding(.horizontal)
            .padding(.bottom, 14)
            .overlay(alignment: .bottom) { divider().offset(y: 6) }

            ButtonStack
        }
        .disabled(bubble.isRunning ? true : false)
        .overlay {
            if bubble.isRunning {
                Text("To set start delay, [pause counter](ez://pauseCounter) first.")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.ultraThinMaterial, in: ContainerRelativeShape())
                    .myFont(.title2, lineLimit: nil)
            }
        }
        .interceptsGestures()
        .onOpenURL {
            if $0.absoluteString.contains("pauseCounter") {
                UserFeedback.singleHaptic(.medium)
                viewModel.toggle(bubble) //model
                bubble.updater.toggle()
            }
        }
    }
    
    private var welcomeText:some View {
        Text("Start Delay")
            .font(.system(size: 24, weight: .medium))
            .minimumScaleFactor(0.5)
            .lineLimit(2)
    }
    
    private var ButtonStack: some View {
        HStack {
            ForEach(seconds, id: \.self) { value in
                Button {
                    chosenStartDelay += Int(value)!
                } label: {
                    Text("\(value)")
                        .frame(maxWidth: .infinity)
                        .fontWeight(.semibold)
                }
                .buttonStyle(.glassProminent)
            }
        }
        .myFont()
        .padding(6)
    }

    //MARK: -
    func removeDelay() {
        if chosenStartDelay == 0 { return }

        chosenStartDelay = 0 //clear display

        if let startDelay = bubble.startDelay {
            bubble.modelContext?.delete(startDelay)
            try? bubble.modelContext?.save()
        }
    }

    private let seconds = ["5", "10", "20", "45"]
    
    //MARK: -
    init(bubble:Bubble, _ chosenStartDelay:Binding<Int>) {
        self.bubble = bubble
        self.initialStartDelay = Int(bubble.startDelay?.initialClock ?? 0.0)
        _chosenStartDelay = chosenStartDelay
    }
}

#Preview {
    let bubble = Bubble(.timer(200), .blue)
    
    RunModeView(bubble: bubble)
        .environment(ViewModel.shared)
}

struct CounterStack:View {
    let bubble:Bubble
    private let color:Color

    let stopwatchAction:() -> ()
    let timerAction:() -> ()

    //MARK: -
    var body: some View {
        let fillColor = siriColor ? .clear : color
        
        HStack {
            Button {
                stopwatchAction()
            } label: {
                ButtonLabel(fillColor, "Stopw")
            }
            
            Button {
                timerAction()
            } label: {
                ButtonLabel(fillColor, bubble.isTimer ? "Edit" : "Timer")
            }
        }
        .frame(height: 80)
        .tint(.primary)
    }
    
    private func ButtonLabel(_ fillColor:Color, _ title:String) -> some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(fillColor)
            .overlay {
                Text(title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(fontColor)
            }
            .overlay {
                if siriColor {
                    RoundedRectangle(cornerRadius: 12).strokeBorder( .primary, lineWidth: 2)
                }
            }
    }
    
    //MARK: -
    init(_ bubble: Bubble, _ stopwatchAction: @escaping () -> Void, timerAction: @escaping () -> Void) {
        self.bubble = bubble
        self.color = Color(bubble.color.name)

        self.stopwatchAction = stopwatchAction
        self.timerAction = timerAction
        
        print("color \(color) \(color == Color("siri1"))")
    }
    
    //MARK: -
    private var siriColor:Bool {
        color == Color("siri1")
    }
    
    private var fontColor:Color {
        siriColor ? .primary : .white
    }
}

extension RunModeView {
    ///stopwatch and timer
    struct ButtonStack: View {
        @Environment(ViewModel.self) private var viewModel
        
        private var bubble:Bubble
        private let color:Color
        private let changeToStopwatch:() -> ()
        private let changeToTimer:() -> ()
        
        //MARK: -
        var body: some View {
            let color = Color(bubble.color.name)
            let isDisabled = !bubble.isTimer
            
            HStack {
                Button {
                    changeToStopwatch()
                } label: {
                    let value = isDisabled ? Color.gray.opacity(0.4) : color
                    value
                        .clipShape(.rect(cornerRadius: 14))
                        .overlay {
                            Label("Stopw", systemImage: "stopwatch")
                        }
                }
                
                Button {
                    changeToTimer()
                } label: {
                    color
                        .clipShape(.rect(cornerRadius: 14))
                        .overlay {
                            Label("Timer", systemImage: "timer")
                        }
                }
            }
            .foregroundStyle(.white)
            .frame(height: 90)
            .font(.system(size: 30, weight: .semibold))
        }
        
        //MARK: -
        init(_ bubble:Bubble,
             createStopwatchAction: @escaping () -> Void,
             timerAction: @escaping () -> Void) {
            
            self.bubble = bubble
            self.color = Color(bubble.color.name)
            self.changeToStopwatch = createStopwatchAction
            self.changeToTimer = timerAction
        }
    }
    
    struct SegmentedPicker:View {
        @State private var shouldRedraw = false //2
        @Binding var selectedTab:Bubble.SelectedTab
        
        var body: some View {
            let _ = shouldRedraw //2
            
            Picker("More Timers", selection: $selectedTab) {
                Text("Presets")
                    .tag(Bubble.SelectedTab.presets)
                
                Text("Recents")
                    .tag(Bubble.SelectedTab.recents)
            }
            .pickerStyle(.segmented)
            .onChange(of: More.shared.show) { _, newValue in
                if !newValue {
                    shouldRedraw.toggle()
                }
            } //2
        }
    }
    
    struct PresetsList: View {
        @Environment(\.verticalSizeClass) private var verticalSizeClass
        
        @Environment(ViewModel.self) private var viewModel
        var bubble:Bubble
        
        private let kinds:[Kind] = [.min(3), .min(5), .min(10),
                                    .min(15), .min(20), .min(30),
                                    .min(45), .min(60), .min(90),
                                    .min(120), .hiddenView
        ]
        
        //MARK: -
        var body: some View {
            let rowCount = 2
            let outerRange = 0..<rowCount
            let x = kinds.count/rowCount
            let innerRange = 0..<x
            
            ScrollView(.horizontal) {
                VStack(alignment: .leading) {
                    ForEach(outerRange, id: \.self) { outer in
                        HStack {
                            ForEach(innerRange, id: \.self) { inner in
                                let kind = kinds[outer * x + inner]
                                
                                timerLabel(kind)
                                    .onTapGesture { userTapped(kind) }
                            }
                        }
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
        
        //MARK: -
        private func userTapped(_ kind:Kind) {
            if case Kind.min(let duration) = kind {
                changeToTimer(with: duration * 60)
                viewModel.secretary.controlOverlay(.dismiss)
            }
        }
        
        //MARK: -
        @ViewBuilder
        private func timerLabel(_ kind:Kind) -> some View {
            switch kind {
                case .min(let value):
                    TimerButton(duration: (value * 60).hms)
                    
                default:
                    EmptyView()
            }
        }
        
        private func changeToTimer(with duration:TimeInterval) {
            viewModel.change(bubble, to: .timer(duration))
        }
        
        private var isRegular:Bool {
            verticalSizeClass == .regular
        }
        
        enum Kind:Identifiable {
            var id:String { UUID().uuidString }
            
            case stopwatch
            case timer
            case min(TimeInterval)
            case hiddenView
        }
    }
    
    struct RecentsList:View {
        @Environment(ViewModel.self) private var viewModel
        @Environment(\.verticalSizeClass) private var verticalSizeClass
        
        @Query(sort: [SortDescriptor(\RecentDuration.lastUsed, order: .reverse)], animation: .default) private var recentDurations:[RecentDuration]
        
        var bubble:Bubble
        
        private func durations(rows:Int) -> [RecentDuration] {
            let extraDuration = RecentDuration(value: -1)
            var copy = recentDurations
            copy.append(contentsOf: [extraDuration, extraDuration])
            return copy
        }
        
        //MARK: -
        private let rowLength = 3
        private var rowCount:Int { verticalSizeClass == .regular ? 2 :  2 }
        private var gridSize:Int { rowLength * rowCount }
        
        //MARK: -
        var body: some View {
            let rowCount = rowCount
            let rowRange = 0..<rowCount
            let durations = durations(rows: rowCount)
            let rowLength = durations.endIndex/rowCount
            let innerRange = 0..<rowLength
            
            if recentDurations.isEmpty {
                emptyView
            } else {
                ScrollView(.horizontal) {
                    VStack(alignment: .leading) {
                        ForEach(rowRange, id: \.self) { rowIndex in
                            HStack {
                                ForEach(innerRange, id: \.self) { innerIndex in
                                    let index = rowIndex * rowLength + innerIndex
                                    let duration = durations[index]
                                    
                                    timer(value: duration.value)
                                        .onTapGesture {
                                            duration.lastUsed = .now
                                            changeToTimer(value: duration.value)
                                        }
                                        .onLongPressGesture {
                                            UserFeedback.singleHaptic(.medium)
                                            viewModel.delete(duration)
                                        }
                                }
                            }
                        }
                    }
                }
            }
        }
        
        @ViewBuilder
        private func timer(value:TimeInterval) -> some View {
            let show = value != -2
            
            if show {
                TimerButton(duration: value.hms)
                    .opacity(value == -1 ? 0.0 : 1.0)
            }
        }
        
        private var background:some View {
            RoundedRectangle(cornerRadius: 14)
                .fill(.buttonBackground)
        }
        
        private func changeToTimer(value:TimeInterval) {
            viewModel.secretary.controlOverlay(.dismiss)
            viewModel.change(bubble, to: .timer(value))
        }
        
        private var emptyView:some View {
            ContentUnavailableView {
//                let name = bubble.isTimer ? "Edit" : "Timer"
                let name = "Timer"

                Text("Recently used durations are shown here. Tap '\(name)' to add new duration.")
                    .foregroundStyle(.secondary)
                    .myFont(.title3, lineLimit: 3)
            }
        }
    }
    
    enum TabName:String {
        case presets
        case recents
        case counters
        
        var displayName:String {
            self.rawValue.capitalized
        }
    }
    
    enum Position {
        case control
        case durationPicker
    }
}

struct TimerButton:View {
    let duration:String
    
    var body: some View {
        Text(duration)
            .myFont(.title)
            .padding(.horizontal)
            .padding(.vertical, 10)
            .overlay(alignment: .trailing) { divider() }
            .interceptsGestures()
    }
}

///renew reset delete
struct DeleteResetButtons:View {
    @Environment(ViewModel.self) private var viewModel
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.modelContext) private var modelContext

    var bubble:Bubble

    //MARK: -
    var body: some View {
        Section {
            HStack {
                DeleteButton
                ResetButton
            }
            .frame(height: height)
            .tint(.black)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
        } header: {
            SessionHeader(title: "Delete & Reset", info: "Delete and reset do not delete calendar events. Reset removes all sessions.")
        }
    }

    //MARK: - Lego
    private var isPortait:Bool {
        verticalSizeClass == .regular
    }

    private var DeleteButton:some View {
        Color.red
            .clipShape(.rect(cornerRadius: 30))
            .overlay {
                Label("Delete", systemImage: "trash")
                    .font(.title)
                    .fontWeight(.bold)
                    .labelStyle(AdaptableStyle())
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: 180)
            .onTapGesture {
                viewModel.secretary.controlOverlayBubble = nil //⚠️ 1
                viewModel.delete(bubble: bubble)
                viewModel.secretary.controlOverlay(.dismiss)
            }
    }

    private var ResetButton:some View {
        Color.cyan.brightness(-0.15)
            .clipShape(.rect(cornerRadius: 30))
            .overlay {
                Label("Reset", systemImage: "arrow.counterclockwise")
                    .font(.title)
                    .fontWeight(.bold)
                    .labelStyle(AdaptableStyle())
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: 180)
            .onTapGesture {
                Task {
                    await viewModel.reset(bubble)
                    viewModel.secretary.controlOverlay(.dismiss)
                    viewModel.secretary.confirmation(show: .bubbleReset)
                }
            }
        .opacity(bubble.state == .brandNew ? 0.3 : 1.0)
        .disabled(bubble.state == .brandNew ? true : false)
    }

    //MARK: -
    private var leftRadii:RectangleCornerRadii {
        verticalSizeClass == .regular ? .init(topLeading: 0.0, bottomLeading: 20.0, bottomTrailing: 0.0, topTrailing: 0.0) : .init(topLeading: 20.0, bottomLeading: 0.0, bottomTrailing: 0.0, topTrailing: 20.0)
    }

    private var rightRadii:RectangleCornerRadii {
        verticalSizeClass == .regular ? .init(topLeading: 0.0, bottomLeading: 0.0, bottomTrailing: 20.0, topTrailing: 0.0) : .init(topLeading: 0.0, bottomLeading: 20.0, bottomTrailing: 20.0, topTrailing: 0.0)
    }

    private var height:CGFloat {
        verticalSizeClass == .regular ? 70 : 200
    }
}

struct AdaptableStyle:LabelStyle {
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    
    func makeBody(configuration: Configuration) -> some View {
        if verticalSizeClass == .regular {
            configuration.icon
        } else {
            HStack {
                configuration.icon
                configuration.title
            }
        }
    }
}
