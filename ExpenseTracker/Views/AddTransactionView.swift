//
//  AddTransactionView.swift
//  ExpenseTracker
//
//  Created by user286283 on 11/10/25.
//

import Foundation
import SwiftUI

struct AddTransactionView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var type: TxnType = .expense
    @State private var amountText: String = ""
    @State private var category: Category = .food
    @State private var note: String = ""
    @State private var date: Date = .now

    var onSave: (Transaction) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Picker("Type", selection: $type) {
                    Text("Expense").tag(TxnType.expense)
                    Text("Income").tag(TxnType.income)
                }
                .pickerStyle(.segmented)

                TextField("Amount", text: $amountText)
                    .keyboardType(.decimalPad)

                Picker("Category", selection: $category) {
                    ForEach(Category.allCases) { c in
                        HStack {
                            Image(systemName: c.icon)
                            Text(c.displayName)
                        }
                        .tag(c)
                    }
                }

                DatePicker("Date", selection: $date, displayedComponents: [.date, .hourAndMinute])

                TextField("Note (optional)", text: $note)
            }
            .navigationTitle("Add Transaction")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        guard let amount = Double(amountText), amount > 0 else { return }
                        let txn = Transaction(type: type, amount: amount, category: category, note: note.isEmpty ? nil : note, date: date)
                        onSave(txn)
                        dismiss()
                    }
                    .disabled(Double(amountText) == nil)
                }
            }
        }
    }
}

#Preview {
    AddTransactionView { _ in }
}
