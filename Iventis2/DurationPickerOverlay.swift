//
//  DurationPickerOverlay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 12.10.2024.
// dependencies: ViewModel, Secretary, DurationOverlay.Manager, Bubble

import SwiftUI
import MyPackage

struct DurationPickerOverlay: View {
    @Environment(ViewModel.self) private var viewModel
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    
    private let reason:Manager.Reason
    private let bubbleColor:Bubble.Color
    
    private let manager:Manager
    
    @State private var inputMethod = "Wheel"
        
    //MARK: -
    var body: some View {
        AdaptableOverlay(.durationPicker) {
            VStack {
                AnimatableView {
                    VStack {
                        CapsuleTitle(.palette(bubbleColor))
                        Display(manager: manager)
                    }
                } onTap: {
                    createTimer()
                    dismiss(delay: 0.3)
                }
            }
        }
        bottom: {
            TabView(selection: $inputMethod) {
                WheelsStack(manager).tag("Wheel")
                Digits(manager: manager).tag("Digits")
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            
        } dragAction: {
            createTimer()
            dismiss()
            viewModel.secretary.toggleDurationOverlay(nil)
        }
        .onChange(of: manager.isDurationValid) {
            viewModel.secretary.showSave = $1 ? true : false
        }
        .onChange(of: inputMethod) {
            setManagerDigits($1)
        }
    }
    
    private func setManagerDigits(_ inputMethod:String) {
        if inputMethod == "Wheel" {
            manager.digits = [0,0,0,0,0,0]
        } else {
            manager.digits = []
        }
    }
    
    //MARK: - Methods
    private func createTimer() {
        guard manager.isDurationValid else { return }
        
        Task {
            let limit = await Double(manager.computeLimit)
            let _ = await viewModel.create(.timer(limit), color: bubbleColor)
            viewModel.saveRecentDuration(limit)
        }
    }
    
    private func dismiss(delay: Double = 0) {
        guard manager.isDurationValid else { return }
        
        delayExecution(.seconds(delay)) {
            viewModel.secretary.toggleDurationOverlay(nil)
            viewModel.secretary.pallete(.hide)
        }
    }
    
    //MARK: - Init
    init?(_ manager:Manager!) {
        guard manager != nil else { return nil }
        
        self.reason = manager.reason
        self.manager = manager
        
        switch reason {
            case .changeToTimer(let bubble):
                self.bubbleColor = bubble.color
            case .createTimer(let bubbleColor):
                self.bubbleColor = bubbleColor
            case .editExistingTimer(let bubble):
                self.bubbleColor = bubble.color
        }
    }
}

extension DurationPickerOverlay {
    enum Situation {
        case palette //no initial duration
        case control //initial duration
    }
    
    struct Display: View {
        @Environment(\.verticalSizeClass) private var verticalSizeClass
        var manager:DurationPickerOverlay.Manager
        
        @State private var show = true
        
        // MARK: - Body
        var body: some View {
            ZStack {
                if manager.digits.isEmpty || manager.digits.reduce(0, {
                    $1 + $0
                }) == 0 {
                    welcomeText
                } else {
                    durationLabel
                }
            }
            .frame(maxWidth: .infinity, minHeight: 60)
            .contentShape(.rect)
            .font(.overlayTitle)
            .minimumScaleFactor(0.1)
        }
        
        // MARK: - Lego
        private var welcomeText:some View {
            VanishingHintView(show: $show) {
                Text("Set")
            } _: {
                Text("Duration")
            }
        }
        
        private var durationLabel:some View {
            HStack {
                Text(manager.display)
                SmallCheckmark(manager: manager)
            }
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
            .simultaneousGesture(
                LongPressGesture()
                    .onEnded { _ in
                        if digit == "✕" { clearDisplay() }
                    }
            )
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
        
        private func clearDisplay() {
            if digit == "✕" {
                UserFeedback.singleHaptic(.soft)
                manager.reset()
            }
        }
    }
}

extension DurationPickerOverlay {
    struct SmallCheckmark: View {
        let manager:Manager
        
        var body: some View {
            if manager.isDurationValid {
                Label("Drag down to save", systemImage: "checkmark.circle.fill")
                    .labelStyle(.iconOnly)
                    .font(.system(size: 30))
                    .foregroundStyle(.green)
            }
        }
    }
    
    struct HintText:View {
        let manager:Manager
        
        var body: some View {
            if manager.digits.count == 6 || manager.digits == [4, 8] {
                Text("Pull down to save, or tap displayed duration. Swipe horizontally to clear, or touch and hold \(Image(systemName: "delete.left")) delete button.")
                    .font(.overlaySubTitle)
                    .foregroundStyle(.secondary)
                    .padding()
            }
        }
    }
}


extension DurationPickerOverlay {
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
        
        var hours = 0
        
        // MARK: - Observed properties (7)
        var display = ""
        var okHr = ""
        var okMin = ""
        
        var isDisplayEmpty:Bool { digits.isEmpty }
        var isDurationValid = false
        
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
        
        func reset() {
            digits = []
            display = ""
            operation = .add
            
            isDurationValid = false
            notAllowedCharacters = Characters(charactersIn: "56789✕")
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
                
                //digits are valid
                UserFeedback.singleHaptic(.light)
                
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
            print("Manager init")
            guard let reason else { return nil }
            
            self.reason = reason
        }
        
        enum Reason : Hashable, Identifiable {
            
            var id:String { UUID().uuidString }
            
            case createTimer(Bubble.Color) //create timer in PaletteView
            case editExistingTimer(Bubble) //edit an existing timer
            case changeToTimer(Bubble) //change stopwatch to timer
            
            var description:String {
                switch self {
                    case .changeToTimer(_):
                        return "reason change to timer"
                    case .createTimer(_):
                        return "reason create timer"
                    case .editExistingTimer(_):
                        return "reason edit existing timer"
                }
            }
        }
    }
}

extension DurationPickerOverlay.Manager {
    enum Operation {
        case add
        case remove
    }
}
