import Foundation
import Observation

// In-memory shared state across screens. Mirrors Android AppStore.kt.
// NOT persisted — values reset when the app is killed. For persistence use TokenStore.
@Observable
final class AppStore {
    var selectedAppointment: Appointment?
    var selectedPitch: PitchDto?
    var selectedFixture: FixtureDto?
    var allTshirtColors: [TshirtColors] = []
    var allSettingData: SettingDto?
    var allEventErrorsData: [EventDto]?
    var allMatchData: MatchDetailsDto?
    var allFixtureEvents: [SingleFixtureDto] = []

    // MARK: - Appointment

    func setSelectedAppointment(_ appointment: Appointment) {
        selectedAppointment = appointment
    }

    func clearAppointment() {
        selectedAppointment = nil
    }

    // MARK: - Pitch

    func setSelectedPitch(_ pitch: PitchDto) {
        selectedPitch = pitch
    }

    func clearPitch() {
        selectedPitch = nil
    }

    // MARK: - Fixture

    func setSelectedFixture(_ fixture: FixtureDto) {
        selectedFixture = fixture
    }

    func clearFixture() {
        selectedFixture = nil
    }

    // MARK: - Match Data

    func setMatchAllData(_ matchData: MatchDetailsDto) {
        allMatchData = matchData
    }

    func clearMatchData() {
        allMatchData = nil
    }

    // MARK: - Settings

    func setSettingData(_ settings: SettingDto) {
        allSettingData = settings
    }

    func clearSettingData() {
        allSettingData = nil
    }

    // MARK: - Event Errors

    func setEventErrorsData(_ events: [EventDto]) {
        allEventErrorsData = events
    }

    func clearEventErrorsData() {
        allEventErrorsData = nil
    }

    // MARK: - Tshirt Colors

    func setTshirtColors(_ colors: [TshirtColors]) {
        allTshirtColors = colors
    }

    func clearTshirtColors() {
        allTshirtColors = []
    }

    // MARK: - Fixture Events

    func setFixtureEvents(_ events: [SingleFixtureDto]) {
        allFixtureEvents = events
    }

    func addFixtureEvents(_ events: [SingleFixtureDto]) {
        allFixtureEvents += events
    }

    func clearFixtureEvents() {
        allFixtureEvents = []
    }

    // MARK: - Mutations

    func updateFixtureStatusInSelectedPitch(fixtureId: Int, newStatus: Int) {
        guard var pitch = selectedPitch else { return }
        for index in pitch.fixtures.indices where pitch.fixtures[index].id == fixtureId {
            pitch.fixtures[index].status = newStatus
        }
        selectedPitch = pitch
    }
}
