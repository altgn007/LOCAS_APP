import SwiftUI

/// Two steps on the original layout: send a 6-digit code to the email, then
/// enter the code with a new password. (The 2024 screen promised a link; a
/// code works without a website to open it.)
struct ForgotView: View {
    @Environment(\.dismiss) private var dismiss
    @State var email = ""
    @State private var code = ""
    @State private var newPassword = ""
    @State private var codeSent = false
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var done = false

    var body: some View {
        VStack(spacing: 28) {
            VStack(spacing: 8) {
                Text(done ? "Password changed" : "Forgot your password?").font(.title.bold())
                Text(subtitle).fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)

            if done {
                SignButton(title: "Back to sign in") { dismiss() }
            } else if codeSent {
                TextField("6-digit code", text: $code)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .locasField()
                    .onChange(of: code) { _, value in
                        let digits = String(value.filter(\.isNumber).prefix(6))
                        if digits != value { code = digits }
                    }
                PasswordCheckField(text: $newPassword)
                SignButton(title: "Reset password", action: reset)
                    .disabled(isLoading)
                Button("Send a new code") { codeSent = false; code = "" }
                    .tint(.primary)
            } else {
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .locasField()
                SignButton(title: "Send", action: sendCode)
                    .disabled(isLoading)
            }

            ErrorText(message: errorMessage)
            Spacer()
        }
        .padding()
        .padding(.top, 20)
    }

    private var subtitle: String {
        if done { return "You can now sign in with your new password." }
        if codeSent { return "If an account exists for \(email), we sent it a 6-digit code. It expires in 15 minutes." }
        return "Enter your email address and we will send you a code to create a new password"
    }

    private func sendCode() {
        let address = email.trimmingCharacters(in: .whitespaces)
        guard address.contains("@") else {
            errorMessage = "Please enter a valid email address."
            return
        }
        isLoading = true
        Task { @MainActor in
            defer { isLoading = false }
            do {
                try await NetworkManager.shared.requestPasswordReset(email: address)
                email = address
                errorMessage = nil
                codeSent = true
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func reset() {
        guard code.count == 6 else {
            errorMessage = "Enter the 6-digit code from the email."
            return
        }
        guard PasswordRules.isValid(newPassword) else {
            errorMessage = PasswordRules.message
            return
        }
        isLoading = true
        Task { @MainActor in
            defer { isLoading = false }
            do {
                try await NetworkManager.shared.resetPassword(email: email, code: code, newPassword: newPassword)
                errorMessage = nil
                done = true
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

#Preview {
    ForgotView()
}
