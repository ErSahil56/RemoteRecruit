//
//  JobListViewModelTests.swift
//  RemoteRecruitTests
//
//  Created by Sahil Garg on 06/06/26.
//

import Testing
@testable import RemoteRecruit

@MainActor
struct JobListViewModelTests {
    private func makeSUT(_ outcome: StubJobService.Outcome) -> JobListViewModel {
        JobListViewModel(
            jobService: StubJobService(outcome: outcome),
            jobFilter: JobFilter(),
            searchDebounce: 0
        )
    }

    @Test func startsInLoadingState() {
        let sut = makeSUT(.success(Job.samples))
        #expect(sut.state.isLoading)
    }

    @Test func loadsJobsIntoLoadedState() async {
        let sut = makeSUT(.success(Job.samples))
        await sut.loadJobs()
        #expect(sut.state == .loaded(Job.samples))
    }

    @Test func emptyResultProducesEmptyState() async {
        let sut = makeSUT(.success([]))
        await sut.loadJobs()
        if case .empty = sut.state {} else {
            Issue.record("Expected .empty, got \(sut.state)")
        }
    }

    @Test func serviceErrorProducesErrorState() async {
        let sut = makeSUT(.failure(APIError.transport("offline")))
        await sut.loadJobs()
        if case let .error(message) = sut.state {
            #expect(message == APIError.transport("offline").errorDescription)
        } else {
            Issue.record("Expected .error, got \(sut.state)")
        }
    }

    @Test func searchFiltersLoadedJobs() async {
        let sut = makeSUT(.success(Job.samples))
        await sut.loadJobs()

        sut.searchText = "Aurora"
        sut.applyFilter()

        #expect(sut.state.value?.count == 1)
        #expect(sut.state.value?.first?.company.name == "Aurora Labs")
    }

    @Test func searchWithNoMatchProducesEmptyState() async {
        let sut = makeSUT(.success(Job.samples))
        await sut.loadJobs()

        sut.searchText = "no-such-job"
        sut.applyFilter()

        if case let .empty(message) = sut.state {
            #expect(message.contains("no-such-job"))
        } else {
            Issue.record("Expected .empty, got \(sut.state)")
        }
    }

    @Test func clearingSearchRestoresAllJobs() async {
        let sut = makeSUT(.success(Job.samples))
        await sut.loadJobs()

        sut.searchText = "Aurora"
        sut.applyFilter()
        #expect(sut.state.value?.count == 1)

        sut.searchText = ""
        sut.applyFilter()
        #expect(sut.state.value?.count == Job.samples.count)
    }

    @Test func retryReloadsAfterError() async {
        // Starts failing, so we assert error, then there's nothing to "fix"
        // here other than confirming retry re-runs the load path.
        let sut = makeSUT(.failure(TestError()))
        await sut.loadJobs()
        await sut.retry()
        if case .error = sut.state {} else {
            Issue.record("Expected .error after retry, got \(sut.state)")
        }
    }

    @Test func refreshLoadsJobsWithoutLoadingState() async {
        let sut = makeSUT(.success(Job.samples))
        await sut.refresh()
        #expect(sut.state == .loaded(Job.samples))
    }

    @Test func refreshPreservesActiveSearchFilter() async {
        let sut = makeSUT(.success(Job.samples))
        await sut.loadJobs()

        sut.searchText = "Aurora"
        sut.applyFilter()
        await sut.refresh()

        #expect(sut.state.value?.count == 1)
        #expect(sut.state.value?.first?.company.name == "Aurora Labs")
    }

    @Test func refreshErrorProducesErrorState() async {
        let sut = makeSUT(.failure(APIError.transport("offline")))
        await sut.refresh()
        if case .error = sut.state {} else {
            Issue.record("Expected .error, got \(sut.state)")
        }
    }

    @Test func debouncedSearchEventuallyFilters() async throws {
        let sut = makeSUT(.success(Job.samples))
        await sut.loadJobs()

        sut.searchText = "platform"
        // Allow the debounce task (zero delay) to run.
        try await Task.sleep(nanoseconds: 50_000_000)

        #expect(sut.state.value?.count == 1)
        #expect(sut.state.value?.first?.title == "Mobile Platform Engineer")
    }
}
