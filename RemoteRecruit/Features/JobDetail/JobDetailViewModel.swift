//
//  JobDetailViewModel.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation
import Combine

/// Presentation logic for the job detail screen.
@MainActor
final class JobDetailViewModel: ObservableObject {
    let job: Job

    init(job: Job) {
        self.job = job
    }

    var title: String { job.title }
    var companyName: String { job.company.name }
    var companyAbout: String { job.company.about }
    var companyLogoURL: URL? { job.company.logoURL }
    var location: String { job.location }
    var salaryText: String { job.salary?.formatted ?? "Not disclosed" }
    var description: String { job.description }
}
