//
//  Extensions.swift
//  ExpenseTracker
//
//  Created by user286283 on 11/10/25.
//

import Foundation

extension Double {
    func formattedCurrency(_ code: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = code         
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 0
        return formatter.string(from: NSNumber(value: self)) ?? "\(self)"
    }
}

