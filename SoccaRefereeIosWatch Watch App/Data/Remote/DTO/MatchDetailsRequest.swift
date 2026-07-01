import Foundation

struct MatchDetailsRequest: Codable {
    let status: Int
    let startedAt: String?
    let currentPeriod: Int
    let totalPauseTime: Int?
    let lastPausedAt: String?
    let isRunning: Bool
    let homeTeam: TeamKit?
    let awayTeam: TeamKit?
    let fixtureId: Int?
    let appointmentId: Int?
    let isHomeTeamDna: Bool?
    let isAwayTeamDna: Bool?
    let events: [MatchEvent]?
    let periods: [Period]?
    let isFirstHalfEnd: Bool?
    let motmPlayerId: Int?
    let motmPlayerTeamId: Int?

    private enum CodingKeys: String, CodingKey {
        case status
        case startedAt = "started_at"
        case currentPeriod = "current_period"
        case totalPauseTime = "total_pause_time"
        case lastPausedAt = "last_paused_at"
        case isRunning = "is_running"
        case homeTeam = "home_team"
        case awayTeam = "away_team"
        case fixtureId = "fixtureId"
        case appointmentId = "appoinmentId"
        case isHomeTeamDna = "is_home_team_dna"
        case isAwayTeamDna = "is_away_team_dna"
        case events
        case periods
        case isFirstHalfEnd = "is_first_half_end"
        case motmPlayerId = "motm_player_id"
        case motmPlayerTeamId = "motm_player_team_id"
    }

    init(
        status: Int,
        startedAt: String? = nil,
        currentPeriod: Int,
        totalPauseTime: Int? = nil,
        lastPausedAt: String?,
        isRunning: Bool,
        homeTeam: TeamKit? = nil,
        awayTeam: TeamKit? = nil,
        fixtureId: Int? = nil,
        appointmentId: Int? = nil,
        isHomeTeamDna: Bool? = nil,
        isAwayTeamDna: Bool? = nil,
        events: [MatchEvent]? = nil,
        periods: [Period]? = nil,
        isFirstHalfEnd: Bool? = nil,
        motmPlayerId: Int? = nil,
        motmPlayerTeamId: Int? = nil
    ) {
        self.status = status
        self.startedAt = startedAt
        self.currentPeriod = currentPeriod
        self.totalPauseTime = totalPauseTime
        self.lastPausedAt = lastPausedAt
        self.isRunning = isRunning
        self.homeTeam = homeTeam
        self.awayTeam = awayTeam
        self.fixtureId = fixtureId
        self.appointmentId = appointmentId
        self.isHomeTeamDna = isHomeTeamDna
        self.isAwayTeamDna = isAwayTeamDna
        self.events = events
        self.periods = periods
        self.isFirstHalfEnd = isFirstHalfEnd
        self.motmPlayerId = motmPlayerId
        self.motmPlayerTeamId = motmPlayerTeamId
    }
}

struct Period: Codable {
    let period: Int
    let time: Int
}

struct TeamKit: Codable {
    let kitId: Int

    private enum CodingKeys: String, CodingKey {
        case kitId = "kit_id"
    }
}

struct MatchEvent: Codable {
    let isDeleted: Bool
    let id: Int?
    let playerId: Int?
    let type: String
    let eventTime: EventTime
    let teamId: Int
    let containsDisciplinaryInfo: Bool
    let createdAt: String
    let disciplinary: Disciplinary?

    init(
        isDeleted: Bool,
        id: Int? = nil,
        playerId: Int?,
        type: String,
        eventTime: EventTime,
        teamId: Int,
        containsDisciplinaryInfo: Bool,
        createdAt: String,
        disciplinary: Disciplinary? = nil
    ) {
        self.isDeleted = isDeleted
        self.id = id
        self.playerId = playerId
        self.type = type
        self.eventTime = eventTime
        self.teamId = teamId
        self.containsDisciplinaryInfo = containsDisciplinaryInfo
        self.createdAt = createdAt
        self.disciplinary = disciplinary
    }

    private enum CodingKeys: String, CodingKey {
        case isDeleted = "is_deleted"
        case id
        case playerId = "player_id"
        case type
        case eventTime = "event_time"
        case teamId = "team_id"
        case containsDisciplinaryInfo = "contains_disciplinary_info"
        case createdAt = "created_at"
        case disciplinary
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(isDeleted, forKey: .isDeleted)
        if let id { try container.encode(id, forKey: .id) } else { try container.encodeNil(forKey: .id) }
        if let playerId { try container.encode(playerId, forKey: .playerId) } else { try container.encodeNil(forKey: .playerId) }
        try container.encode(type, forKey: .type)
        try container.encode(eventTime, forKey: .eventTime)
        try container.encode(teamId, forKey: .teamId)
        try container.encode(containsDisciplinaryInfo, forKey: .containsDisciplinaryInfo)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encodeIfPresent(disciplinary, forKey: .disciplinary)
    }
}

struct EventTime: Codable {
    let period: Int
    let time: Int
}

struct Disciplinary: Codable {
    let reasonId: Int?
    let bandId: Int?
    let banLengthId: Int?
    let note: String

    private enum CodingKeys: String, CodingKey {
        case reasonId = "reason_id"
        case bandId = "band_id"
        case banLengthId = "ban_length_id"
        case note
    }
}
