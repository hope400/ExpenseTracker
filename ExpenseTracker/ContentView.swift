//
//  ContentView.swift
//  ExpenseTracker
//
//  Created by user286283 on 11/10/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                Text("💰 Expense Tracker")
                    .font(.largeTitle.bold())
                    .padding(.top, 80)

                Text("Track your expenses, analyze spending, and stay on budget.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                NavigationLink(destination: HomeView()) {
                    Text("Go to Home Page")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .cornerRadius(12)
                        .padding(.horizontal)
                }

                Spacer()
            }
            .navigationTitle("Welcome")
        }
    }
}

#Preview {
    ContentView()
}
