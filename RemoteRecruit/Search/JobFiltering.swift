//
//  JobFiltering.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation

/// Filters a collection of jobs against a search query.
protocol JobFiltering: Sendable {
    func filter(_ jobs: [Job], query: String) -> [Job]
}

nonisolated struct JobFilter: JobFiltering {
    init() {}

    func filter(_ jobs: [Job], query: String) -> [Job] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return jobs }

        return jobs.filter { job in
            job.title.matches(trimmed) || job.companyName.matches(trimmed)
        }
    }
}

private extension String {
    func matches(_ query: String) -> Bool {
        range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) != nil
    }
}
