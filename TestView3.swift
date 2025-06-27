//
//  TestView.swift
//  EZ
//
//  Created by Cristian Lapusan on 07.05.2025.
//

import SwiftUI

struct SessionCellModifier:ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(10)
            .padding(.leading, 6)
            .background {
                RoundedRectangle(cornerRadius: 10)
                    .fill(.listSectionBackground)
                    .strokeBorder(.quaternary)
            }
    }
}

struct TestView3<Content:View>: View {
    @State private var showHint = false
    
    var body: some View {
        VStack {
            Section {
                content
            } header: {
                VStack(alignment: .leading) {
                    Text(headerText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    if let hintText {
                        Text(hintText)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 10)
                .interceptsGestures()
                .onTapGesture { showHint.toggle() }
            } footer: {
                if let footerText {
                    Text(footerText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 10)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .interceptsGestures()
        .padding(10)
        .popover(isPresented: $showHint) {
            PopoverView(content: .tapLongTap)
        }
    }
    
    private let headerText:LocalizedStringKey
    private let footerText:String?
    
    private let hintText:LocalizedStringKey?
    private let content:Content
    
    init(headerText:LocalizedStringKey,
         footerText:String? = nil,
         hintText:LocalizedStringKey? = nil,
         @ViewBuilder _ content:() -> Content) {
        
        self.headerText = headerText
        self.footerText = footerText
        self.hintText = hintText
        self.content = content()
    }
}

//#Preview {
//    TestView3(headerText: "ENDED SESSIONS", hintText: "Save") {
//        HStack {
//            Text("12:34:45")
//            Spacer()
//            Image.timer
//        }
//    }
//}
