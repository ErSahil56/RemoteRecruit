//
//  TestDoubles.swift
//  RemoteRecruitTests
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation
@testable import RemoteRecruit

/// In-memoryResourceLoading can be tested without touching the bundle/filesystem.
struct InMemoryResourceLoader: ResourceLoading {
    enum Result {
        case data(Data)
        case failure(Error)
    }

    let result: Result

    init(data: Data) { self.result = .data(data) }
    init(failure: Error) { self.result = .failure(failure) }
    init(json: String) { self.result = .data(Data(json.utf8)) }

    func data(forResource name: String, withExtension ext: String) throws -> Data {
        switch result {
        case let .data(data): return data
        case let .failure(error): throw error
        }
    }
}

/// StubURLSessionProtocol for testing URLSessionHTTPClient with no network.
struct StubURLSession: URLSessionProtocol {
    enum Outcome {
        case success(Data, URLResponse)
        case failure(Error)
    }

    let outcome: Outcome

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        switch outcome {
        case let .success(data, response): return (data, response)
        case let .failure(error): throw error
        }
    }
}

extension StubURLSession {
    static func ok(_ data: Data, url: URL = URL(string: "https://example.com")!) -> StubURLSession {
        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!
        return StubURLSession(outcome: .success(data, response))
    }

    static func status(_ code: Int, url: URL = URL(string: "https://example.com")!) -> StubURLSession {
        let response = HTTPURLResponse(url: url, statusCode: code, httpVersion: nil, headerFields: nil)!
        return StubURLSession(outcome: .success(Data(), response))
    }
}

/// A simple error for failure-path tests.
struct TestError: Error {}
