//
//  JobFilterTests.swift
//  RemoteRecruitTests
//
//  Created by Sahil Garg on 06/06/26.
//

import Testing
@testable import RemoteRecruit

struct JobFilterTests {
    private let sut = JobFilter()
    private let jobs = Job.samples

    @Test func emptyQueryReturnsAllJobs() {
        #expect(sut.filter(jobs, query: "").count == jobs.count)
        #expect(sut.filter(jobs, query: "   ").count == jobs.count)
    }

    @Test func matchesByTitle() {
        let result = sut.filter(jobs, query: "platform")
        #expect(result.count == 1)
        #expect(result.first?.title == "Mobile Platform Engineer")
    }

    @Test func matchesByCompany() {
        let result = sut.filter(jobs, query: "aurora")
        #expect(result.count == 1)
        #expect(result.first?.company.name == "Aurora Labs")
    }

    @Test func matchingIsCaseInsensitive() {
        #expect(sut.filter(jobs, query: "IOS").isEmpty == false)
        #expect(sut.filter(jobs, query: "ios").isEmpty == false)
    }

    @Test func noMatchReturnsEmpty() {
        #expect(sut.filter(jobs, query: "zzzz-not-a-job").isEmpty)
    }
}
