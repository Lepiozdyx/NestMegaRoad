import SwiftUI
import UIKit

enum NestKeyboard {
    static func dismiss() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

enum NestLayoutMetrics {
  
    static func designScale(for _: GeometryProxy) -> CGFloat {
        let b = UIScreen.main.bounds
        let shortSide = min(b.width, b.height)
        let longSide = max(b.width, b.height)
        return min(shortSide / 390, longSide / 844)
    }
}
