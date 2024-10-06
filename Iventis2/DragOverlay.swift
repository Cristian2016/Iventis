//
//  DraggableOverlay.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 26.10.2024.
//⚠️ offset and then gesture. Never gesture and then offset!
//1 continuous update as User drags finger across screen


import SwiftUI
import MyPackage

struct DragOverlay<Top:View, Bottom:View>: View {
    @GestureState private var yOffset = CGFloat.zero //previousState
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    
    private let limit = CGFloat(200)
    @State private var allowDrag = true
    
    var body: some View {
        layout {
            top
            bottom
        }
        .padding(10)
        .background {
            Overlay()
        }
        .offset(y: yOffset) //⚠️
        .gesture(dragGesture) //⚠️ why? tap and drag now work?
        .padding(2)
        .transition(.move(edge: .leading))
    }
    
    var dragGesture:some Gesture {
        DragGesture(minimumDistance: 10)
            .updating($yOffset) { currentState, gestureState, transaction in
                guard allowDrag else { return }
                
                let translation = currentState.translation
                // print("translation \(translation)")
                
                if translation.width > 50 {
                    
                } else {
                    gestureState = currentState.translation.height //1
                }
                
                if currentState.translation.height > limit {
                    UserFeedback.singleHaptic(.heavy)
                    action()
                    allowDrag = false
                }
            }
            .onEnded { value in
                if abs(value.translation.width) > 50 {
                    print("delete value")
                    UserFeedback.singleHaptic(.medium)
                }
            }
    }
     
    init(@ViewBuilder _ top: () -> Top,
         @ViewBuilder bottom: () -> Bottom,
         action: @escaping () -> Void) {
        
        self.top = top()
        self.bottom = bottom()
        self.action = action
    }
    
    //MARK: -
    private let top:Top
    private let bottom:Bottom
    private let action:() -> ()
    
    private var layout:AnyLayout {
        portrait ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout())
    }
    
    private var portrait:Bool {
        verticalSizeClass == .regular
    }
}

#Preview {
    DragOverlay {
        Rectangle().aspectRatio(1.0, contentMode: .fit)
    } bottom: {
        Color.red.clipShape(.circle)
    } action: {
        
    }
}

struct VStyle1:LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack {
            configuration.title
            configuration.icon
        }
    }
}

struct VStyle2:LabelStyle {
    var subTitle:String?
    
    func makeBody(configuration: Configuration) -> some View {
        VStack {
            configuration.title
            if let subtitle = subTitle {
                Text(subtitle)
                    .font(.system(size: 16))
                    .foregroundStyle(.secondary)
            }
            configuration.icon
        }
    }
}
