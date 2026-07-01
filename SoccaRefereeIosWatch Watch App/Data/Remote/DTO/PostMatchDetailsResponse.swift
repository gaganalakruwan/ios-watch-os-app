import Foundation

struct PostMatchDetailsResponse: Codable {
    @FlexibleBool var status: Bool
    let data: MatchDetailsPostResponseDto
}

struct MatchDetailsPostResponseDto: Codable {
    let status: Int
    let maxPeriod: Int
    let matchLength: Int
    let startedAt: String?
    let currentPeriod: Int
    let periods: [PeriodDto]?
    let totalPauseTime: Int
    let lastPausedAt: String?
    @FlexibleBool var isRunning: Bool
    let homeTeam: MatchTeamDto
    let awayTeam: MatchTeamDto
    let fixtureEvents: [SingleFixtureDto]
    let motmPlayerId: Int?
    let motmPlayerTeamId: Int?

    private enum CodingKeys: String, CodingKey {
        case status, maxPeriod, matchLength, startedAt, currentPeriod, periods,
             totalPauseTime, lastPausedAt, isRunning, homeTeam, awayTeam,
             fixtureEvents, motmPlayerId, motmPlayerTeamId
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        status = (try? c.decode(Int.self, forKey: .status)) ?? 0
        maxPeriod = (try? c.decode(Int.self, forKey: .maxPeriod)) ?? 0
        matchLength = (try? c.decode(Int.self, forKey: .matchLength)) ?? 0
        startedAt = try? c.decode(String.self, forKey: .startedAt)
        currentPeriod = (try? c.decode(Int.self, forKey: .currentPeriod)) ?? 0
        periods = try? c.decode([PeriodDto].self, forKey: .periods)
        totalPauseTime = (try? c.decode(Int.self, forKey: .totalPauseTime)) ?? 0
        lastPausedAt = try? c.decode(String.self, forKey: .lastPausedAt)
        _isRunning = (try? c.decode(FlexibleBool.self, forKey: .isRunning)) ?? FlexibleBool(wrappedValue: false)
        homeTeam = (try? c.decode(MatchTeamDto.self, forKey: .homeTeam)) ?? MatchTeamDto.empty
        awayTeam = (try? c.decode(MatchTeamDto.self, forKey: .awayTeam)) ?? MatchTeamDto.empty
        fixtureEvents = (try? c.decode([SingleFixtureDto].self, forKey: .fixtureEvents)) ?? []
        motmPlayerId = try? c.decode(Int.self, forKey: .motmPlayerId)
        motmPlayerTeamId = try? c.decode(Int.self, forKey: .motmPlayerTeamId)
    }
}
