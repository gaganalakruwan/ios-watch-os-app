import Foundation

struct MatchDetailsResponse: Codable {
    @FlexibleBool var status: Bool
    let data: MatchDetailsDto
}

struct MatchDetailsDto: Codable {
    let status: Int
    let maxPeriod: Int
    let matchLength: Int
    let startedAt: String?
    let currentPeriod: Int
    let periods: [PeriodDto]?
    let totalPauseTime: Int
    let lastPausedAt: String?
    let isRunning: Int
    let homeTeam: MatchTeamDto
    let awayTeam: MatchTeamDto
    let fixtureEvents: [SingleFixtureDto]
    let motmPlayerId: Int?
    let motmPlayerTeamId: Int?
}

struct SingleFixtureDto: Codable, Identifiable {
    let id: Int
    let type: Int
    let createdAt: String
    let eventTime: EventTimeDto
    let teamId: Int
    let playerId: Int?
    @FlexibleBool var isCompleted: Bool
    @FlexibleBool var containsDisciplinaryInfo: Bool
    let disciplinary: [DisciplinaryDto]

    init(
        id: Int,
        type: Int,
        createdAt: String,
        eventTime: EventTimeDto,
        teamId: Int,
        playerId: Int?,
        isCompleted: Bool,
        containsDisciplinaryInfo: Bool,
        disciplinary: [DisciplinaryDto]
    ) {
        self.id = id
        self.type = type
        self.createdAt = createdAt
        self.eventTime = eventTime
        self.teamId = teamId
        self.playerId = playerId
        self._isCompleted = FlexibleBool(wrappedValue: isCompleted)
        self._containsDisciplinaryInfo = FlexibleBool(wrappedValue: containsDisciplinaryInfo)
        self.disciplinary = disciplinary
    }

    private enum CodingKeys: String, CodingKey {
        case id, type, createdAt, eventTime, teamId, playerId,
             isCompleted, containsDisciplinaryInfo, disciplinary
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(Int.self, forKey: .id)
        type = try c.decode(Int.self, forKey: .type)
        createdAt = try c.decode(String.self, forKey: .createdAt)
        eventTime = try c.decode(EventTimeDto.self, forKey: .eventTime)
        teamId = try c.decode(Int.self, forKey: .teamId)
        playerId = try? c.decode(Int.self, forKey: .playerId)
        _isCompleted = (try? c.decode(FlexibleBool.self, forKey: .isCompleted)) ?? FlexibleBool(wrappedValue: false)
        _containsDisciplinaryInfo = (try? c.decode(FlexibleBool.self, forKey: .containsDisciplinaryInfo)) ?? FlexibleBool(wrappedValue: false)
        if let single = try? c.decode(DisciplinaryDto.self, forKey: .disciplinary) {
            disciplinary = [single]
        } else if let array = try? c.decode([DisciplinaryDto].self, forKey: .disciplinary) {
            disciplinary = array
        } else {
            disciplinary = []
        }
    }
}

struct MatchTeamDto: Codable, Identifiable {
    let id: Int
    let score: Int
    let penalty: Int
    let players: [PlayerDto]
    let kitId: Int

    static let empty = MatchTeamDto(id: 0, score: 0, penalty: 0, players: [], kitId: 0)

    init(id: Int, score: Int, penalty: Int, players: [PlayerDto], kitId: Int) {
        self.id = id
        self.score = score
        self.penalty = penalty
        self.players = players
        self.kitId = kitId
    }

    private enum CodingKeys: String, CodingKey {
        case id, score, penalty, players, kitId
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(Int.self, forKey: .id)) ?? 0
        score = (try? c.decode(Int.self, forKey: .score)) ?? 0
        penalty = (try? c.decode(Int.self, forKey: .penalty)) ?? 0
        players = (try? c.decode([PlayerDto].self, forKey: .players)) ?? []
        kitId = (try? c.decode(Int.self, forKey: .kitId)) ?? 0
    }
}

struct PeriodDto: Codable {
    let time: Int
    let extraTime: Int
    let period: Int
}

struct EventTimeDto: Codable {
    let period: Int
    let time: Int
    let extraTime: Int
}

struct DisciplinaryDto: Codable {
    let reason: String
    let band: String
    let banLength: String
    let note: String
}

struct PlayerDto: Codable {
    let id: Int?
    let shirtNo: Int
    let name: PlayerNameDto

    init(id: Int?, shirtNo: Int, name: PlayerNameDto) {
        self.id = id
        self.shirtNo = shirtNo
        self.name = name
    }

    private enum CodingKeys: String, CodingKey {
        case id, shirtNo, name
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try? c.decode(Int.self, forKey: .id)
        shirtNo = (try? c.decode(Int.self, forKey: .shirtNo)) ?? 0
        name = try c.decode(PlayerNameDto.self, forKey: .name)
    }
}

struct PlayerNameDto: Codable {
    let firstName: String
    let lastName: String
}

struct PlayerUI: Codable {
    let id: Int?
    let shirtNo: Int
    let name: PlayerNameDto
    let isHomeTeam: Bool
    let kitIdColor: Int
    let teamId: Int
}
