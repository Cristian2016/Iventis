//
//  ConfrmationLabel.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 21.10.2024.
//

import SwiftUI
import MyPackage

struct ConfirmationLabel: View {
    let content:Content
    
    var body: some View {
        VStack {
            Image(content.imageName)
                .font(.overlayTitle)
            Text(content.message)
                .font(.overlaySubTitle)
        }
        .padding()
        .background(.regularMaterial, in: .rect(cornerRadius: 10))
        .allowsHitTesting(false)
    }
}

extension ConfirmationLabel {
    struct Content {
        let imageName:String
        let message:String
        
        static let autolockOff = Content(imageName: "noSleep", message: "Display Sleep Not Allowed")
        static let autolockON = Content(imageName: "allowedToSleep", message: "Display Sleep Allowed")
        static let rotatePhone = Content(imageName: "rotatePhone", message: "Rotate phone to landscape to see hints.")
    }
}

#Preview {
    ConfirmationLabel(content: .autolockOff)
}
