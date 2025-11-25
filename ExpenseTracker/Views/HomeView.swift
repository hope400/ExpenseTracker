
import SwiftUI

struct HomeView: View {
    
    @EnvironmentObject var appSettings: AppSettings
    @StateObject private var vm = TransactionsVM()
    @State private var showAdd = false
    @State private var selectedTab: MainTabView.Tab = .home

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {

                Group {
                    switch selectedTab {
                    case .home:
                        ScrollView {
                            VStack(spacing: 16) {
                                headerSection
                                transactionsSection
                                Spacer(minLength: 80)
                            }
                        }

                    case .dashboard:
                        DashboardView(vm: vm)

                    case .profile:
                        ProfileView()

                    case .settings:
                        SettingsView(vm: vm)
                    }
                }
                .animation(.easeInOut, value: selectedTab)

                // Floating Add Button only on Home tab
                if selectedTab == .home {
                    addButton
                        .padding(.bottom, 80)
                }

                MainTabView(selectedTab: $selectedTab)
            }
            .toolbar(selectedTab == .home ? .automatic : .hidden, for: .navigationBar)
            .navigationTitle(selectedTab == .home ? "Expense Tracker" : "")
        }
    }
}

// MARK: - Sections
extension HomeView {

    private var headerSection: some View {
        TotalsCard(
            balance: vm.balance,
            income: vm.totalIncome,
            expense: vm.totalExpense
        )
        .environmentObject(appSettings)
        .padding(.horizontal)
        .padding(.top, 10)
    }

    private var transactionsSection: some View {
        Group {
            if vm.isLoading {
                ProgressView("Loading transactions...")
                    .padding()

            } else if vm.transactions.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "tray")
                        .font(.largeTitle)
                        .foregroundColor(.gray.opacity(0.7))
                    Text("No transactions yet")
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 80)

            } else {
                LazyVStack(spacing: 10) {
                    ForEach(vm.transactions) { txn in
                        TransactionRow(txn: txn)
                            .environmentObject(appSettings)   // 🔥 Currency formatting
                            .padding(.horizontal)
                            .contextMenu {
                                Button(role: .destructive) {
                                    if let idx = vm.transactions.firstIndex(where: { $0.id == txn.id }) {
                                        vm.delete(at: IndexSet(integer: idx))
                                    }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
                .padding(.top, 5)
            }
        }
    }

    private var addButton: some View {
        Button(action: { showAdd = true }) {
            Image(systemName: "plus")
                .font(.title2.bold())
                .foregroundColor(.white)
                .padding(20)
                .background(Circle().fill(Color.blue))
                .shadow(color: .black.opacity(0.2), radius: 6, x: 0, y: 4)
        }
        .sheet(isPresented: $showAdd) {
            AddTransactionView { newTxn in
                vm.addTransaction(newTxn)
            }
            .environmentObject(appSettings)    //  So Add screen shows correct currency
            .presentationDetents([.medium, .large])
        }
    }
}

// MARK: - Subviews
struct TransactionRow: View {
    @EnvironmentObject var appSettings: AppSettings
    let txn: Transaction

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.gray.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: txn.category.icon)
                    .foregroundColor(.blue)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(txn.category.displayName)
                    .font(.headline)
                if let note = txn.note, !note.isEmpty {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Text((txn.type == .expense ? -txn.amount : txn.amount)
                .formattedCurrency(appSettings.currencyCode))   // 🔥 Dynamic currency
                .foregroundColor(txn.type == .expense ? .red : .green)
                .font(.headline)
        }
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.15))
        )
    }
}

struct TotalsCard: View {
    @EnvironmentObject var appSettings: AppSettings
    let balance: Double
    let income: Double
    let expense: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Balance")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(balance.formattedCurrency(appSettings.currencyCode))   // 🔥 Currency applied
                .font(.system(size: 36, weight: .bold))

            HStack {
                Label(income.formattedCurrency(appSettings.currencyCode), systemImage: "arrow.up.right")
                    .foregroundColor(.green)

                Spacer()

                Label(expense.formattedCurrency(appSettings.currencyCode), systemImage: "arrow.down.right")
                    .foregroundColor(.red)
            }
            .font(.subheadline.bold())
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 16).fill(.ultraThinMaterial))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gray.opacity(0.2))
        )
    }
}

#Preview {
    HomeView()
        .environmentObject(AppSettings())
}

