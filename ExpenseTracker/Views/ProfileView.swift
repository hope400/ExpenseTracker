//
//  ProfileView.swift
//  ExpenseTracker
//
//  Created by user286283 on 11/11/25.
//
import SwiftUI
import FirebaseAuth

struct ProfileView: View {
    @StateObject private var userManager = UserManager()
    @State private var isLoginMode = false
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""

    @State private var goToHomeView = false   // used to show ContentView

    var body: some View {
        NavigationStack {
            VStack(spacing: 25) {
                // Header
                VStack(spacing: 4) {
                    Text(isLoginMode ? "Welcome Back" : "Create Account")
                        .font(.largeTitle.bold())
                    Text(isLoginMode ? "Login to your account"
                                     : "Join Our Expense Tracker Community")
                        .foregroundStyle(.secondary)
                        .font(.subheadline)
                }
                .padding(.top, 50)

                // Form
                VStack(spacing: 16) {
                    if !isLoginMode {
                        TextField("Full Name", text: $name)
                            .textFieldStyle(.roundedBorder)
                    }

                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .textFieldStyle(.roundedBorder)

                    SecureField("Password", text: $password)
                        .textFieldStyle(.roundedBorder)
                }
                .padding(.horizontal)

                // ACTION BUTTON
                Button {
                    if isLoginMode {
                        // LOGIN
                        userManager.login(email: email, password: password)

                        // After a short delay, if login worked, navigate to ContentView
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                            if userManager.currentUser != nil {
                                goToHomeView = true
                            }
                        }

                    } else {
                        // REGISTER
                        userManager.register(name: name, email: email, password: password)

                        // After register → switch to Login mode
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                            isLoginMode = true
                        }
                    }
                } label: {
                    HStack {
                        Spacer()
                        if userManager.isLoading {
                            ProgressView().tint(.white)
                        } else {
                            Text(isLoginMode ? "Login" : "Register")
                                .fontWeight(.semibold)
                        }
                        Spacer()
                    }
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .shadow(radius: 3)
                }
                .padding(.horizontal)
                .padding(.top, 10)

                // Error Message
                if let error = userManager.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                // Toggle Mode
                Button {
                    withAnimation {
                        isLoginMode.toggle()
                    }
                } label: {
                    Text(isLoginMode ? "Don’t have an account? Register"
                                     : "Already have an account? Login")
                        .font(.footnote)
                        .foregroundColor(.blue)
                }
                .padding(.top, 4)

                Spacer()

                // Show Profile When Logged In
                if let user = userManager.currentUser {
                    VStack(spacing: 16) {
                        Divider()
                        Text("👤 \(user.name)")
                            .font(.title2.bold())
                        Text(user.email)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Button(role: .destructive) {
                            userManager.logout()
                        } label: {
                            Text("Logout")
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red.opacity(0.9))
                                .foregroundColor(.white)
                                .cornerRadius(12)
                                .padding(.horizontal)
                        }
                    }
                    .padding(.bottom, 50)
                }
            }
            .background(
                LinearGradient(colors: [.white, .blue.opacity(0.1)],
                               startPoint: .top,
                               endPoint: .bottom)
                    .ignoresSafeArea()
            )
            .navigationBarHidden(true)
        }
        // Present ContentView full-screen after successful login
        .fullScreenCover(isPresented: $goToHomeView) {
            ContentView()
        }
    }
}

#Preview {
    ProfileView()
}
