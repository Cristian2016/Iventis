//
//  DurationPickerOverlay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 12.10.2024.
// dependencies: ViewModel, Secretary, DurationOverlay.Manager, Bubble

import SwiftUI
import MyPackage

struct DurationPickerView: View {
    @Environment(ViewModel.self) private var viewModel
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    @AppStorage(.Key.showInfo) private var showInfo = true

    private let reason:Manager.Reason
    private let bubbleColor:Bubble.Color
    
    private var bubble:Bubble? //edit or change to timer
    
    private let manager:Manager

    //MARK: -
    var body: some View {
        VStack {
            Display(manager: manager)
                .frame(maxWidth: .infinity)
                .interceptsGestures()
                .padding(.bottom)
                .onTapGesture {
                    guard manager.isDurationValid else { return }
                    action()
                    dismiss()
                }
                .onLongPressGesture {
                    UserFeedback.singleHaptic(.medium)
                    manager.resetWheel()
                }

            WheelsStack(manager)

            if showInfo {
                Text("Tap duration to save, or long tap to clear.")
                    .foregroundStyle(.secondary)
                    .font(.body)
                    .lineLimit(3)
            }
        }
        .padding()
        .presentationCompactAdaptation(.popover)
        .background()
        .environment(\.colorScheme, .dark)
    }

    private var isPortrait:Bool {
        verticalSizeClass == .regular
    }

    private var layout:AnyLayout {
        isPortrait ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout())
    }
        
    private func action() {
        guard manager.isDurationValid else { return }
                        
        switch reason {
            case .createTimer(_): createTimer()
            case .changeToTimer(_): changeToTimer()
        }
    }
    
    //MARK: - Methods
    private func createTimer() {
        guard manager.isDurationValid else { return }
        
        Task {
            let limit = await Double(manager.computeLimit)
            let _ = await viewModel.createBubble(.timer(limit), color: bubbleColor)
            viewModel.saveRecentDuration(limit)
        }
    }
    
    private func changeToTimer() {
        guard let bubble, manager.isDurationValid else { return }
        
        Task {
            let limit = await Double(manager.computeLimit)
            viewModel.change(bubble, to: .timer(limit))
            viewModel.saveRecentDuration(limit)
        }
    }
    
    private func dismiss() {
        //both Palette and ControlOverlay have DurationPicker
        viewModel.secretary.setDPManager(to: nil)
        viewModel.secretary.palette(.dismiss)
        viewModel.secretary.controlOverlay(.dismiss)
    }
    
    //MARK: - Init
    init?(_ manager:Manager!) {
        guard manager != nil else { return nil }
        
        self.reason = manager.reason
        self.manager = manager
        
        switch reason {
            case .changeToTimer(let bubble):
                self.bubbleColor = bubble.color
                self.bubble = bubble
                
            case .createTimer(let bubbleColor):
                self.bubbleColor = bubbleColor
        }
    }
}

extension DurationPickerView {
    enum Situation {
        case palette //no initial duration
        case control //initial duration
    }
    
    struct Display: View {
        @Environment(\.verticalSizeClass) private var verticalSizeClass
        var manager:DurationPickerView.Manager
        
        @State private var show = true
        
        // MARK: - Body
        var body: some View {
            ZStack {
                if manager.digits.isEmpty || manager.digits.reduce(0, {
                    $1 + $0
                }) == 0 {
                    Text("Duration")
                } else {
                    HStack {
                        SmallCheckmark(manager: manager)
                        Text(manager.display)
                    }
                }
            }
            .font(.largeTitle)
            .fontWeight(.bold)
        }
    }
    
    struct Digits:View {
        let manager:Manager
        
        var body: some View {
            Grid(horizontalSpacing: 1, verticalSpacing: 1) {
                ForEach(twoDDigits, id: \.self) { digits in
                    GridRow {
                        ForEach(digits, id: \.self) { digit in
                            Digit(digit, manager)
                        }
                    }
                }
                .font(.gridDigit)
            }
        }
        
        private let twoDDigits = [
            ["7", "8", "9"], ["4", "5", "6"],
            ["1", "2", "3"], ["*", "0", "✕"]
        ]
    }
    
    struct Digit:View {
        private let digit:String
        
        @Environment(\.verticalSizeClass) private var verticalSizeClass
        
        private var isHidden:Bool {
            (manager.notAllowedCharacters == .allDigits && digit != "✕") ? true : false
        }
        
        private var isDisabled:Bool {
            manager.notAllowedCharacters.contains(digit.unicodeScalars.first!) ? true : false
        }
        
        let manager:Manager
        
        init?(_ digit: String, _ manager: Manager) {
            self.digit = digit
            self.manager = manager
        }
        
