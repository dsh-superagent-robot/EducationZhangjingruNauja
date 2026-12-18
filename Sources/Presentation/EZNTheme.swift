// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI

enum EZNTheme {
    static let primary = Color.eznHex(0x004080)
    static let secondaryBlue = Color.eznHex(0x56ADFF)
    static let paleBlue = Color.eznHex(0xE6F4FF)
    static let pageBackground = Color.eznHex(0xF4F6F8)
    static let card = Color.white
    static let textPrimary = Color.eznHex(0x1E1E1E)
    static let textSecondary = Color.eznHex(0x66707A)
    static let divider = Color.eznHex(0xE2E6E9)
    static let danger = Color.eznHex(0xD1153F)
    static let lightDanger = Color.eznHex(0xFFEAEA)
    static let success = Color.eznHex(0x00B578)
    static let lightSuccess = Color.eznHex(0xE2F9E4)
    static let warning = Color.eznHex(0xA86700)
    static let lightWarning = Color.eznHex(0xFFF0CA)
    static let gold = Color.eznHex(0xFFE16E)
    static let orange = Color.eznHex(0xFFA930)
    static let purple = Color.eznHex(0x6784FF)
    static let lightPurple = Color.eznHex(0xE9EBFF)
    static let star = Color.eznHex(0xFFD54D)
    static let starGray = Color.eznHex(0xD3DDE6)
    static let tabBar = Color.white
}

extension Color {
    static func eznHex(_ hex: UInt32) -> Color {
        Color(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

extension Date {
    /// 按账号时区（Asia/Shanghai）格式化日期。
    func eznFormat(_ format: String) -> String {
        let eznFormatter = DateFormatter()
        eznFormatter.locale = Locale(identifier: "zh_CN")
        eznFormatter.timeZone = TimeZone(identifier: "Asia/Shanghai") ?? .current
        eznFormatter.dateFormat = format
        return eznFormatter.string(from: self)
    }

    func eznTime() -> String { eznFormat("HH:mm") }
    func eznShortDate() -> String { eznFormat("M月d日") }
    func eznFullDate() -> String { eznFormat("yyyy-MM-dd HH:mm") }
    func eznDayString() -> String { eznFormat("yyyy-MM-dd") }
}

extension Double {
    /// 分 → 人民币展示。
    func eznYuan() -> String {
        String(format: "¥%.2f", self / 100)
    }

    /// 课时以 0.1 课时存储，0 显示为 "--"。
    func eznLessonText() -> String {
        guard self != 0 else { return "--" }
        let eznValue = self / 10
        if eznValue.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.0f", eznValue)
        }
        return String(format: "%.1f", eznValue)
    }
}

extension String {
    var eznTrimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
