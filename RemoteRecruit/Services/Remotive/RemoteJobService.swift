//
//  RemoteJobService.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation

/// Live `JobServicing` implementation
struct RemoteJobService: JobServicing {
    private let httpClient: HTTPClient
    private let mapper: RemotiveJobMapper
    private let decoder: JSONDecoder

    init(
        httpClient: HTTPClient,
        mapper: RemotiveJobMapper = RemotiveJobMapper(),
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.httpClient = httpClient
        self.mapper = mapper
        self.decoder = decoder
    }

    func fetchJobs() async throws -> [Job] {
        let data = try await httpClient.data(from: .remotiveJobs())
        do {
            let response = try decoder.decode(RemotiveResponseDTO.self, from: data)
            return mapper.map(response)
        } catch {
            throw APIError.decoding(String(describing: error))
        }
    }
}
