//
//  AppContainer.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation

@MainActor
final class AppContainer {
    let jobService: JobServicing
    let jobFilter: JobFiltering

    init(jobService: JobServicing, jobFilter: JobFiltering? = nil) {
        self.jobService = jobService
        self.jobFilter = jobFilter ?? JobFilter()
    }

    @MainActor static func makeDefault() -> AppContainer {
        AppContainer(jobService: BundledJobService())
    }

    @MainActor static func makeLive() -> AppContainer {
        AppContainer(jobService: RemoteJobService(httpClient: URLSessionHTTPClient()))
    }

    func makeJobListViewModel() -> JobListViewModel {
        JobListViewModel(jobService: jobService, jobFilter: jobFilter)
    }

    func makeJobDetailViewModel(for job: Job) -> JobDetailViewModel {
        JobDetailViewModel(job: job)
    }
}

