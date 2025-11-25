//
//  MainTabView.swift
//  ExpenseTracker
//
//  Created by user286283 on 11/11/25.
//

import SwiftUI

struct MainTabView: View {
    @Binding var selectedTab: Tab
    @EnvironmentObject var appSettings: AppSettings     

    enum Tab: Hashable {
        case home, dashboard, profile, settings
    }

    var body: some View {
        HStack {

            tabButton(icon: "house.fill", title: "Home", tab: .home)

            Spacer()

           
            if appSettings.dashboardEnabled {
                tabButton(icon: "chart.bar.fill", title: "Dashboard", tab: .dashboard)
                Spacer()
            }

            tabButton(icon: "person.fill", title: "Profile", tab: .profile)

            Spacer()

            tabButton(icon: "gearshape.fill", title: "Settings", tab: .settings)
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 25))
        .shadow(color: .black.opacity(0.1), radius: 5, y: 2)
        .padding()
    }

    private func tabButton(icon: String, title: String, tab: Tab) -> some View {
        Button {
            selectedTab = tab
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(selectedTab == tab ? .blue : .gray)
                Text(title)
                    .font(.caption2)
                    .foregroundColor(selectedTab == tab ? .blue : .gray)
            }
        }
    }
}
