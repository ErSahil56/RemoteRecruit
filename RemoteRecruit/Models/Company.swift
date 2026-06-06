//
//  Company.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation

/// Information about the company offering a job.
struct Company: Equatable, Hashable, Codable {
    let name: String
    let about: String
    let logoURL: URL?

    init(name: String, about: String, logoURL: URL? = nil) {
        self.name = name
        self.about = about
        self.logoURL = logoURL
    }
}
