//
//  CountNounText.swift
//  EZ
//
//  Created by Cristian Lapusan on 24.03.2025.
//

import SwiftUI

//automatic grammar agreemenet. plural or singular correct nouns
struct CountNounText:View {
    private let count:Int
    private let noun:String
    
    private var prefix:String?
    
    var body: some View {
        Text("\(prefix ?? "")^[\(count) \(noun)](inflect:true)")
    }
    
    init(prefix:String? = nil, _ count: Int, _ noun: String) {
        self.count = count
        self.noun = noun
        
        self.prefix = prefix
    }
}

#Preview {
    CountNounText(23, "Person")
}
