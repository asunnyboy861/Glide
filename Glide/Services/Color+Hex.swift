import SwiftUI

extension Color {
    init(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("#") { s.removeFirst() }
        guard let v = UInt32(s, radix: 16) else {
            self = .accentColor
            return
        }
        self.init(
            red: Double((v >> 16) & 0xFF) / 255,
            green: Double((v >> 8) & 0xFF) / 255,
            blue: Double(v & 0xFF) / 255
        )
    }

    func opacityForIntensity(_ intensity: Int) -> Double {
        switch intensity {
        case 0: return 0.12
        case 1: return 0.30
        case 2: return 0.50
        case 3: return 0.70
        case 4: return 0.85
        case 5: return 1.0
        default: return 0.12
        }
    }
}

extension String {
    func toColor() -> Color { Color(hex: self) }
}
