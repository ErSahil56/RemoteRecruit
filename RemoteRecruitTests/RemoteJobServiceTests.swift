//
//  RemoteJobServiceTests.swift
//  RemoteRecruitTests
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation
import Testing
@testable import RemoteRecruit

struct RemoteJobServiceTests {
    private let responseJSON = """
    {
      "jobs": [
        {
          "id": 7,
          "title": "Remote iOS Engineer",
          "company_name": "Globex",
          "company_logo": "https://example.com/g.png",
          "candidate_required_location": "Worldwide",
          "salary": "$100k - $140k",
          "description": "<p>Join us</p>"
        }
      ]
    }
    """

    @Test func fetchesAndMapsJobs() async throws {
        let client = URLSessionHTTPClient(session: StubURLSession.ok(Data(responseJSON.utf8)))
        let sut = RemoteJobService(httpClient: client)

        let jobs = try await sut.fetchJobs()

        #expect(jobs.count == 1)
        #expect(jobs[0].title == "Remote iOS Engineer")
        #expect(jobs[0].company.name == "Globex")
        #expect(jobs[0].location == "Worldwide")
        #expect(jobs[0].salary == SalaryRange(min: 100_000, max: 140_000, currency: "USD"))
        #expect(jobs[0].description == "Join us")
    }

    @Test func throwsOnUnacceptableStatusCode() async {
        let client = URLSessionHTTPClient(session: StubURLSession.status(500))
        let sut = RemoteJobService(httpClient: client)

        await #expect(throws: APIError.self) {
            _ = try await sut.fetchJobs()
        }
    }

    @Test func throwsDecodingErrorOnBadPayload() async {
        let client = URLSessionHTTPClient(session: StubURLSession.ok(Data("not json".utf8)))
        let sut = RemoteJobService(httpClient: client)

        await #expect(throws: APIError.self) {
            _ = try await sut.fetchJobs()
        }
    }

    @Test func throwsTransportErrorWhenSessionFails() async {
        let client = URLSessionHTTPClient(session: StubURLSession(outcome: .failure(TestError())))
        let sut = RemoteJobService(httpClient: client)

        await #expect(throws: APIError.self) {
            _ = try await sut.fetchJobs()
        }
    }
}
