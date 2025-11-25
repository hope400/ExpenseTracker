//
//  DashboardView.swift
//  ExpenseTracker
//
//  Created by user286283 on 11import SwiftUI

import SwiftUI
import Charts

struct DashboardView: View {

    @ObservedObject var vm: TransactionsVM
    @EnvironmentObject var appSettings: AppSettings      // currency + settings support

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ScrollView(.vertical, showsIndicators: true) {

                    VStack(spacing: 24) {

                        // MARK: - OVERVIEW
                        SummaryTile(title: "Total Balance",
                                    value: vm.balance.formattedCurrency(appSettings.currencyCode))

                        SummaryTile(title: "Total Income",
                                    value: vm.totalIncome.formattedCurrency(appSettings.currencyCode))

                        SummaryTile(title: "Total Expenses",
                                    value: vm.totalExpense.formattedCurrency(appSettings.currencyCode))

                        Divider().padding(.vertical, 4)

                        // MARK: - CATEGORY CHART
                        if !categoryTotals.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Spending by Category")
                                    .font(.headline)

                                Chart(categoryTotals) { item in
                                    BarMark(
                                        x: .value("Category", item.category),
                                        y: .value("Amount", item.amount)
                                    )
                                    .foregroundStyle(Color.blue.gradient)
                                }
                                .frame(height: 240)
                            }
                        }

                        Divider().padding(.vertical, 4)

                        // MARK: - DAILY SPENDING CHART
                        if !dailySpending.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Daily Spending (This Month)")
                                    .font(.headline)

                                Chart(dailySpending) { point in
                                    LineMark(
                                        x: .value("Date", point.date),
                                        y: .value("Amount", point.total)
                                    )
                                    .symbol(.circle)
                                    .foregroundStyle(Color.green)

                                    AreaMark(
                                        x: .value("Date", point.date),
                                        y: .value("Amount", point.total)
                                    )
                                    .foregroundStyle(Color.green.opacity(0.25))
                                }
                                .frame(height: 260)
                                .chartXAxis {
                                    AxisMarks(values: .stride(by: .day, count: 5))
                                }
                            }
                        } else {
                            Text("No recent transactions.")
                                .foregroundStyle(.secondary)
                                .padding(.top, 20)
                        }

                        Spacer(minLength: 50)
                    }
                    .frame(maxWidth: .infinity, alignment: .top)
                    .padding()
                }
                .frame(width: geometry.size.width, height: geometry.size.height)
            }
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - INTERNAL STRUCTS
    private struct CategoryTotal: Identifiable {
        let id = UUID()
        let category: String
        let amount: Double
    }

    private struct DailyPoint: Identifiable {
        let id = UUID()
        let date: Date
        let total: Double
    }

    // MARK: - CATEGORY TOTALS
    private var categoryTotals: [CategoryTotal] {
        let expenses = vm.transactions.filter { $0.type == .expense }

        let grouped = Dictionary(grouping: expenses, by: { $0.category.displayName })
            .mapValues { $0.map(\.amount).reduce(0, +) }

        return grouped
            .map { CategoryTotal(category: $0.key, amount: $0.value) }
            .sorted { $0.amount > $1.amount }
    }

    // MARK: - DAILY SPENDING FOR CURRENT MONTH
    private var dailySpending: [DailyPoint] {
        let cal = Calendar.current
        let now = Date()

        let thisMonth = vm.transactions.filter {
            $0.type == .expense &&
            cal.isDate($0.date, equalTo: now, toGranularity: .month)
        }

        let grouped = Dictionary(grouping: thisMonth, by: { cal.startOfDay(for: $0.date) })
            .mapValues { $0.map(\.amount).reduce(0, +) }

        return grouped
            .map { DailyPoint(date: $0.key, total: $0.value) }
            .sorted { $0.date < $1.date }
    }
}

// MARK: - SUMMARY TILE
private struct SummaryTile: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title2.bold())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(RoundedRectangle(cornerRadius: 16).fill(.ultraThinMaterial))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(.gray.opacity(0.2))
        )
    }
}

#Preview {
    DashboardView(vm: TransactionsVM())
        .environmentObject(AppSettings())
}
