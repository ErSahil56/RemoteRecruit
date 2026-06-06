//
//  JobListViewModel.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation
import Combine

/// Presentation logic for the job list screen.
@MainActor
final class JobListViewModel: ObservableObject {
    @Published private(set) var state: ViewState<[Job]> = .loading

    /// Bound to the search field. Changes are debounced before filtering.
    @Published var searchText: String = "" {
        didSet {
            guard searchText != oldValue else { return }
            scheduleFilter()
        }
    }

    private let jobService: JobServicing
    private let jobFilter: JobFiltering
    private let searchDebounce: TimeInterval
    private var allJobs: [Job] = []
    private var debounceTask: Task<Void, Never>?

    init(
        jobService: JobServicing,
        jobFilter: JobFiltering,
        searchDebounce: TimeInterval = 0.3
    ) {
        self.jobService = jobService
        self.jobFilter = jobFilter
        self.searchDebounce = searchDebounce
    }

    /// Loads jobs from the service and resolves the resulting state.
    func loadJobs() async {
        state = .loading
        do {
            allJobs = try await jobService.fetchJobs()
            applyFilter()
        } catch {
            allJobs = []
            state = .error(message: Self.message(for: error))
        }
    }

    func retry() async {
        await loadJobs()
    }

    /// pull-to-refresh.
    func refresh() async {
        do {
            allJobs = try await jobService.fetchJobs()
            applyFilter()
        } catch {
            allJobs = []
            state = .error(message: Self.message(for: error))
        }
    }

    /// Applies the current search query and computes the resulting state.
    func applyFilter() {
        let filtered = jobFilter.filter(allJobs, query: searchText)
        state = resolveState(filtered: filtered)
    }

    private func resolveState(filtered: [Job]) -> ViewState<[Job]> {
        guard !filtered.isEmpty else {
            return .empty(message: emptyMessage)
        }
        return .loaded(filtered)
    }

    private var emptyMessage: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "There are no openings to show right now."
            : "No jobs match “\(searchText)”. Try a different title or company."
    }

    private func scheduleFilter() {
        debounceTask?.cancel()
        debounceTask = Task { [weak self, searchDebounce] in
            try? await Task.sleep(nanoseconds: UInt64(searchDebounce * 1_000_000_000))
            guard !Task.isCancelled else { return }
            self?.applyFilter()
        }
    }

    private static func message(for error: Error) -> String {
        (error as? LocalizedError)?.errorDescription
            ?? "Something went wrong. Please try again."
    }
}
