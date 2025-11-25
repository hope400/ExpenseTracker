//
//  SettingsView.swift
//  ExpenseTracker
//
//  Created by user286283 on 11/11/25.
//
import SwiftUI

struct SettingsView: View {

    @EnvironmentObject var appSettings: AppSettings
    @ObservedObject var vm: TransactionsVM      

    @AppStorage("monthlyBudget") private var monthlyBudget: Double = 500
    @AppStorage("spendingAlerts") private var spendingAlerts = true
    @AppStorage("dashboardEnabled") private var dashboardEnabled = true
    @AppStorage("currencyCode") private var currencyCode = "USD"
    @AppStorage("darkModeEnabled") private var darkMode = false

    @State private var showCurrencySheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    // MARK: - PROFILE HEADER ONLY (no edit, no logout)
                    profileHeader

                    // MARK: - MONEY SETTINGS
                    settingsCard {

                        SettingsRow(icon: "dollarsign.circle.fill",
                                    color: .green,
                                    title: "Currency",
                                    subtitle: currencyCode)
                        .onTapGesture { showCurrencySheet = true }

                        Divider()

                        Stepper("Monthly Budget: \(Int(monthlyBudget))",
                                value: $monthlyBudget,
                                in: 50...5000,
                                step: 50)
                    }

                    // MARK: - APP BEHAVIOR
                    settingsCard {

                        SettingsToggleRow(icon: "chart.bar.fill",
                                          color: .purple,
                                          title: "Enable Dashboard Charts",
                                          isOn: $dashboardEnabled)

                        Divider()

                        SettingsToggleRow(icon: "bell.badge.fill",
                                          color: .orange,
                                          title: "Spending Alerts",
                                          isOn: $spendingAlerts)

                        Divider()

                        SettingsToggleRow(icon: "paintbrush.fill",
                                          color: .pink,
                                          title: "Dark Mode",
                                          isOn: $darkMode)
                    }

                    // MARK: - DATA MANAGEMENT (only Clear Data remains)
                    settingsCard {
                        Button(role: .destructive) {
                            vm.clearAllTransactions()   // Working delete-all action
                        } label: {
                            SettingsRow(icon: "trash.fill",
                                        color: .red,
                                        title: "Clear All Data")
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showCurrencySheet) {
                currencySelectionSheet
            }
        }
    }

    // MARK: - Profile Header
    private var profileHeader: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(Color.blue.opacity(0.2))
                .frame(width: 60, height: 60)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.system(size: 26))
                        .foregroundColor(.blue)
                )

            VStack(alignment: .leading) {
                Text("Your Account")
                    .font(.headline)
                Text("App Preferences")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 3, y: 3)
    }

    // MARK: - Currency Sheet
    private var currencySelectionSheet: some View {
        NavigationStack {
            List {
                ForEach(["USD", "EUR", "GBP", "RWF", "KES", "UGX", "ZAR"], id: \.self) { curr in
                    HStack {
                        Text(curr)
                        Spacer()
                        if currencyCode == curr {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        currencyCode = curr
                        showCurrencySheet = false
                    }
                }
            }
            .navigationTitle("Select Currency")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { showCurrencySheet = false }
                }
            }
        }
    }

    // MARK: - Settings Card
    @ViewBuilder
    private func settingsCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0) {
            content()
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, y: 3)
    }
}

#Preview {
    SettingsView(vm: TransactionsVM())
        .environmentObject(AppSettings())
}

// MARK: - Rows
struct SettingsRow: View {
    let icon: String
    let color: Color
    let title: String
    var subtitle: String? = nil

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.15))
                .cornerRadius(10)

            VStack(alignment: .leading) {
                Text(title).font(.body.weight(.medium))
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()
        }
    }
}

struct SettingsToggleRow: View {
    let icon: String
    let color: Color
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.15))
                .cornerRadius(10)

            Text(title)
                .font(.body.weight(.medium))

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
        }
    }
}
