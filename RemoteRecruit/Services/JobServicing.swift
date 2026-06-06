//
//  JobServicing.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation

protocol JobServicing: Sendable {
    func fetchJobs() async throws -> [Job]
}
