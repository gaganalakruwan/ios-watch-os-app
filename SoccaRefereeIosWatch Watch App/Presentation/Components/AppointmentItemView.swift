import SwiftUI

// Mirrors Android components/AppointmentItem.kt.
struct AppointmentItemView: View {
    let appointment: Appointment
    let onTap: (Appointment) -> Void

    var body: some View {
        Button {
            onTap(appointment)
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(appointment.type.label)
                    .font(.system(size: 10))
                    .foregroundStyle(Color.appPrimary.opacity(0.7))

                Rectangle()
                    .fill(Color.appPrimary.opacity(0.5))
                    .frame(height: 1)
                    .padding(.vertical, 2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(width: nil)

                Text(appointment.venue.name)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color.appWhite)
                    .lineLimit(1)
                    .truncationMode(.tail)

                Text("\(DateFormatters.formatToAmPm(appointment.startTime)) - \(DateFormatters.formatToAmPm(appointment.endTime))")
                    .font(.system(size: 10))
                    .foregroundStyle(Color.appWhite.opacity(0.7))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
            .background(Color.appWhite.opacity(0.1))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.appLightGreen.opacity(0.3), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
    }
}
