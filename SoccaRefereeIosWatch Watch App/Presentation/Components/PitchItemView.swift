import SwiftUI

// Mirrors Android components/PitchItem.kt.
struct PitchItemView: View {
    let pitch: PitchDto
    let onTap: (PitchDto) -> Void

    var body: some View {
        Button {
            onTap(pitch)
        } label: {
            Text(pitch.pitchName)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color.appWhite)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.appWhite.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.appPrimary.opacity(0.3), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .padding(.vertical, 6)
        .padding(.horizontal, 20)
    }
}
