//
//  ViewState.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation

/// A state representation of an asynchronous, data-backed screen.
enum ViewState<Value: Equatable>: Equatable {
    case loading
    case loaded(Value)
    case empty(message: String)
    case error(message: String)
}

extension ViewState {
    var value: Value? {
        if case let .loaded(value) = self { return value }
        return nil
    }

    var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }
}
