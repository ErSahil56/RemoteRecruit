//
//  Endpoint.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation

/// A value type describing a single HTTP endpoint.
struct Endpoint {
    let scheme: String
    let host: String
    let path: String
    let queryItems: [URLQueryItem]

    init(
        scheme: String = "https",
        host: String,
        path: String,
        queryItems: [URLQueryItem] = []
    ) {
        self.scheme = scheme
        self.host = host
        self.path = path
        self.queryItems = queryItems
    }

    var url: URL? {
        var components = URLComponents()
        components.scheme = scheme
        components.host = host
        components.path = path
        components.queryItems = queryItems.isEmpty ? nil : queryItems
        return components.url
    }
}

extension Endpoint {
    static func remotiveJobs(searchTerm: String? = nil) -> Endpoint {
        var items: [URLQueryItem] = []
        if let searchTerm, !searchTerm.isEmpty {
            items.append(URLQueryItem(name: "search", value: searchTerm))
        }
        return Endpoint(host: "remotive.com", path: "/api/remote-jobs", queryItems: items)
    }
}
