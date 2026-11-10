//
//  Formatting.swift
//  Crypto
//
//  Created by Sahil Prasad on 05/11/26.
//

import Foundation

extension Double {
    private var currencyFormatterTo2: NumberFormatter {
        let formatter = NumberFormatter()
        formatter.usesGroupingSeparator = true
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "en_IN")
        formatter.currencyCode = "INR"
        formatter.currencySymbol = "₹"
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter
    }
    
    func upto2Decimal() -> String {
        let number = NSNumber(value: self)
        return currencyFormatterTo2.string(from: number) ?? "₹0.00"
    }
    
    private var currencyFormatterTo4: NumberFormatter {
        let formatter = NumberFormatter()
        formatter.usesGroupingSeparator = true
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "en_IN")
        formatter.currencyCode = "INR"
        formatter.currencySymbol = "₹"
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 6
        return formatter
    }
    
    func upto6Decimal() -> String {
        let number = NSNumber(value: self)
        return currencyFormatterTo4.string(from: number) ?? "₹0.00"
    }
    
    func numbertoString() -> String {
        return String(format: "%.2f", self)
    }
    
    func percentageToString() -> String {
        let sign = self >= 0 ? "+" : ""
        return sign + numbertoString() + "%"
    }
    
    func formattedWithAbbreviations() -> String {
        let num = abs(Double(self))
        let sign = (self < 0) ? "-" : ""

        switch num {
        case 1_000_000_000_000...:
            let formatted = num / 1_000_000_000_000
            return "\(sign)₹\(formatted.numbertoString())T"
        case 1_000_000_000...:
            let formatted = num / 1_000_000_000
            return "\(sign)₹\(formatted.numbertoString())B"
        case 1_000_000...:
            let formatted = num / 1_000_000
            return "\(sign)₹\(formatted.numbertoString())M"
        case 1_000...:
            let formatted = num / 1_000
            return "\(sign)₹\(formatted.numbertoString())K"
        case 0...:
            return upto2Decimal()
        default:
            return "\(sign)₹\(self)"
        }
    }
}
