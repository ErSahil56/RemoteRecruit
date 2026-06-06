//
//  JobDetailViewModelTests.swift
//  RemoteRecruitTests
//
//  Created by Sahil Garg on 06/06/26.
//

import Testing
@testable import RemoteRecruit

@MainActor
struct JobDetailViewModelTests {
    @Test func exposesJobFieldsForDisplay() {
        let job = Job.samples[0]
        let sut = JobDetailViewModel(job: job)

        #expect(sut.title == job.title)
        #expect(sut.companyName == job.company.name)
        #expect(sut.companyAbout == job.company.about)
        #expect(sut.location == job.location)
        #expect(sut.description == job.description)
    }

    @Test func formatsSalaryWhenPresent() {
        let job = Job.samples[0] // 140k–180k USD
        let sut = JobDetailViewModel(job: job)
        #expect(sut.salaryText == "$140k – $180k")
    }

    @Test func showsNotDisclosedWhenSalaryMissing() {
        let job = Job.samples[2] // salary == nil
        let sut = JobDetailViewModel(job: job)
        #expect(sut.salaryText == "Not disclosed")
    }
}
