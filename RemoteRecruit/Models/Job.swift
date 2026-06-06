//
//  Job.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation

/// App domain model
struct Job: Identifiable, Equatable, Hashable, Codable {
    let id: String
    let title: String
    let company: Company
    let location: String
    let salary: SalaryRange?
    let description: String

    init(
        id: String,
        title: String,
        company: Company,
        location: String,
        salary: SalaryRange?,
        description: String
    ) {
        self.id = id
        self.title = title
        self.company = company
        self.location = location
        self.salary = salary
        self.description = description
    }
}

extension Job {
    var companyName: String { company.name }
}
