//
//  ControlOverlay2.swift
//  EZ
//
//  Created by Cristian Lapusan on 10.06.2025.
//1 nullify first the reference to the bubble, otherwise app crashes since that object no longer exists. the you can delete or whatever

import SwiftUI
import MyPackage
import SwiftData

struct ControlOverlay: View {
    typealias CapsuleTitle = StartDelayOverlay.CapsuleTitle
    typealias Manager = DurationPickerOverlay.Manager
    
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(ViewModel.self) private var viewModel
        
    @State private var segmentSelection = "recents"
    @State private var scrollPosition:Position? = .control
    
    private let bubble:Bubble
    
    //MARK: -
    var body: some View {
        AdaptableOverlay1 {
            VStack {
                Handle()
                
                ScrollView(.horizontal) {
                    LazyHStack {
                        layout {
                            RunModeView
                            ControlStack(bubble: bubble)
                        }
                        .containerRelativeFrame(.horizontal)
                        .id(Position.control)
                        
                        DurationPickerOverlay(viewModel.secretary.manager)
                        .containerRelativeFrame(.horizontal)
                        .id(Position.durationPicker)
                    }
                    .scrollTargetLayout()
                }
                .fixedSize(horizontal: false, vertical: true)
                .scrollIndicators(.hidden)
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: $scrollPosition)
                .onDisappear {
                    viewModel.secretary.setDPManager(to: nil)
                    viewModel.secretary.controlScrollPosition = nil
                }
            }
            .onAppear {
                let manager = Manager(.changeToTimer(bubble))
                viewModel.secretary.setDPManager(to: manager)
            }
        } bottom: {
            
        } dragAction: {
            viewModel.secretary.controlOverlay(.dismiss)
        }
        .onChange(of: scrollPosition) { oldValue, newValue in
            if newValue == .control {
                viewModel.secretary.manager?.resetWheel()
            }
            viewModel.secretary.controlScrollPosition = newValue
        }
    }
    
    //MARK: -
    @ViewBuilder
    private var RunModeView:some View {
        @Bindable var theBubble = bubble
        
        VStack {
            CounterStack(color) {
                stopwatchAction()
            } timerAction: {
                timerAction()
            }
            
            //⚠️ crash reason? iOS 26 only?
            SegmentedPicker(selectedTab: $theBubble.selectedTab)
            
            let isPresetsVisible = bubble.selectedTab == .presets
            
            PresetsList(bubble: bubble)
                .opacity(isPresetsVisible ? 1.0 : 0.0)
                .overlay {
                    RecentsList(bubble: bubble)
                        .opacity(isPresetsVisible ? 0.0 : 1.0)
                }
        }
    }
    
    //MARK: -
    private var color:Color {
        Color(bubble.color.name)
    }
    
    private var isPortrait:Bool {
        verticalSizeClass == .regular
    }
    
    private var layout:AnyLayout {
        isPortrait ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout())
    }
    
    private var hints:[LocalizedStringKey] {
        if let scrollPosition {
            switch scrollPosition {
                case .control:
                    return [
                        "\(Image.bubbleDelete) Delete | \(Image.reset) Reset",
                        "Change current run mode", "In 'Recents' long tap duration to delete"
                    ]
                case .durationPicker:
                    return ["Drag panel to save","Long tap duration to delete"]
            }
        }
        return [""]
    }
    
    private func stopwatchAction() {
        viewModel.change(bubble, to: .stopwatch)
        viewModel.secretary.controlOverlay(.dismiss)
    }
    
    func dismiss() { viewModel.secretary.controlOverlay(.dismiss) }
    
    private func timerAction() {
        withAnimation {
            scrollPosition = .durationPicker
        }
    }
    
    private var infoText:LocalizedStringKey? {
        switch scrollPosition {
            case .durationPicker:
                viewModel.secretary.showSave ?
                "Drag panel down to save." : "Long tap duration to clear."
            default:
                nil
        }
    }
    
    //MARK: -
    init?(bubble:Bubble?) {
        guard let bubble else { return nil }
        self.bubble = bubble
    }
}

struct StartDelayDisplay:View {
    @Environment(ViewModel.self) private var viewModel
    private let bubble:Bubble
    
    private let initialStartDelay:Int
    @Binding var chosenStartDelay:Int
    
    func removeDelay() {
        if chosenStartDelay == 0 { return }
        
        chosenStartDelay = 0 //clear display
        
        if let startDelay = bubble.startDelay {
            bubble.modelContext?.delete(startDelay)
            try? bubble.modelContext?.save()
        }
    }
    
    //MARK: -
    var body: some View {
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
    }
    