        var body: some View {
            Button {
                didTapDigit()
            } label: {
                ZStack {
                    if digit == "✕" {
                        Image(systemName: "delete.left")
                    } else {
                        Text(digit == "*" ? "00" : digit)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .foregroundStyle(digitColor)
                .disabled(isDisabled)
                .background(fillColor)
            }
        }
        
        private var fillColor:Color {
            //hide all digits except clear button
            if manager.digits.count == 6 || manager.digits == [4,8] {
                return digit == "✕" ? .deleteButtonBackground : .clear
            }
            
            let disabled = Color.buttonBackground.opacity(0.5)
            
            return isDisabled ? disabled : digit == "✕" ? .deleteButtonBackground  : .buttonBackground
        }
        
        private var digitColor:Color {
            //all digits hiden except 'delete'
            if manager.digits.count == 6 || manager.digits == [4,8] {
                return digit == "✕" ? .red : .clear
            }
            
            return isDisabled ? .primary.opacity(0.2) : digit == "✕" ? .red : .primary
        }
        
        // MARK: - Intents
        private func didTapDigit() {
            if isDisabled { return }
            
            switch digit {
                case "✕" : manager.removelastDigit()
                case "*" : manager.addDoubleZero()
                default : manager.appendDigit(Int(digit)!)
            }
        }
    }
}

struct RoundCheckmark:View {
    var body: some View {
        Label("Tap to save", systemImage: "checkmark.circle.fill")
            .labelStyle(.iconOnly)
            .font(.largeTitle)
            .foregroundStyle(.green)
            .allowsHitTesting(false)
    }
}

struct RoundXmark:View {
    let action:() -> ()

    var body: some View {
        Button {
            action()
        } label: {
            Label("Clear", systemImage: "xmark.circle.fill")
        }
        .labelStyle(.iconOnly)
        .font(.largeTitle)
        .tint(.red)
    }
}

extension DurationPickerView {
    struct SmallCheckmark: View {
        let manager:Manager
        
        var body: some View {
            if manager.isDurationValid {
                Label("Tap to save", systemImage: "checkmark.circle.fill")
                    .labelStyle(.iconOnly)
                    .font(.largeTitle)
                    .foregroundStyle(.green)
            }
        }
    }

    struct CancelLabel:View {
        let manager:Manager

        var body: some View {
            if manager.isDurationValid {
                Label("Tap to clear display", systemImage: "xmark.circle.fill")
                    .labelStyle(.iconOnly)
                    .font(.largeTitle)
                    .foregroundStyle(.red)
                    .onTapGesture {
                        UserFeedback.singleHaptic(.medium)
                        manager.resetWheel()
                    }
            }
        }
    }
}


extension DurationPickerView {
    @Observable
    final class Manager: @unchecked Sendable {
        typealias Characters = CharacterSet
        
        
        var digits = [Int]() { didSet {
            updateUI()
            Task {
                await self.updateDisplay()
            }
        }
        }
        let matrix = [36_000, 3600, 600, 60, 10, 1]
        
        var isWheelReset = false
        
        var hours = 0
        
        // MARK: - Observed properties (7)
        var display = ""
        var okHr = ""
        var okMin = ""
        
        var isDisplayEmpty:Bool { digits.isEmpty }
        var isDurationValid = false
        
        func resetWheel() {
            digits = [0,0,0,0,0,0]
            isWheelReset = true
        }
        
        var notAllowedCharacters = Characters(charactersIn: "56789✕")
        
        // MARK: -
        ///updates both display and digitsGrid
        private func updateUI() {
            let digits = self.digits
            
            self.charactersToDisable()
            
            DispatchQueue.global().async {
                let isDurationValid = digits.count%2 == 0 && digits.reduce(0) { $0 + $1 } != 0
                
                DispatchQueue.main.async {
                    self.isDurationValid = isDurationValid
                }
            }
        }
        
        private func updateDisplay() async {
            if !digits.isEmpty && digits.count%2 == 0 {
                
                if digits == [0, 0] {
                    okHr = ""
                    await MainActor.run { self.display = "0h" }
                    return
                }
                
                if digits == [0, 0, 0, 0] {
                    okMin = ""
                    await MainActor.run { self.display = "0h 0m" }
                    return
                }
                
                let limit = await computeLimit
                
                let display = TimeInterval(limit).hms
                
                if digits.count == 2 {
                    okHr = display
                }
                
                if digits.count == 4 {
                    okMin = display
                }
                
                await MainActor.run { self.display = display }
            } else { //count 1 3 5
                
                var updatedDisplay = ""
                
                switch operation {
                    case .add:
                        switch digits.count {
                            case 1:
                                updatedDisplay = self.display + "\(digits[0])⎽h"
                            case 3:
                                updatedDisplay = self.display + " \(digits[2])⎽m"
                            case 5:
                                updatedDisplay = self.display + " \(digits[4])⎽s"
                            default: break
                        }
                        
                    case .remove:
                        switch digits.count {
                            case 1:
                                updatedDisplay = "\(digits[0])⎽h"
                            case 3:
                                updatedDisplay = okHr + " \(digits[2])⎽m"
                            case 5:
                                updatedDisplay = okMin + " \(digits[4])⎽s"
                            default:
                                break
                        }
                }
                
                await MainActor.run {
                    self.display = updatedDisplay
                }
            }
        }
        
