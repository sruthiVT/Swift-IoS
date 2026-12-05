import SwiftUI
import Security

struct LoginView: View {

    @State private var isAuthenticated = false
    @State private var isSettingUpPIN = KeychainHelper.loadPIN() == nil
    @State private var isConfirmingPIN = false

    @State private var pin = ""
    @State private var confirmPin = ""
    @State private var pinError = ""

    private let purple = Color(red: 0.40, green: 0.24, blue: 0.75)
    private let lightPurple = Color(red: 0.95, green: 0.92, blue: 1.0)

    private var enteredPIN: String {
        isConfirmingPIN ? confirmPin : pin
    }

    var body: some View {

        NavigationStack {

            VStack(spacing: 25) {

                Spacer()

                // App Logo
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 60))
                    .foregroundColor(purple)

                Text("Freelance Invoice Tracker")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(purple)

                Text("Manage your invoices and payments easily")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

                Spacer()

                // PIN Heading
                Text(
                    isSettingUpPIN
                    ? (isConfirmingPIN ? "Confirm Your PIN" : "Create Your PIN")
                    : "Enter Your PIN"
                )
                .font(.title3)
                .fontWeight(.semibold)

                Text(
                    isSettingUpPIN
                    ? "Choose a personal 4-digit PIN"
                    : "Enter your 4-digit PIN to continue"
                )
                .font(.subheadline)
                .foregroundColor(.secondary)

                // PIN Indicators
                HStack(spacing: 18) {

                    ForEach(0..<4, id: \.self) { index in

                        Circle()
                            .fill(
                                index < enteredPIN.count
                                ? purple
                                : lightPurple
                            )
                            .frame(width: 16, height: 16)
                    }
                }
                .padding(.vertical, 10)

                // Error Message
                if !pinError.isEmpty {

                    Text(pinError)
                        .font(.caption)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                }

                // Number Keypad
                LazyVGrid(
                    columns: Array(
                        repeating: GridItem(.flexible()),
                        count: 3
                    ),
                    spacing: 15
                ) {

                    ForEach(1...9, id: \.self) { number in

                        numberButton("\(number)") {
                            addDigit("\(number)")
                        }
                    }

                    Color.clear
                        .frame(height: 55)

                    numberButton("0") {
                        addDigit("0")
                    }

                    Button {
                        removeDigit()
                    } label: {

                        ZStack {

                            Circle()
                                .fill(lightPurple)
                                .frame(width: 55, height: 55)

                            Image(systemName: "delete.left.fill")
                                .font(.title2)
                                .foregroundColor(purple)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 55)
                    }
                }
                .padding(.horizontal, 20)

                // Main PIN Button
                Button {

                    handlePIN()

                } label: {

                    Text(
                        isSettingUpPIN
                        ? (isConfirmingPIN ? "Save PIN" : "Continue")
                        : "Unlock"
                    )
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(purple)
                    .foregroundColor(.white)
                    .cornerRadius(14)
                }
                .disabled(enteredPIN.count != 4)
                .opacity(enteredPIN.count == 4 ? 1 : 0.5)
                .padding(.horizontal, 20)

                Spacer()
            }
            .padding()
            .background(Color(red: 0.98, green: 0.97, blue: 1.0))
            .navigationDestination(isPresented: $isAuthenticated) {
                DashboardView()
            }
        }
        .tint(purple)
    }

    // Number Button
    func numberButton(
        _ number: String,
        action: @escaping () -> Void
    ) -> some View {

        Button(action: action) {

            Text(number)
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(purple)
                .frame(maxWidth: .infinity)
                .frame(height: 55)
                .background(lightPurple)
                .cornerRadius(14)
        }
    }

    // Add PIN Digit
    func addDigit(_ digit: String) {

        guard enteredPIN.count < 4 else { return }

        if isConfirmingPIN {
            confirmPin += digit
        } else {
            pin += digit
        }

        pinError = ""
    }

    // Remove PIN Digit
    func removeDigit() {

        if isConfirmingPIN {

            if !confirmPin.isEmpty {
                confirmPin.removeLast()
            }

        } else {

            if !pin.isEmpty {
                pin.removeLast()
            }
        }

        pinError = ""
    }

    // Handle PIN
    func handlePIN() {

        if isSettingUpPIN {

            if !isConfirmingPIN {

                isConfirmingPIN = true
                confirmPin = ""
                pinError = "Enter your PIN again to confirm."

            } else {

                if pin == confirmPin {

                    if KeychainHelper.savePIN(pin) {
                        isAuthenticated = true
                    } else {
                        pinError = "Could not save PIN. Please try again."
                        confirmPin = ""
                    }

                } else {

                    pinError = "PINs do not match. Try again."
                    confirmPin = ""
                }
            }

        } else {

            if let savedPIN = KeychainHelper.loadPIN(),
               pin == savedPIN {

                isAuthenticated = true

            } else {

                pinError = "Incorrect PIN. Please try again."
                pin = ""
            }
        }
    }
}

// Secure PIN Storage
private enum KeychainHelper {

    private static let account = "FreelanceInvoiceTrackerPIN"

    private static var query: [String: Any] {

        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: account,
            kSecAttrService as String:
                Bundle.main.bundleIdentifier ?? "FreelanceInvoiceTracker"
        ]
    }

    static func savePIN(_ pin: String) -> Bool {

        SecItemDelete(query as CFDictionary)

        var item = query
        item[kSecValueData as String] = Data(pin.utf8)

        return SecItemAdd(item as CFDictionary, nil) == errSecSuccess
    }

    static func loadPIN() -> String? {

        var search = query
        search[kSecReturnData as String] = true
        search[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: CFTypeRef?

        let status = SecItemCopyMatching(
            search as CFDictionary,
            &result
        )

        guard status == errSecSuccess,
              let data = result as? Data,
              let pin = String(data: data, encoding: .utf8)
        else {
            return nil
        }

        return pin
    }
}

