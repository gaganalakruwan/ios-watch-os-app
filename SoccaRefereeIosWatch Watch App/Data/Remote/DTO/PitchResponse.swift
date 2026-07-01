import Foundation

struct PitchResponse: Decodable {
    let status: Bool
    let data: [PitchDto]

    private enum CodingKeys: String, CodingKey {
        case status, data
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        status = (try? c.decode(FlexibleBool.self, forKey: .status).wrappedValue) ?? false
        data = (try? c.decode([PitchDto].self, forKey: .data)) ?? []
    }
}

struct PitchDto: Decodable, Identifiable {
    var id: Int { pitchId }
    let pitchId: Int
    let pitchName: String
    var fixtures: [FixtureDto]
    let referees: [FixtureRefereeDto]

    private enum CodingKeys: String, CodingKey {
        case pitchId, pitchName, fixtures, referees
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        pitchId = (try? c.decode(Int.self, forKey: .pitchId)) ?? 0
        pitchName = (try? c.decode(String.self, forKey: .pitchName)) ?? ""
        fixtures = (try? c.decode([FixtureDto].self, forKey: .fixtures)) ?? []
        referees = (try? c.decode([FixtureRefereeDto].self, forKey: .referees)) ?? []
    }
}

struct FixtureDto: Decodable, Identifiable {
    let id: Int
    let time: String?
    var status: Int
    let stage: String?
    let isPointMatch: Bool
    let homeTeam: TeamDto
    let awayTeam: TeamDto

    private enum CodingKeys: String, CodingKey {
        case id, time, status, stage, isPointMatch, homeTeam, awayTeam
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(Int.self, forKey: .id)) ?? 0
        time = try? c.decode(String.self, forKey: .time)
        status = (try? c.decode(Int.self, forKey: .status)) ?? 0
        stage = try? c.decode(String.self, forKey: .stage)
        isPointMatch = (try? c.decode(FlexibleBool.self, forKey: .isPointMatch).wrappedValue) ?? false
        homeTeam = (try? c.decode(TeamDto.self, forKey: .homeTeam)) ?? TeamDto.empty
        awayTeam = (try? c.decode(TeamDto.self, forKey: .awayTeam)) ?? TeamDto.empty
    }
}

struct TeamDto: Decodable, Identifiable {
    let id: Int
    let name: String?
    let score: Int
    let penalty: Int
    let paid: Bool
    let isDidNotAttend: Bool
    let replacedTeamId: Int?
    let replacedTeam: String?

    private enum CodingKeys: String, CodingKey {
        case id, name, score, penalty, paid, isDidNotAttend, replacedTeamId, replacedTeam
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(Int.self, forKey: .id)) ?? 0
        name = try? c.decode(String.self, forKey: .name)
        score = (try? c.decode(Int.self, forKey: .score)) ?? 0
        penalty = (try? c.decode(Int.self, forKey: .penalty)) ?? 0
        paid = (try? c.decode(FlexibleBool.self, forKey: .paid).wrappedValue) ?? false
        isDidNotAttend = (try? c.decode(FlexibleBool.self, forKey: .isDidNotAttend).wrappedValue) ?? false
        replacedTeamId = try? c.decode(Int.self, forKey: .replacedTeamId)
        replacedTeam = try? c.decode(String.self, forKey: .replacedTeam)
    }

    private init(id: Int, name: String?, score: Int, penalty: Int, paid: Bool, isDidNotAttend: Bool, replacedTeamId: Int?, replacedTeam: String?) {
        self.id = id
        self.name = name
        self.score = score
        self.penalty = penalty
        self.paid = paid
        self.isDidNotAttend = isDidNotAttend
        self.replacedTeamId = replacedTeamId
        self.replacedTeam = replacedTeam
    }

    static let empty = TeamDto(
        id: 0, name: nil, score: 0, penalty: 0,
        paid: false, isDidNotAttend: false,
        replacedTeamId: nil, replacedTeam: nil
    )
}

struct FixtureRefereeDto: Decodable, Identifiable {
    let id: Int
    let liveAccessAllowed: Int

    private enum CodingKeys: String, CodingKey {
        case id, liveAccessAllowed
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(Int.self, forKey: .id)) ?? 0
        liveAccessAllowed = (try? c.decode(Int.self, forKey: .liveAccessAllowed)) ?? 0
    }
}
