import Foundation
import Observation
import SwiftUI

enum ConfirmDialog {
    case firstHalf, secondHalf, match
}

enum ActionType {
    case goal, yellow, red
}

// Mirrors Android MatchDetailsViewModel.kt.
@Observable
final class MatchDetailsViewModel {
    // Match state
    var isLoading: Bool = false
    var message: String?
    var startButtonText: String? = "Start Match"
    var timeStart: Int = 0
    var matchStartTime: String?
    var currentTime: Int = 0
    var currentHalf: Int = 1
    var totalPauseTime: Int = 0
    var lastPauseTime: Int64?
    var matchCurrentState: Int = 0
    var totalMatchLength: Int = 90
    var homeTeamScore: Int = 0
    var awayTeamScore: Int = 0
    var firstHalfTime: Int = 0
    var secondHalfTime: Int = 0
    var firstHalfTimeExtra: Int = 0
    var secondHalfTimeExtra: Int = 0
    var showMOMPicker: Bool = false
    var manOfTheMatch: PlayerUI?
    var navigateBack: Bool = false
    var confirmDialog: ConfirmDialog?

    private var pendingFixtureId: Int = 0
    private var pendingAppointmentId: Int = 0
    private var timerTask: Task<Void, Never>?

    private let repository: AppointmentRepository
    private let appStore: AppStore

    init(appStore: AppStore, repository: AppointmentRepository = AppointmentRepository()) {
        self.appStore = appStore
        self.repository = repository
    }

    deinit {
        timerTask?.cancel()
    }

    // MARK: - Timer control

    func startMatch(fixtureId: Int, appointmentId: Int) async {
        if matchStartTime == nil {
            matchStartTime = millisToIso(nowUtcMillis())
        }
        timeStart = 1
        await sendBackendTimeData(fixtureId: fixtureId, appointmentId: appointmentId)
    }

    func pauseMatch(fixtureId: Int, appointmentId: Int) async {
        timeStart = 0
        await sendBackendTimeData(fixtureId: fixtureId, appointmentId: appointmentId)
    }

    func buttonClick(fixtureId: Int, appointmentId: Int) async {
        if currentTime == 0 && timeStart == 0 {
            matchCurrentState = 2
            await startMatch(fixtureId: fixtureId, appointmentId: appointmentId)
            startButtonText = "End First Half"
        } else if firstHalfTime == 0 {
            pendingFixtureId = fixtureId
            pendingAppointmentId = appointmentId
            confirmDialog = .firstHalf
        } else if firstHalfTime != 0 && secondHalfTime == 0 {
            pendingFixtureId = fixtureId
            pendingAppointmentId = appointmentId
            confirmDialog = .secondHalf
        } else if firstHalfTime != 0 && secondHalfTime != 0 {
            pendingFixtureId = fixtureId
            pendingAppointmentId = appointmentId
            confirmDialog = .match
        }
    }

    func dismissConfirmDialog() {
        confirmDialog = nil
    }

    func confirmAction() {
        guard let action = confirmDialog else { return }
        let fixtureId = pendingFixtureId
        let appointmentId = pendingAppointmentId
        confirmDialog = nil

        Task {
            switch action {
            case .firstHalf:
                await handleFirstHalfEnd(fixtureId: fixtureId, appointmentId: appointmentId)
            case .secondHalf:
                await handleSecondHalfEnd(fixtureId: fixtureId, appointmentId: appointmentId)
            case .match:
                await handleMatchEnd(fixtureId: fixtureId, appointmentId: appointmentId)
            }
        }
    }

