//
//  RemotiveJobMapper.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation

/// Maps Remotive wire-format DTOs into the app's domain `Job` model.
struct RemotiveJobMapper {
    func map(_ dto: RemotiveJobDTO) -> Job {
        Job(
            id: String(dto.id),
            title: dto.title,
            company: Company(
                name: dto.companyName,
                about: "\(dto.companyName) is hiring remotely.",
                logoURL: dto.companyLogo.flatMap(URL.init(string:))
            ),
            location: dto.candidateRequiredLocation?.nilIfBlank ?? "Remote",
            salary: parseSalary(dto.salary),
            description: dto.description.strippingHTML
        )
    }

    func map(_ response: RemotiveResponseDTO) -> [Job] {
        response.jobs.map(map)
    }

    /// Remotive's `salary` is free-form (e.g. "$90k - $120k", "€70000",
    /// "Up to $50,000", "")
    func parseSalary(_ raw: String?) -> SalaryRange? {
        guard let raw = raw?.nilIfBlank else { return nil }

        let currency = detectCurrency(in: raw)
        let numbers = extractAmounts(from: raw)
        guard !numbers.isEmpty else { return nil }

        if numbers.count >= 2 {
            return SalaryRange(min: numbers.min(), max: numbers.max(), currency: currency)
        }
        let lowered = raw.lowercased()
        if lowered.contains("up to") || lowered.contains("max") {
            return SalaryRange(min: nil, max: numbers[0], currency: currency)
        }
        return SalaryRange(min: numbers[0], max: nil, currency: currency)
    }

    private func detectCurrency(in text: String) -> String {
        if text.contains("€") { return "EUR" }
        if text.contains("£") { return "GBP" }
        if text.contains("₹") { return "INR" }
        return "USD"
    }

    /// Pulls amounts out of text
    private func extractAmounts(from text: String) -> [Int] {
        var results: [Int] = []
        let scalars = Array(text)
        var index = 0
        while index < scalars.count {
            guard scalars[index].isNumber else { index += 1; continue }
            var numberString = ""
            while index < scalars.count, scalars[index].isNumber || scalars[index] == "," || scalars[index] == "." {
                if scalars[index].isNumber { numberString.append(scalars[index]) }
                index += 1
            }
            guard var value = Int(numberString) else { continue }
            if index < scalars.count, scalars[index] == "k" || scalars[index] == "K" {
                value *= 1_000
                index += 1
            }
            results.append(value)
        }
        return results
    }
}

private extension String {
    var nilIfBlank: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
    
    var strippingHTML: String {
        replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&amp;", with: "&")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
