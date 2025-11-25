//
//  Transaction.swift
//  ExpenseTracker
//
//  Created by user286283 on 11/10/25.
//

import Foundation
import FirebaseFirestore

enum TxnType: String, Codable, CaseIterable { case expense, income }

enum Category: String, Codable, CaseIterable, Identifiable {
    case food, transport, bills, shopping, health, entertainment, salary, other
    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .food: return "Food"
        case .transport: return "Transport"
        case .bills: return "Bills"
        case .shopping: return "Shopping"
        case .health: return "Health"
        case .entertainment: return "Fun"
        case .salary: return "Salary"
        case .other: return "Other"
        }
    }

    var icon: String {
        switch self {
        case .food: return "fork.knife"
        case .transport: return "car.fill"
        case .bills: return "bolt.fill"
        case .shopping: return "bag.fill"
        case .health: return "heart.fill"
        case .entertainment: return "gamecontroller.fill"
        case .salary: return "banknote.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }
}

struct Transaction: Identifiable, Codable {
    @DocumentID var id: String?  // Firestore ID
    var type: TxnType
    var amount: Double
    var category: Category
    var note: String?
    var date: Date = .now
}
