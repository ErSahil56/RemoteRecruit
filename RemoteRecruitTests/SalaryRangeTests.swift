//
//  SalaryRangeTests.swift
//  RemoteRecruitTests
//
//  Created by Sahil Garg on 06/06/26.
//

import Testing
@testable import RemoteRecruit

struct SalaryRangeTests {
    @Test func formatsFullRangeInThousands() {
        let salary = SalaryRange(min: 90_000, max: 120_000, currency: "USD")
        #expect(salary.formatted == "$90k – $120k")
    }

    @Test func formatsLowerBoundOnly() {
        let salary = SalaryRange(min: 90_000, max: nil, currency: "USD")
        #expect(salary.formatted == "From $90k")
    }

    @Test func formatsUpperBoundOnly() {
        let salary = SalaryRange(min: nil, max: 120_000, currency: "USD")
        #expect(salary.formatted == "Up to $120k")
    }

    @Test func formatsUndisclosedWhenBothNil() {
        let salary = SalaryRange(min: nil, max: nil)
        #expect(salary.formatted == "Not disclosed")
        #expect(salary.isUndisclosed)
    }

    @Test func formatsSmallAmountsWithoutThousandsSuffix() {
        let salary = SalaryRange(min: 70, max: 110, currency: "USD")
        #expect(salary.formatted == "$70 – $110")
    }

    @Test func usesCurrencySymbols() {
        #expect(SalaryRange(min: 80_000, max: nil, currency: "EUR").formatted == "From €80k")
        #expect(SalaryRange(min: 95_000, max: nil, currency: "GBP").formatted == "From £95k")
    }

    @Test func formatsFractionalThousands() {
        let salary = SalaryRange(min: 92_500, max: nil, currency: "USD")
        #expect(salary.formatted == "From $92.5k")
    }
}