    private func handleFirstHalfEnd(fixtureId: Int, appointmentId: Int) async {
        timeStart = 0
        let halfMatchSeconds = (totalMatchLength / 2) * 60
        let totExtra = currentTime - halfMatchSeconds
        let computedLastPausedAt = isoToMillis(matchStartTime).map {
            $0 + Int64(currentTime) * 1000 + Int64(totalPauseTime) * 1000
        }
        let period = Period(period: 1, time: Int(ceil(Double(currentTime) / 60.0)))
        matchCurrentState = 2

        var obj = MatchDetailsRequest(
            status: matchCurrentState,
            currentPeriod: 2,
            lastPausedAt: millisToIso(computedLastPausedAt),
            isRunning: false,
            fixtureId: fixtureId,
            appointmentId: appointmentId,
            periods: [period],
            isFirstHalfEnd: true
        )
        currentHalf = 2

        let totPauseSec: Int64 = lastPauseTime.map { nowUtcMillis() - $0 } ?? 0

        if currentTime > halfMatchSeconds {
            let firstTotPause = Int64(totalPauseTime) + Int64(totExtra) + (totPauseSec / 1000)
            obj = MatchDetailsRequest(
                status: matchCurrentState,
                startedAt: matchStartTime,
                currentPeriod: 2,
                totalPauseTime: Int(firstTotPause),
                lastPausedAt: millisToIso(computedLastPausedAt),
                isRunning: false,
                fixtureId: fixtureId,
                appointmentId: appointmentId,
                periods: [period],
                isFirstHalfEnd: true
            )
            firstHalfTime = totalMatchLength / 2
            firstHalfTimeExtra = Int(ceil(Double(totExtra) / 60.0))
        } else {
            let lessTime = halfMatchSeconds - currentTime
            let updatedTime = isoToMillis(matchStartTime).map { $0 - Int64(lessTime) * 1000 }
            let updatedIso = millisToIso(updatedTime)
            obj = MatchDetailsRequest(
                status: matchCurrentState,
                startedAt: updatedIso,
                currentPeriod: 2,
                totalPauseTime: totalPauseTime + Int(totPauseSec / 1000),
                lastPausedAt: millisToIso(computedLastPausedAt),
                isRunning: false,
                fixtureId: fixtureId,
                appointmentId: appointmentId,
                periods: [period],
                isFirstHalfEnd: true
            )
            matchStartTime = updatedIso ?? matchStartTime
            firstHalfTime = totalMatchLength / 2
            firstHalfTimeExtra = 0
        }

        _ = await submitFinalData(appointmentId: appointmentId, fixtureId: fixtureId, request: obj)
        startButtonText = "End Second Half"
        onTimeStartChanged()
        currentTime = halfMatchSeconds
        lastPauseTime = nowUtcMillis()
    }

    private func handleSecondHalfEnd(fixtureId: Int, appointmentId: Int) async {
        currentHalf = 2
        matchCurrentState = 3
        timeStart = 0
        let period = Period(period: 2, time: Int(ceil(Double(currentTime) / 60.0)))

        let fullSeconds = totalMatchLength * 60
        let totExtra = currentTime - fullSeconds
        var obj: MatchDetailsRequest

        if currentTime > fullSeconds {
            obj = MatchDetailsRequest(
                status: 3,
                startedAt: matchStartTime,
                currentPeriod: currentHalf,
                totalPauseTime: totalPauseTime + totExtra,
                lastPausedAt: millisToIso(nowUtcMillis()),
                isRunning: false,
                fixtureId: fixtureId,
                appointmentId: appointmentId,
                periods: [period]
            )
            secondHalfTime = totalMatchLength
            secondHalfTimeExtra = Int(ceil(Double(totExtra) / 60.0))
        } else {
            let lessTime = fullSeconds - currentTime
            let updatedTime = isoToMillis(matchStartTime).map { $0 - Int64(lessTime) * 1000 }
            obj = MatchDetailsRequest(
                status: 3,
                startedAt: millisToIso(updatedTime),
                currentPeriod: currentHalf,
                totalPauseTime: totalPauseTime,
                lastPausedAt: millisToIso(nowUtcMillis()),
                isRunning: false,
                fixtureId: fixtureId,
                appointmentId: appointmentId,
                periods: [period]
            )
            secondHalfTime = Int(ceil(Double(currentTime) / 60.0))
            secondHalfTimeExtra = 0
        }

        _ = await submitFinalData(appointmentId: appointmentId, fixtureId: fixtureId, request: obj)
        onTimeStartChanged()
        currentTime = fullSeconds
        startButtonText = "Complete"
        showMOMPicker = true
    }

