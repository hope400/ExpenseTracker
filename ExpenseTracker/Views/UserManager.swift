//
//  UserManager.swift
//  ExpenseTracker
//
//  Created by user286283 on 11/12/25.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

class UserManager: ObservableObject {
    @Published var currentUser: UserProfile?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let db = Firestore.firestore()

    init() {
        checkUserStatus()
    }

    func checkUserStatus() {
        if let user = Auth.auth().currentUser {
            fetchUser(uid: user.uid)
        } else {
            currentUser = nil
        }
    }

    func register(name: String, email: String, password: String) {
        isLoading = true
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            guard let self = self else { return }
            self.isLoading = false
            if let error = error {
                self.errorMessage = error.localizedDescription
                return
            }

            guard let uid = result?.user.uid else { return }

            let profile = UserProfile(id: uid, name: name, email: email)
            self.saveUserToFirestore(profile)
        }
    }

    func login(email: String, password: String) {
        isLoading = true
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            guard let self = self else { return }
            self.isLoading = false
            if let error = error {
                self.errorMessage = error.localizedDescription
                return
            }

            if let user = result?.user {
                self.fetchUser(uid: user.uid)
            }
        }
    }

    func logout() {
        try? Auth.auth().signOut()
        currentUser = nil
    }

    private func saveUserToFirestore(_ profile: UserProfile) {
        do {
            try db.collection("users").document(profile.id).setData(from: profile)
            self.currentUser = profile
        } catch {
            self.errorMessage = "Failed to save user: \(error.localizedDescription)"
        }
    }

    private func fetchUser(uid: String) {
        db.collection("users").document(uid).getDocument { [weak self] snapshot, error in
            guard let self = self else { return }
            if let data = try? snapshot?.data(as: UserProfile.self) {
                self.currentUser = data
            }
        }
    }
}

struct UserProfile: Codable, Identifiable {
    let id: String
    let name: String
    let email: String
}
