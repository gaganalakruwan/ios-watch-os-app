import SwiftUI

// Mirror of Android theme/Color.kt
extension Color {
    static let appPrimary = Color(hex: 0xCCFE00)
    static let appInfoEmail = Color(hex: 0x0B8FAC)

    static let appEventWarningTxt = Color(hex: 0xF97433)
    static let appEventGoalTxt = Color(hex: 0x1CFF03)
    static let appEventFoulTxt = Color(hex: 0xF02525)

    static let appSeptenary = Color(hex: 0xCC3F08)

    static let appWhite = Color(hex: 0xFFFFFF)
    static let appBlack = Color(hex: 0x121212)
    static let appGray = Color(hex: 0x3A3A3A)

    static let appDarkBlue = Color(hex: 0x020647)
    static let appDarkBlueEventCard = Color(hex: 0x081B35)
    static let appBorderEventCard = Color(hex: 0x21354E)

    static let appLightGreen = Color(hex: 0x1CFF03)
    static let appRed = Color(hex: 0xF02525)

    static let appListingRed = Color(hex: 0xFF2929)
    static let appListingYellow = Color(hex: 0xF2D644)

    static let appGrayReferee = Color(hex: 0x757575, alpha: 0.7)

    static let appLabelBackBlue = Color(hex: 0x06182C)
    static let appIconGray = Color(hex: 0xFFFFFF, alpha: 0.19)

    static let appBackground = Color(hex: 0x130F2E)
    static let appButtonText = Color(hex: 0x000000)
    static let appTextBack = Color(hex: 0xCCFE00, alpha: 0.2)
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let red = Double((hex >> 16) & 0xFF) / 255.0
        let green = Double((hex >> 8) & 0xFF) / 255.0
        let blue = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}
