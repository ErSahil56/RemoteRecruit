//
//  SalaryRange.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation

/// A salary range for a job.
struct SalaryRange: Equatable, Hashable, Codable {
    let min: Int?
    let max: Int?
    let currency: String

    init(min: Int?, max: Int?, currency: String = "USD") {
        self.min = min
        self.max = max
        self.currency = currency
    }
}

extension SalaryRange {
    
    var isUndisclosed: Bool {
        min == nil && max == nil
    }

    var formatted: String {
        switch (min, max) {
        case let (lower?, upper?):
            return "\(format(lower)) – \(format(upper))"
        case let (lower?, nil):
            return "From \(format(lower))"
        case let (nil, upper?):
            return "Up to \(format(upper))"
        case (nil, nil):
            return "Not disclosed"
        }
    }

    private func format(_ amount: Int) -> String {
        let symbol = Self.symbol(for: currency)
        if amount >= 1_000 {
            let thousands = Double(amount) / 1_000
            let rounded = (thousands * 10).rounded() / 10
            let isWhole = rounded == rounded.rounded()
            let value = isWhole ? String(Int(rounded)) : String(rounded)
            return "\(symbol)\(value)k"
        }
        return "\(symbol)\(amount)"
    }

    private static func symbol(for currency: String) -> String {
        switch currency.uppercased() {
        case "USD": return "$"
        case "EUR": return "€"
        case "GBP": return "£"
        case "INR": return "₹"
        case "JPY": return "¥"
        default: return "\(currency) "
        }
    }
}