        // MARK: - Public API
        func appendDigit(_ value:Int) {
            operation = .add
            digits.append(value)
        }
        
        func addDoubleZero() {
            operation = .add
            digits.append(contentsOf: [0,0])
        }
        
        func removelastDigit() {
            operation = .remove
            digits.removeLast()
        }
                
        var operation = Operation.add
        
        ///if duration is valid, a timer will be created and then DPV dismissed. If duration not valid, silently dismiss DPV
        func shouldComputeInitialClock(color:String) {
            guard !digits.isEmpty else { return }
            let digitsCopy = digits
            
            DispatchQueue.global().async {
                //make sure the entered digits are valid
                let sum = digitsCopy.reduce(0) { $0 + $1 }
                let validDuration = digitsCopy.count.isMultiple(of: 2) && sum != 0
                
                //make sure digits are valid
                guard validDuration else { return }
                
                //compute duration [initialClock] as total seconds
                let initialClock = zip(digitsCopy, self.matrix).reduce(0) { $0 + $1.0 * $1.1 }
                
                //ask viewModel to create timer of color and initialClock
                self.askViewModelToCreateTimer(with:color, and:initialClock)
            }
        }
        
        var computeLimit:Int {
            get async {
                zip(digits, self.matrix).reduce(0) { $0 + $1.0 * $1.1 }
            }
        }
        
        func computeLimit(for first:Int) async -> Int {
            let value = Array(self.digits[0...first])
            return zip(value, self.matrix).reduce(0) { $0 + $1.0 * $1.1 }
        }
        
        func shouldEditDuration(_ bubble:Bubble) {
            let digitsCopy = digits
            
            DispatchQueue.global().async {
                let sum = digitsCopy.reduce(0) { $0 + $1 }
                let validDuration = digitsCopy.count%2 == 0 && sum != 0
                
                //make sure entered duration is valid
                guard validDuration else { return }
                
                //compute duration
                //                let initialClock = zip(digitsCopy, self.matrix).reduce(0) { $0 + $1.0 * $1.1 }
                
                DispatchQueue.main.async {
                    //                    self.askViewModelToEditDuration(for: bubble, initialClock)
                }
            }
        }
        
        // MARK: -
        private func askViewModelToCreateTimer(with color:String, and initialClock: Int) {
            let info : [String : Any] = ["color" : color, "initialClock" : initialClock]
            NotificationCenter.default.post(name: .createTimer, object: nil, userInfo: info)
        } //
        
        private func askViewModelToEditDuration(for bubble:Bubble, _ initialClock:Int) {
            //            let info : [String : Any] = ["rank" : bubble.rank, "initialClock" : initialClock]
            //            NotificationCenter.default.post(name: .editTimerDuration, object: self, userInfo: info)
        }
        
        public func charactersToDisable() {
            if digits == [4,8] {
                notAllowedCharacters = .allDigits
                return
            }
            if digits == [0,0,0,0,0] {
                notAllowedCharacters = Characters(charactersIn: "0*")
                return
            }
            if digits == [0,0,0,0] {
                notAllowedCharacters = (Characters(charactersIn: "6789*"))
                return
            }
            
            switch digits.count {
                case 0:
                    notAllowedCharacters = Characters(charactersIn: "56789✕")
                case 1, 3, 5:
                    notAllowedCharacters = digits == [4] ? Characters(charactersIn: "9*") : Characters(charactersIn: "*")
                case 2:
                    notAllowedCharacters = Characters(charactersIn: "6789")
                case 4:
                    notAllowedCharacters = Characters(charactersIn: "6789")
                case 6:
                    notAllowedCharacters = .allDigits
                default:
                    notAllowedCharacters = Characters(charactersIn: "✕")
            }
        }
        
        var reason:Reason
        
        init?(_ reason:Reason?) {
            guard let reason else { return nil }
            
            self.reason = reason
        }
        
        enum Reason : Hashable, Identifiable {
            
            var id:String { UUID().uuidString }
            
            case createTimer(Bubble.Color) //create timer in PaletteView
            case changeToTimer(Bubble) //change stopwatch to timer
            
            var description:String {
                switch self {
                    case .changeToTimer(_):
                        return "reason change to timer"
                    case .createTimer(_):
                        return "reason create timer"
                }
            }
        }
    }
}

extension DurationPickerView.Manager {
    enum Operation {
        case add
        case remove
    }
}
