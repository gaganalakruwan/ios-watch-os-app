import Foundation

// The shared HTTP engine. Equivalent to Android's RetrofitInstance.
final class APIClient {
    static let shared = APIClient()

    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    init(session: URLSession = .shared) {
        self.session = session

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        self.decoder = decoder

        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .useDefaultKeys
        self.encoder = encoder
    }

    // GET / DELETE — no body.
    func request<Response: Decodable>(
        path: String,
        method: HTTPMethod = .get,
        query: [String: String] = [:],
        headers: [String: String] = [:]
    ) async throws -> Response {
        let request = try buildRequest(path: path, method: method, query: query, headers: headers, body: nil)
        return try await send(request)
    }

    // POST / PUT — with a Codable body.
    func request<Body: Encodable, Response: Decodable>(
        path: String,
        method: HTTPMethod,
        query: [String: String] = [:],
        headers: [String: String] = [:],
        body: Body
    ) async throws -> Response {
        let bodyData: Data
        do {
            bodyData = try encoder.encode(body)
        } catch {
            throw APIError.encoding(error)
        }
        var allHeaders = headers
        allHeaders["Content-Type"] = "application/json"
        let request = try buildRequest(path: path, method: method, query: query, headers: allHeaders, body: bodyData)
        return try await send(request)
    }

    // MARK: - Internal

    private func buildRequest(
        path: String,
        method: HTTPMethod,
        query: [String: String],
        headers: [String: String],
        body: Data?
    ) throws -> URLRequest {
        guard var components = URLComponents(
            url: APIConfig.baseURL.appendingPathComponent(path),
            resolvingAgainstBaseURL: false
        ) else {
            throw APIError.invalidURL
        }
        if !query.isEmpty {
            components.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        guard let url = components.url else { throw APIError.invalidURL }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.httpBody = body
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        return request
    }

    private func send<Response: Decodable>(_ request: URLRequest) async throws -> Response {
        let data: Data
        let httpResponse: HTTPURLResponse
        do {
            let (responseData, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            data = responseData
            httpResponse = http
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.transport(error)
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            let responseBody = String(data: data, encoding: .utf8) ?? "<non-utf8 \(data.count) bytes>"
            let requestBody = request.httpBody.flatMap { String(data: $0, encoding: .utf8) } ?? "<no body>"
            print("⚠️ HTTP \(httpResponse.statusCode) at \(request.url?.absoluteString ?? "?")")
            print("⚠️ Request body: \(requestBody)")
            print("⚠️ Response body: \(responseBody)")
            throw APIError.http(statusCode: httpResponse.statusCode, data: data)
        }

        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            let raw = String(data: data, encoding: .utf8) ?? "<non-utf8 \(data.count) bytes>"
            print("⚠️ Decode failed for \(Response.self) at \(request.url?.absoluteString ?? "?")")
            print("⚠️ Decode error: \(error)")
            print("⚠️ Raw JSON: \(raw)")
            throw APIError.decoding(error)
        }
    }
}
