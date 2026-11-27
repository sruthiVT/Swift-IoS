import SwiftUI
import LocalAuthentication

struct LoginView: View {

    @State private var isAuthenticated = false
    @State private var showManualLogin = false
    @State private var username = ""
    @State private var password = ""
    @State private var loginError = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 25) {

                Spacer()

                Image(systemName: "doc.text.fill")
                    .font(.system(size: 65))
                    .foregroundColor(.blue)

                Text("Freelance Invoice Tracker")
                    .font(.title)
                    .fontWeight(.bold)

                Text("Manage your invoices and payments easily")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

                Spacer()

                Button(action: authenticateUser) {
                    Label("Login with Face ID", systemImage: "faceid")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }

                Button("Login Manually") {
                    showManualLogin = true
                }
                .font(.headline)

                Spacer()
            }
            .padding()
            .navigationDestination(isPresented: $isAuthenticated) {
                DashboardView()
            }
            .sheet(isPresented: $showManualLogin) {
                manualLoginView
            }
        }
    }

    // Biometric authentication
    func authenticateUser() {
        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(
            .deviceOwnerAuthentication,
            error: &error
        ) {
            context.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: "Login to your invoice tracker"
            ) { success, authenticationError in
                DispatchQueue.main.async {
                    if success {
                        isAuthenticated = true
                    }
                }
            }
        } else {
            showManualLogin = true
        }
    }

    // Manual login screen
    var manualLoginView: some View {
        NavigationStack {
            VStack(spacing: 20) {

                Text("Manual Login")
                    .font(.title2)
                    .bold()

                TextField("Enter username", text: $username)
                    .textFieldStyle(.roundedBorder)

                SecureField("Enter password", text: $password)
                    .textFieldStyle(.roundedBorder)

                
if !loginError.isEmpty {
    Text(loginError)
        .foregroundColor(.red)
        .font(.caption)
}

Button("Login") {
    if username == "admin" && password == "1234" {
        loginError = ""
        showManualLogin = false
        isAuthenticated = true
    } else {
        loginError = "Invalid username or password"
    }
}
.frame(maxWidth: .infinity)
.padding()
.background(Color.blue)
.foregroundColor(.white)
.cornerRadius(12)

            }
            .padding()
        }
    }
}
