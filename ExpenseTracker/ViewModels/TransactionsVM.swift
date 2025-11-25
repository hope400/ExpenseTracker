//
//  TransactionsVM.swift
//  ExpenseTracker
//
//  Created by user286283 on 11/10/25.
//

import SwiftUI
import FirebaseFirestore


@MainActor
class TransactionsVM: ObservableObject {
    @Published var transactions: [Transaction] = []
    @Published var isLoading = false

    var totalIncome: Double {
        transactions.filter { $0.type == .income }.map { $0.amount }.reduce(0, +)
    }

    var totalExpense: Double {
        transactions.filter { $0.type == .expense }.map { $0.amount }.reduce(0, +)
    }

    var balance: Double {
        totalIncome - totalExpense
    }

    private let db = Firestore.firestore()

    init() {
        fetchTransactions()
    }

    func fetchTransactions() {
        isLoading = true
        db.collection("transactions").getDocuments { [weak self] snapshot, error in
            guard let self = self else { return }
            self.isLoading = false
            if let error = error {
                print("Error fetching transactions: \(error)")
                return
            }
            if let docs = snapshot?.documents {
                self.transactions = docs.compactMap { doc in
                    try? doc.data(as: Transaction.self)
                }
            }
        }
    }

    func addTransaction(_ txn: Transaction) {
        do {
            let ref = try db.collection("transactions").addDocument(from: txn)

            var savedTxn = txn
            savedTxn.id = ref.documentID

            transactions.append(savedTxn)
        } catch {
            print("Error adding transaction: \(error)")
        }
    }

    
    func clearAllTransactions() {
        let collection = db.collection("transactions")

        // First delete from Firestore
        collection.getDocuments { [weak self] snapshot, error in
            guard let self = self else { return }
            if let error = error {
                print("Error clearing transactions: \(error)")
                return
            }

            snapshot?.documents.forEach { doc in
                collection.document(doc.documentID).delete()
            }

            // Then clear the local array
            DispatchQueue.main.async {
                self.transactions.removeAll()
            }
        }
    }


    func delete(at offsets: IndexSet) {
        for index in offsets {
            let txn = transactions[index]
            if let id = txn.id {
                db.collection("transactions").document(id).delete { error in
                    if let error = error {
                        print("Error deleting transaction: \(error)")
                    }
                }
            }
        }
        transactions.remove(atOffsets: offsets)
    }
}
