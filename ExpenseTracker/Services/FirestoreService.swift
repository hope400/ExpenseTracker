//
//  FirestoreService.swift
//  ExpenseTracker
//
//  Created by user286283 on 11/10/25.
//

import Foundation
import FirebaseFirestore


final class FirestoreService {
    private let db = Firestore.firestore()
    private let collection = "transactions"

    func fetchTransactions() async throws -> [Transaction] {
        let snapshot = try await db.collection(collection)
            .order(by: "date", descending: true)
            .getDocuments()
        return snapshot.documents.compactMap { try? $0.data(as: Transaction.self) }
    }

    func addTransaction(_ txn: Transaction) async throws {
        _ = try db.collection(collection).addDocument(from: txn)
    }

    func deleteTransaction(_ txn: Transaction) async throws {
        if let id = txn.id {
            try await db.collection(collection).document(id).delete()
        }
    }
}

