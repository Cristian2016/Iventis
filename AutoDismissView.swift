//
//  AutoDismissView.swift
//  EZ
//
//  Created by Cristian Lapusan on 10.05.2025.
//

import SwiftUI
import Combine

struct AutoDismissView<Content:View>: View {
    private let timer:Publishers.Autoconnect<Timer.TimerPublisher>
    private let content:Content
    private let dismissAction:() -> ()
    
    var body: some View {
        content
            .onReceive(timer) { _ in
                withAnimation {
                    dismissAction()
                }
            }
    }
    
    init(_ dismiss:TimeInterval = 4.0, @ViewBuilder _ content:() -> Content, dismissAction: @escaping () -> ()) {
        self.timer = Timer.TimerPublisher(interval: dismiss, runLoop: .main, mode: .common).autoconnect()
        
        self.content = content()
        self.dismissAction = dismissAction
    }
}

//#Preview {
//    AutoDismissView()
//}
