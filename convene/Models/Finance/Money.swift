//
//  Money.swift
//  convene
//

import Foundation

struct Money: Codable, Hashable, Comparable, Sendable {
    let paise: Int64

    init(paise: Int64) {
        self.paise = paise
    }

    init(rupees: Decimal) {
        let decimalPaise = rupees * 100
        self.paise = NSDecimalNumber(decimal: decimalPaise).int64Value
    }

    var rupees: Decimal {
        Decimal(paise) / 100
    }

    var formatted: String {
        NSDecimalNumber(decimal: rupees).doubleValue.formatted(
            .currency(code: "INR")
                .locale(Locale(identifier: "en_IN"))
                .precision(.fractionLength(0...2))
        )
    }

    static func < (lhs: Money, rhs: Money) -> Bool {
        lhs.paise < rhs.paise
    }
}
