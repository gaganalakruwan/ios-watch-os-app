import Foundation
import Observation
import SwiftUI

// Mirrors Android MatchEventsViewModel.kt.
@Observable
final class MatchEventsViewModel {
    private let appStore: AppStore

    init(appStore: AppStore) {
        self.appStore = appStore
    }

    func getTeamColor(_ kitId: Int?) -> Color {
        let fallback = Color(red: 0.118, green: 0.227, blue: 0.373)
        let hex = appStore.allTshirtColors.first { $0.id == kitId }?.hex
        return hexToColor(hex, fallback: fallback)
    }

    private func hexToColor(_ hex: String?, fallback: Color) -> Color {
        guard let hex, !hex.isEmpty else { return fallback }
        var cleaned = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        if cleaned.count == 6 { cleaned = "FF" + cleaned }
        guard let value = UInt32(cleaned, radix: 16) else { return fallback }
        let a = Double((value >> 24) & 0xFF) / 255.0
        let r = Double((value >> 16) & 0xFF) / 255.0
        let g = Double((value >> 8) & 0xFF) / 255.0
        let b = Double(value & 0xFF) / 255.0
        return Color(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}
