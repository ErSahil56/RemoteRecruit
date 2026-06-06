//
//  RemotiveJobMapperTests.swift
//  RemoteRecruitTests
//
//  Created by Sahil Garg on 06/06/26.
//

import Testing
@testable import RemoteRecruit

struct RemotiveJobMapperTests {
    private let sut = RemotiveJobMapper()

    @Test func mapsCoreFields() {
        let dto = RemotiveJobDTO(
            id: 42,
            title: "iOS Dev",
            companyName: "Acme",
            companyLogo: "https://example.com/logo.png",
            candidateRequiredLocation: "USA",
            salary: "$90k - $120k",
            description: "<p>Build <b>great</b> apps</p>"
        )
        let job = sut.map(dto)

        #expect(job.id == "42")
        #expect(job.title == "iOS Dev")
        #expect(job.company.name == "Acme")
        #expect(job.location == "USA")
        #expect(job.description == "Build great apps")
    }

    @Test func defaultsBlankLocationToRemote() {
        let dto = makeDTO(location: "")
        #expect(sut.map(dto).location == "Remote")
    }

    @Test func parsesRangeSalary() {
        #expect(sut.parseSalary("$90k - $120k") == SalaryRange(min: 90_000, max: 120_000, currency: "USD"))
    }

    @Test func parsesPlainRange() {
        #expect(sut.parseSalary("90000 - 120000") == SalaryRange(min: 90_000, max: 120_000, currency: "USD"))
    }

    @Test func parsesUpToAsUpperBound() {
        #expect(sut.parseSalary("Up to $50,000") == SalaryRange(min: nil, max: 50_000, currency: "USD"))
    }

    @Test func parsesSingleValueAsLowerBound() {
        #expect(sut.parseSalary("From $80k") == SalaryRange(min: 80_000, max: nil, currency: "USD"))
    }

    @Test func detectsEuroCurrency() {
        #expect(sut.parseSalary("€70k - €90k") == SalaryRange(min: 70_000, max: 90_000, currency: "EUR"))
    }

    @Test func returnsNilForEmptyOrNonNumericSalary() {
        #expect(sut.parseSalary(nil) == nil)
        #expect(sut.parseSalary("") == nil)
        #expect(sut.parseSalary("Competitive") == nil)
    }

    private func makeDTO(location: String) -> RemotiveJobDTO {
        RemotiveJobDTO(
            id: 1, title: "T", companyName: "C", companyLogo: nil,
            candidateRequiredLocation: location, salary: nil, description: "D"
        )
    }
}
