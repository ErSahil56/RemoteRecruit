//
//  StubJobService.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation

struct StubJobService: JobServicing {
    enum Outcome {
        case success([Job])
        case failure(Error)
    }

    private let outcome: Outcome
    private let delay: TimeInterval

    init(outcome: Outcome, delay: TimeInterval = 0) {
        self.outcome = outcome
        self.delay = delay
    }

    init(jobs: [Job], delay: TimeInterval = 0) {
        self.init(outcome: .success(jobs), delay: delay)
    }

    func fetchJobs() async throws -> [Job] {
        if delay > 0 { try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000)) }
        switch outcome {
        case let .success(jobs): return jobs
        case let .failure(error): throw error
        }
    }
}

extension Job {
    /// Sample data for previews and tests.
    static let samples: [Job] = [
        Job(
            id: "1",
            title: "Senior iOS Engineer",
            company: Company(name: "Aurora Labs", about: "Aurora Labs builds privacy-first mobile experiences for millions of users worldwide."),
            location: "Remote (US)",
            salary: SalaryRange(min: 140_000, max: 180_000, currency: "USD"),
            description: "We're looking for a senior iOS engineer to lead development of our flagship app using SwiftUI, async/await, and a clean MVVM architecture."
        ),
        Job(
            id: "2",
            title: "Mobile Platform Engineer",
            company: Company(name: "Northwind", about: "Northwind powers logistics for the modern supply chain."),
            location: "Remote (EU)",
            salary: SalaryRange(min: 80_000, max: 110_000, currency: "EUR"),
            description: "Own the mobile CI/CD pipeline and developer tooling that keeps our engineers shipping fast and safely."
        ),
        Job(
            id: "3",
            title: "iOS Developer",
            company: Company(name: "Brightwave", about: "Brightwave is a health-tech startup on a mission to make care accessible."),
            location: "Remote (Worldwide)",
            salary: nil,
            description: "Join a small, senior team building delightful patient-facing iOS apps from the ground up."
        )
    ]
}
