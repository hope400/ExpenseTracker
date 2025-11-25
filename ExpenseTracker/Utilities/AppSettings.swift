//
//  AppSettings.swift
//  ExpenseTracker
//
//  Created by user286283 on 11/25/25.
//

import SwiftUI
import Combine

class AppSettings: ObservableObject {

    @AppStorage("currencyCode") var currencyCode = "USD"      { willSet { objectWillChange.send() } }
    @AppStorage("monthlyBudget") var monthlyBudget: Double = 500 { willSet { objectWillChange.send() } }
    @AppStorage("firstDayOfMonth") var firstDay = 1           { willSet { objectWillChange.send() } }
    @AppStorage("darkModeEnabled") var darkMode = false       { willSet { objectWillChange.send() } }
    @AppStorage("biometricsEnabled") var biometrics = false   { willSet { objectWillChange.send() } }
    @AppStorage("autoLockTime") var autoLockTime = 30         { willSet { objectWillChange.send() } }
    @AppStorage("spendingAlerts") var spendingAlerts = true   { willSet { objectWillChange.send() } }
    @AppStorage("dashboardEnabled") var dashboardEnabled = true { willSet { objectWillChange.send() } }

    @AppStorage("userLoggedIn") var userLoggedIn = false       { willSet { objectWillChange.send() } }
}
