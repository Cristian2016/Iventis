import UIKit
import SwiftData
import SwiftUI

let calendar = Calendar.current
let day = Calendar.Component.day
let value = calendar.dateComponents([.day, .month], from: .now)
var components = DateComponents()
components.month = 3
let date = calendar.date(from: components)
print(date)
print(value)
date
