import Foundation
import Observation

// Mirrors Android PitchViewModal.kt.
@Observable
final class PitchViewModel {
    var pitchData: [PitchDto] = []
    var isLoading: Bool = false
    var message: String?

    private let repository: AppointmentRepository
    private let tokenStore: TokenStore

    init(
        repository: AppointmentRepository = AppointmentRepository(),
        tokenStore: TokenStore = .shared
    ) {
        self.repository = repository
        self.tokenStore = tokenStore
    }

    func fetchAppointments(appointmentId: Int) async {
        isLoading = true
        message = nil
        defer { isLoading = false }

        let result = await repository.getPitchData(appointmentId: appointmentId)
        let userIdInt = Int(tokenStore.getUserId() ?? "")

        guard let result, !result.isEmpty else {
            pitchData = []
            message = "No Pitch Data Received"
            return
        }

        let filtered: [PitchDto]
        if let userIdInt {
            filtered = result.filter { pitch in
                pitch.referees.contains { $0.id == userIdInt }
            }
        } else {
            filtered = []
        }

        if !filtered.isEmpty {
            pitchData = filtered
        } else {
            pitchData = []
            message = "You don't have assigned fixtures"
        }
    }

    func setEmptyPitchMessage() {
        message = "You don't have assign fixtures"
    }
}
