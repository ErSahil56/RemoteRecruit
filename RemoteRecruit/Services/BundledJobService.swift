//
//  BundledJobService.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation

/// `JobServicing` implementation that decodes jobs from a JSON resource
/// bundled with the app.
struct BundledJobService: JobServicing {
    private let resourceLoader: ResourceLoading
    private let resourceName: String
    private let decoder: JSONDecoder
    private let artificialDelay: TimeInterval

    init(
        resourceLoader: ResourceLoading = BundleResourceLoader(),
        resourceName: String = "jobs",
        decoder: JSONDecoder = JSONDecoder(),
        artificialDelay: TimeInterval = 0.6
    ) {
        self.resourceLoader = resourceLoader
        self.resourceName = resourceName
        self.decoder = decoder
        self.artificialDelay = artificialDelay
    }

    func fetchJobs() async throws -> [Job] {
        // Simulate network latency so the loading state is observable in-app.
        if artificialDelay > 0 {
            try? await Task.sleep(nanoseconds: UInt64(artificialDelay * 1_000_000_000))
        }

        let data = try resourceLoader.data(forResource: resourceName, withExtension: "json")
        do {
            return try decoder.decode([Job].self, from: data)
        } catch {
            throw APIError.decoding(String(describing: error))
        }
    }
}
