import SwiftUI

// Reusable icon + label tappable item — mirrors Android ActionItem.
struct ActionItemView<Icon: View>: View {
    let label: String
    let labelColor: Color
    let icon: () -> Icon
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                icon()
                Text(label)
                    .font(.system(size: 10))
                    .foregroundStyle(labelColor)
            }
            .padding(8)
        }
        .buttonStyle(.plain)
    }
}