    private func handleMatchEnd(fixtureId: Int, appointmentId: Int) async {
        matchCurrentState = 4
        var obj = MatchDetailsRequest(
            status: 4,
            startedAt: matchStartTime,
            currentPeriod: currentHalf,
            totalPauseTime: totalPauseTime,
            lastPausedAt: millisToIso(lastPauseTime),
            isRunning: false,
            fixtureId: fixtureId,
            appointmentId: appointmentId,
            motmPlayerId: manOfTheMatch?.id,
            motmPlayerTeamId: manOfTheMatch?.teamId
        )
        _ = await submitFinalData(appointmentId: appointmentId, fixtureId: fixtureId, request: obj)
        matchCurrentState = 4
        navigateBack = true
    }

    // MARK: - Timer tick

    func onTimeStartChanged() {
        timerTask?.cancel()
        if timeStart == 1 {
            timerTask = Task { @MainActor [weak self] in
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(1))
                    if Task.isCancelled { return }
                    guard let self else { return }
                    guard let startTime = self.isoToMillis(self.matchStartTime) else { continue }
                    let elapsed = (self.nowUtcMillis() - startTime) / 1000
                    self.currentTime = Int(elapsed) - self.totalPauseTime
                }
            }
            lastPauseTime = nil
        }
    }

    // MARK: - Send backend time data (start/pause)

    func sendBackendTimeData(fixtureId: Int, appointmentId: Int) async {
        if timeStart == 1 {
            if currentTime == 0 {
                let nowMillis = nowUtcMillis()
                let obj = MatchDetailsRequest(
                    status: 2,
                    startedAt: millisToIso(nowMillis),
                    currentPeriod: 1,
                    totalPauseTime: 0,
                    lastPausedAt: nil,
                    isRunning: true,
                    fixtureId: fixtureId,
                    appointmentId: appointmentId
                )
                matchStartTime = millisToIso(nowMillis)
                currentHalf = 1
                timeStart = 1
                totalPauseTime = 0
                startButtonText = "End First Half"
                matchCurrentState = 2
                _ = await submitFinalData(appointmentId: appointmentId, fixtureId: fixtureId, request: obj)
            } else if firstHalfTime == 0 && secondHalfTime == 0 {
                if let lastPause = lastPauseTime, lastPause > 0 {
                    let diff = Int((nowUtcMillis() - lastPause) / 1000)
                    let newTotalPause = totalPauseTime + diff
                    let obj = MatchDetailsRequest(
                        status: 2,
                        startedAt: matchStartTime,
                        currentPeriod: currentHalf,
                        totalPauseTime: newTotalPause,
                        lastPausedAt: nil,
                        isRunning: true,
                        fixtureId: fixtureId,
                        appointmentId: appointmentId
                    )
                    totalPauseTime = newTotalPause
                    timeStart = 1
                    matchCurrentState = 2
                    _ = await submitFinalData(appointmentId: appointmentId, fixtureId: fixtureId, request: obj)
                }
            } else if firstHalfTime != 0 && secondHalfTime == 0 {
                if let lastPause = lastPauseTime, lastPause > 0 {
                    let diff = Int((nowUtcMillis() - lastPause) / 1000)
                    let newTotalPause = totalPauseTime + diff
                    let obj = MatchDetailsRequest(
                        status: 2,
                        startedAt: matchStartTime,
                        currentPeriod: 2,
                        totalPauseTime: newTotalPause,
                        lastPausedAt: nil,
                        isRunning: true,
                        fixtureId: fixtureId,
                        appointmentId: appointmentId
                    )
                    totalPauseTime = newTotalPause
                    timeStart = 1
                    matchCurrentState = 2
                    _ = await submitFinalData(appointmentId: appointmentId, fixtureId: fixtureId, request: obj)
                }
            }
            onTimeStartChanged()
        } else {
            if currentTime > 0 && secondHalfTime == 0 {
                let startMillis = isoToMillis(matchStartTime) ?? 0
                let computedLastPausedAt = startMillis + Int64(currentTime + totalPauseTime) * 1000

                let obj = MatchDetailsRequest(
                    status: 2,
                    startedAt: matchStartTime,
                    currentPeriod: currentHalf,
                    totalPauseTime: totalPauseTime,
                    lastPausedAt: millisToIso(computedLastPausedAt),
                    isRunning: false,
                    fixtureId: fixtureId,
                    appointmentId: appointmentId
                )
                timeStart = 0
                lastPauseTime = computedLastPausedAt
                timerTask?.cancel()
                _ = await submitFinalData(appointmentId: appointmentId, fixtureId: fixtureId, request: obj)
                matchCurrentState = 2
                onTimeStartChanged()
            }
        }
    }

    // MARK: - Fetch

    func fetchMatchDetails(appointmentId: Int, fixtureId: Int) async {
        isLoading = true
        message = nil
        defer { isLoading = false }

        guard let result = await repository.getMatchDetailsData(appointmentId: appointmentId, fixtureId: fixtureId) else {
            return
        }

        appStore.setMatchAllData(result)
        appStore.setFixtureEvents(result.fixtureEvents)
        appStore.updateFixtureStatusInSelectedPitch(fixtureId: fixtureId, newStatus: result.status)

        currentHalf = result.currentPeriod
        totalPauseTime = result.totalPauseTime
        totalMatchLength = result.matchLength
        lastPauseTime = isoToMillis(result.lastPausedAt) ?? 0
        matchCurrentState = result.status
        timeStart = result.isRunning
        homeTeamScore = result.homeTeam.score
        awayTeamScore = result.awayTeam.score

        let startedAtMillis = isoToMillis(result.startedAt) ?? 0
        let lastPausedAtMillis = isoToMillis(result.lastPausedAt) ?? 0
        lastPauseTime = lastPausedAtMillis

        let isFinishedOrHalftime = result.status == 1 || result.status == 3 || result.status == 4
        if let startedAt = result.startedAt {
            matchStartTime = startedAt
            if lastPausedAtMillis > 0 {
                let elapsed = Int((lastPausedAtMillis - startedAtMillis) / 1000)
                let computed = elapsed - result.totalPauseTime
                currentTime = isFinishedOrHalftime ? result.matchLength * 60 : computed
                onTimeStartChanged()
            } else {
                onTimeStartChanged()
            }
        } else {
            currentTime = 0
            matchStartTime = millisToIso(nowUtcMillis())
            onTimeStartChanged()
        }

        firstHalfTime = result.periods?.first?.time ?? 0
        firstHalfTimeExtra = result.periods?.first?.extraTime ?? 0
        if let periods = result.periods, periods.count >= 2 {
            secondHalfTime = periods[1].time
            secondHalfTimeExtra = periods[1].extraTime
        }

        if result.startedAt == nil {
            startButtonText = "Start"
        } else {
            switch result.periods?.count ?? 0 {
            case 0: startButtonText = "End first half"
            case 1: startButtonText = "End second half"
            case 2: startButtonText = "Complete"
            default: break
            }
        }
    }

    // MARK: - Events

    func addEvents(
        player: PlayerDto,
        selectType: Int,
        matchTeam: TeamDto?,
        fixtureId: Int,
        appointmentId: Int,
        isHomeTeam: Bool
    ) async {
        let isDisciplinary = selectType != 1 && selectType != 4
        var disciplinary: Disciplinary?
        if isDisciplinary {
            let errors = appStore.allEventErrorsData?.first { $0.value == selectType }
            disciplinary = Disciplinary(
                reasonId: errors?.reasons?.first?.id,
                bandId: errors?.fineBands?.first?.id,
                banLengthId: errors?.banPeriods?.first?.id,
                note: "Referee App Submission"
            )
        }

        let timeValue: Int
        if selectType == 4 {
            timeValue = Int(ceil(Double(currentTime + firstHalfTimeExtra + secondHalfTimeExtra + 60) / 60.0))
        } else {
            timeValue = Int(ceil(Double(currentTime) / 60.0))
        }

        let event = MatchEvent(
            isDeleted: false,
            id: nil,
            playerId: player.id,
            type: String(selectType),
            eventTime: EventTime(period: currentHalf, time: timeValue),
            teamId: matchTeam?.id ?? 0,
            containsDisciplinaryInfo: isDisciplinary,
            createdAt: millisToIso(nowUtcMillis()) ?? "",
            disciplinary: disciplinary
        )

        let obj = MatchDetailsRequest(
            status: matchCurrentState,
            startedAt: matchStartTime,
            currentPeriod: currentHalf,
            totalPauseTime: totalPauseTime,
            lastPausedAt: millisToIso(lastPauseTime),
            isRunning: timeStart == 1,
            fixtureId: fixtureId,
            appointmentId: appointmentId,
            events: [event]
        )

        let result = await submitFinalData(appointmentId: appointmentId, fixtureId: fixtureId, request: obj)
        if result != nil && selectType == 1 {
            if isHomeTeam {
                homeTeamScore += 1
            } else {
                awayTeamScore += 1
            }
        }
    }

    // MARK: - Submit

    @discardableResult
    func submitFinalData(appointmentId: Int, fixtureId: Int, request: MatchDetailsRequest) async -> MatchDetailsPostResponseDto? {
        isLoading = true
        message = nil
        defer { isLoading = false }

        guard let result = await repository.postMatchDetailsData(appointmentId: appointmentId, fixtureId: fixtureId, request: request) else {
            return nil
        }

        if let events = request.events, !events.isEmpty {
            let mapped = events.filter { !$0.isDeleted }.map { event in
                SingleFixtureDto(
                    id: event.id ?? 0,
                    type: Int(event.type) ?? 0,
                    createdAt: event.createdAt,
                    eventTime: EventTimeDto(period: event.eventTime.period, time: event.eventTime.time, extraTime: 0),
                    teamId: event.teamId,
                    playerId: event.playerId,
                    isCompleted: false,
                    containsDisciplinaryInfo: event.containsDisciplinaryInfo,
                    disciplinary: []
                )
            }
            appStore.addFixtureEvents(mapped)
        }
        appStore.updateFixtureStatusInSelectedPitch(fixtureId: fixtureId, newStatus: request.status)
        return result
    }

    // MARK: - MOM

    func setMOM(_ player: PlayerUI) {
        manOfTheMatch = player
    }

    func onMOMPickerDismissed() {
        showMOMPicker = false
    }

    // MARK: - Helpers

    func getTeamColor(kitId: Int?, fallback: Color = Color(red: 0.118, green: 0.227, blue: 0.373)) -> Color {
        let hex = appStore.allTshirtColors.first { $0.id == kitId }?.hex
        return hexToColor(hex, fallback: fallback)
    }

    func hexToColor(_ hex: String?, fallback: Color) -> Color {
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

    func formatTime(_ seconds: Int?) -> (String, String) {
        let total = seconds ?? 0
        let mins = total / 60
        let secs = total % 60
        return (String(format: "%02d", mins), String(format: "%02d", secs))
    }

    func shortenTeamName(_ name: String?) -> String {
        guard let raw = name?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return name ?? ""
        }
        let words = raw.split(separator: " ", omittingEmptySubsequences: true)
        guard let first = words.first else { return raw }
        let rest = words.dropFirst().compactMap { $0.first?.uppercased() }
        return ([String(first)] + rest).joined(separator: " ")
    }

    // MARK: - Time helpers (ISO ↔ millis)

    func nowUtcMillis() -> Int64 {
        Int64(Date().timeIntervalSince1970 * 1000)
    }

    func isoToMillis(_ iso: String?) -> Int64? {
        guard let iso, !iso.isEmpty else { return nil }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: iso) {
            return Int64(date.timeIntervalSince1970 * 1000)
        }
        let basic = ISO8601DateFormatter()
        return basic.date(from: iso).map { Int64($0.timeIntervalSince1970 * 1000) }
    }

    func millisToIso(_ millis: Int64?) -> String? {
        guard let millis, millis != 0 else { return nil }
        let date = Date(timeIntervalSince1970: TimeInterval(millis) / 1000.0)
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'000Z'"
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: date)
    }
}
