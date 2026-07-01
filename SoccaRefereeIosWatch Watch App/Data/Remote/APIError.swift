import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case http(statusCode: Int, data: Data?)
    case decoding(Error)
    case encoding(Error)
    case transport(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "The request URL was invalid."
        case .invalidResponse: return "The server returned an invalid response."
        case .http(let code, _): return "HTTP error \(code)."
        case .decoding(let error): return "Failed to decode response: \(error.localizedDescription)"
        case .encoding(let error): return "Failed to encode request: \(error.localizedDescription)"
        case .transport(let error): return "Network error: \(error.localizedDescription)"
        }
    }
}