    //MARK: - Lego
    private var content:some View {
        VStack(spacing: 0) {
            HStack(alignment: .lastTextBaseline) {
                welcomeText
                
                Spacer()
                Text("\(chosenStartDelay)")
                    .font(.system(size: 50, weight: .semibold))
                    .monospacedDigit()
                    .layoutPriority(2)
                
                Text("sec")
                    .font(.system(size: 24, weight: .medium))
                    .minimumScaleFactor(0.1)
            }
            .padding([.leading, .trailing])
            .lineLimit(1)
            .padding(.bottom, 14)
            .overlay(alignment: .bottom) {
                divider().offset(y: 6)
            }
            
            ButtonStack
        }
        .onDisappear {
            if viewModel.secretary.userTappedBackground {
                viewModel.secretary.userTappedBackground = false
                return
            }
            
            guard initialStartDelay != chosenStartDelay else { return }
            
            let startDelay = TimeInterval(chosenStartDelay)
            viewModel.save(startDelay:startDelay, for: bubble)
        }
        .disabled(bubble.isRunning ? true : false)
        .overlay {
            if bubble.isRunning {
                Text("To set start delay, [pause counter](ez://pauseCounter) first.")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.ultraThinMaterial, in: .rect(cornerRadius: 8))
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
                    chosenStartDelay += (Int(value) ?? 0)
                } label: {
                    Text("\(value)")
                        .frame(maxWidth: .infinity)
                        .fontWeight(.medium)
                }
                .buttonStyle(.bordered)
            }
        }
        .myFont()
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
    
    ControlOverlay(bubble: bubble)
        .environment(ViewModel.shared)
}

struct CounterStack:View {
    let color:Color
    let stopwatchAction:() -> ()
    let timerAction:() -> ()
    
    init(_ color: Color, _ stopwatchAction: @escaping () -> Void, timerAction: @escaping () -> Void) {
        self.color = color
        self.stopwatchAction = stopwatchAction
        self.timerAction = timerAction
    }
    
    var body: some View {
        HStack {
            Button {
                stopwatchAction()
            } label: {
                RoundedRectangle(cornerRadius: 12)
                    .fill(color)
                    .overlay {
                        Text("Stopw")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                    }
            }
            
            Button {
                timerAction()
            } label: {
                RoundedRectangle(cornerRadius: 12)
                    .fill(color)
                    .overlay {
                        Text("Timer")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                    }
            }
        }
        .frame(height: 80)
    }
}

extension ControlOverlay {
    ///stopwatch and timer
    struct ButtonStack: View {
        @Environment(ViewModel.self) private var viewModel
        
        private let bubble:Bubble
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
        let bubble:Bubble
        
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
        
        let bubble:Bubble
        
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
                .overlay(alignment: .bottom) {
                    if recentDurations.count < 3 {
                        Text("Long tap duration to clear.")
                            .foregroundStyle(.secondary)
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
                Text("Recent durations are shown here. Tap 'Timer' to add new duration.")
                    .foregroundStyle(.secondary)
                    .myFont(.title3, lineLimit: 3)
            }
        }
    }
    
    ///renew reset delete
    struct ControlStack:View {
        @Environment(ViewModel.self) private var viewModel
        @Environment(\.verticalSizeClass) private var verticalSizeClass
        @Environment(\.modelContext) private var modelContext
        
        let bubble:Bubble
        
        //MARK: -
        var body: some View {
            layout {
                DeleteButton
                ResetButton
                    .disabled(bubble.state == .brandNew ? true : false)
            }
            .frame(height: heigth)
            .tint(.black)
        }
        
        //MARK: - Lego
        private var DeleteButton:some View {
            Button(role: .destructive) {
                viewModel.secretary.controlOverlayBubble = nil //⚠️ 1
                viewModel.delete(bubble: bubble)
                viewModel.secretary.controlOverlay(.dismiss)
            } label: {
                UnevenRoundedRectangle(cornerRadii: leftRadii)
                    .fill(.red)
                    .overlay {
                        Label("Delete", systemImage: "xmark")
                            .font(.title)
                            .fontWeight(.bold)
                            .labelStyle(AdaptableStyle())
                            .foregroundStyle(.black)
                    }
            }
        }
        
        private var ResetButton:some View {
            Button {
                Task {
                    await viewModel.reset(bubble)
                    viewModel.secretary.controlOverlay(.dismiss)
                    viewModel.secretary.confirmation(show: .bubbleReset)
                }
            } label: {
                UnevenRoundedRectangle(cornerRadii: rightRadii)
                    .fill(bubble.state == .brandNew ? .cyan.opacity(0.4) : .cyan)
                    .overlay {
                        Label("Reset", systemImage: "arrow.uturn.backward")
                            .font(.title)
                            .fontWeight(.bold)
                            .labelStyle(AdaptableStyle())
                    }
            }
        }
        
        //MARK: -
        private var leftRadii:RectangleCornerRadii {
            verticalSizeClass == .regular ? .init(topLeading: 0.0, bottomLeading: 20.0, bottomTrailing: 0.0, topTrailing: 0.0) : .init(topLeading: 20.0, bottomLeading: 0.0, bottomTrailing: 0.0, topTrailing: 20.0)
        }
        
        private var rightRadii:RectangleCornerRadii {
            verticalSizeClass == .regular ? .init(topLeading: 0.0, bottomLeading: 0.0, bottomTrailing: 20.0, topTrailing: 0.0) : .init(topLeading: 0.0, bottomLeading: 20.0, bottomTrailing: 20.0, topTrailing: 0.0)
        }
        
        private var layout:AnyLayout {
            verticalSizeClass == .regular ? AnyLayout(HStackLayout()) : AnyLayout(VStackLayout())
        }
        
        private var heigth:CGFloat {
            verticalSizeClass == .regular ? 70 : 140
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
            .padding([.leading, .trailing])
            .padding([.top, .bottom], 10)
            .overlay(alignment: .trailing) { divider() }
            .interceptsGestures()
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
