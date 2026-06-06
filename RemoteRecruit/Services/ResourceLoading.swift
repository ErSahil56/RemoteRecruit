//
//  ResourceLoading.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation

protocol ResourceLoading: Sendable {
    func data(forResource name: String, withExtension ext: String) throws -> Data
}

/// Backed implementation of `ResourceLoading`.
struct BundleResourceLoader: ResourceLoading {
    private let bundle: Bundle

    init(bundle: Bundle = .main) {
        self.bundle = bundle
    }

    func data(forResource name: String, withExtension ext: String) throws -> Data {
        guard let url = bundle.url(forResource: name, withExtension: ext) else {
            throw APIError.resourceNotFound("\(name).\(ext)")
        }
        do {
            return try Data(contentsOf: url)
        } catch {
            throw APIError.resourceNotFound("\(name).\(ext)")
        }
    }
}
