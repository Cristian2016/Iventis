//
//  ConfrmationLabel.swift
//  Iventis2
//
//  Created by Cristian Lapusan on 21.10.2024.
//

import SwiftUI
import MyPackage

struct ConfirmationActionLabel: View {
    let content:Content
    @Environment(ViewModel.self) private var viewModel
    
    var body: some View {
        AdaptableOverlay {
            VStack {
                Handle()
                if let imageName = content.imageName {
                    Image(imageName).font(.overlayTitle)
                }
                
                Text(content.message)
                    .font(.overlaySubTitle)
                
                Button(role: .destructive) {
                    content.action()
                    viewModel.secretary.confirmationActionLabel = nil
                } label: {
                    Label("Delete", systemImage: "xmark")
                        .frame(maxWidth: .infinity)
                        .labelStyle(.titleOnly)
                        .fontWeight(.medium)
                }
                .buttonStyle(.bordered)
            }
        } bottom: {
            
        } dragAction: {
            viewModel.secretary.confirmationActionLabel = nil
        }
        .frame(maxWidth: 330)
        .padding(2)
        .font(.title)
    }
    
    init?(_ content: Content?) {
        guard let content else { return nil }
        self.content = content
    }
}

extension ConfirmationActionLabel {
    struct Content {
        var imageName:String?
        let message:String
        let action:() -> ()
        
        init(_ imageName: String? = nil, message: String, _ action: @escaping () -> ()) {
            self.imageName = imageName
            self.message = message
            self.action = action
        }
        
        @MainActor
        static let deleteLaps = Content(message: "Delete Laps?") {  }
        @MainActor
        static let deleteSession = Content(message: "Delete Session?") {  }
    }
}

#Preview {
    ConfirmationActionLabel(.deleteLaps)
}
