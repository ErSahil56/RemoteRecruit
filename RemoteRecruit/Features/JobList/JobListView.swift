//
//  JobListView.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import SwiftUI

struct JobListView: View {
    @StateObject private var viewModel: JobListViewModel
    private let container: AppContainer

    init(container: AppContainer) {
        self.container = container
        _viewModel = StateObject(wrappedValue: container.makeJobListViewModel())
    }

    var body: some View {
        NavigationView {
            content
                .navigationTitle("Job Openings")
                .searchable(
                    text: $viewModel.searchText,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: "Search by title or company"
                )
        }
        .navigationViewStyle(.stack)
        .task { await viewModel.loadJobs() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            LoadingView()
        case let .loaded(jobs):
            jobList(jobs)
        case let .empty(message):
            EmptyStateView(message: message)
        case let .error(message):
            ErrorStateView(message: message) {
                Task { await viewModel.retry() }
            }
        }
    }

    private func jobList(_ jobs: [Job]) -> some View {
        List(jobs) { job in
            NavigationLink {
                JobDetailView(viewModel: container.makeJobDetailViewModel(for: job))
            } label: {
                JobRowView(job: job)
            }
        }
        .listStyle(.plain)
        .refreshable { await viewModel.refresh() }
    }
}

#Preview("Loaded") {
    JobListView(container: AppContainer(jobService: StubJobService(jobs: Job.samples)))
}

#Preview("Empty") {
    JobListView(container: AppContainer(jobService: StubJobService(jobs: [])))
}

#Preview("Error") {
    JobListView(container: AppContainer(jobService: StubJobService(outcome: .failure(APIError.transport("offline")))))
}
