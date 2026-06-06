//
//  BundledJobServiceTests.swift
//  RemoteRecruitTests
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation
import Testing
@testable import RemoteRecruit

struct BundledJobServiceTests {
    private let validJSON = """
    [
      {
        "id": "1",
        "title": "iOS Engineer",
        "company": { "name": "Acme", "about": "We build things." },
        "location": "Remote",
        "salary": { "min": 100000, "max": 130000, "currency": "USD" },
        "description": "Build the app."
      }
    ]
    """

    @Test func decodesJobsFromResource() async throws {
        let sut = BundledJobService(
            resourceLoader: InMemoryResourceLoader(json: validJSON),
            artificialDelay: 0
        )
        let jobs = try await sut.fetchJobs()

        #expect(jobs.count == 1)
        #expect(jobs[0].title == "iOS Engineer")
        #expect(jobs[0].company.name == "Acme")
        #expect(jobs[0].salary == SalaryRange(min: 100_000, max: 130_000, currency: "USD"))
    }

    @Test func decodesNullSalary() async throws {
        let json = """
        [{ "id": "1", "title": "T", "company": { "name": "C", "about": "A" }, "location": "Remote", "salary": null, "description": "D" }]
        """
        let sut = BundledJobService(
            resourceLoader: InMemoryResourceLoader(json: json),
            artificialDelay: 0
        )
        let jobs = try await sut.fetchJobs()
        #expect(jobs[0].salary == nil)
    }

    @Test func throwsDecodingErrorOnMalformedJSON() async {
        let sut = BundledJobService(
            resourceLoader: InMemoryResourceLoader(json: "{ not valid }"),
            artificialDelay: 0
        )
        await #expect(throws: APIError.self) {
            _ = try await sut.fetchJobs()
        }
    }

    @Test func propagatesResourceNotFound() async {
        let sut = BundledJobService(
            resourceLoader: InMemoryResourceLoader(failure: APIError.resourceNotFound("jobs.json")),
            artificialDelay: 0
        )
        await #expect(throws: APIError.self) {
            _ = try await sut.fetchJobs()
        }
    }
}
