//
//  APIError.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation

/// Errors that can surface from the networking / data layer.
enum APIError: Error, Equatable, LocalizedError {
    case invalidURL
    case transport(String)
    case unacceptableStatusCode(Int)
    case decoding(String)
    case resourceNotFound(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request address was invalid."
        case .transport:
            return "We couldn't reach the server. Check your connection and try again."
        case let .unacceptableStatusCode(code):
            return "The server responded with an error (code \(code))."
        case .decoding:
            return "We received an unexpected response from the server."
        case let .resourceNotFound(name):
            return "Couldn't find the resource “\(name)”."
        }
    }
}
