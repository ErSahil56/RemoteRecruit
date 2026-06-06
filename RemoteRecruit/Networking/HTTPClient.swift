//
//  HTTPClient.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation

/// Abstraction over an HTTP transport. Consumers depend on this protocol
/// rather than on `URLSession`, which keeps them testable.
protocol HTTPClient: Sendable {
    func data(from endpoint: Endpoint) async throws -> Data
}

/// `URLSession`-backed implementation of `HTTPClient`.
struct URLSessionHTTPClient: HTTPClient {
    private let session: URLSessionProtocol
    private let acceptableStatusCodes: Range<Int>

    init(
        session: URLSessionProtocol = URLSession.shared,
        acceptableStatusCodes: Range<Int> = 200..<300
    ) {
        self.session = session
        self.acceptableStatusCodes = acceptableStatusCodes
    }

    func data(from endpoint: Endpoint) async throws -> Data {
        guard let url = endpoint.url else { throw APIError.invalidURL }

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: URLRequest(url: url))
        } catch {
            throw APIError.transport(error.localizedDescription)
        }

        if let http = response as? HTTPURLResponse,
           !acceptableStatusCodes.contains(http.statusCode) {
            throw APIError.unacceptableStatusCode(http.statusCode)
        }
        return data
    }
}

/// Minimal seam over `URLSession` so it can be substituted in tests.
protocol URLSessionProtocol: Sendable {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

extension URLSession: URLSessionProtocol {}
