//
//  RootView.swift
//  ExpenseTracker
//
//  Created by user286283 on 11/25/25.
//

import SwiftUI
import FirebaseAuth

struct RootView: View {

    @EnvironmentObject var appSettings: AppSettings

    var body: some View {
        Group {
            if Auth.auth().currentUser != nil {
                HomeView()
            } else {
                ProfileView()        
            }
        }
    }
}
