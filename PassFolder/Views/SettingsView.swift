import SwiftUI

struct SettingsView: View {
    @AppStorage("passSigningServerURL") private var passSigningServerURL = ""

    @State private var openAIAPIKey = ""
    @State private var statusMessage: String?
    @State private var statusIsError = false

    private let keychainService = KeychainService()

    var body: some View {
        Form {
            Section {
                SecureField("OpenAI API key", text: $openAIAPIKey)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                HStack {
                    Button("Save Key") {
                        saveOpenAIKey()
                    }

                    Spacer()

                    Button("Remove", role: .destructive) {
                        removeOpenAIKey()
                    }
                    .disabled(openAIAPIKey.isEmpty)
                }
            } header: {
                Text("OpenAI")
            } footer: {
                Text("Optional and unused in Milestone 1. When enabled later, the user-provided key will be stored in Keychain and never hardcoded.")
            }

            Section {
                TextField("https://example.com/pass-signing", text: $passSigningServerURL)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            } header: {
                Text("Pass Signing Server")
            } footer: {
                Text("Wallet export requires a server that signs .pkpass files. Certificates, private keys, and signing logic must not be embedded in this iOS app.")
            }

            Section("Wallet Export") {
                Label("Disabled until a signing server exists", systemImage: "wallet.pass")
                    .foregroundStyle(.secondary)
            }

            if let statusMessage {
                Section {
                    Text(statusMessage)
                        .foregroundStyle(statusIsError ? .red : .secondary)
                }
            }
        }
        .navigationTitle("Settings")
        .onAppear(perform: loadOpenAIKeyStatus)
    }

    private func loadOpenAIKeyStatus() {
        do {
            openAIAPIKey = try keychainService.read(account: KeychainService.openAIAPIKeyAccount) ?? ""
            if openAIAPIKey.isEmpty == false {
                statusMessage = "OpenAI API key is stored in Keychain."
                statusIsError = false
            }
        } catch {
            statusMessage = error.localizedDescription
            statusIsError = true
        }
    }

    private func saveOpenAIKey() {
        do {
            let trimmedKey = openAIAPIKey.trimmedForStorage
            if trimmedKey.isEmpty {
                try keychainService.delete(account: KeychainService.openAIAPIKeyAccount)
                statusMessage = "OpenAI API key removed."
            } else {
                try keychainService.save(trimmedKey, account: KeychainService.openAIAPIKeyAccount)
                openAIAPIKey = trimmedKey
                statusMessage = "OpenAI API key saved to Keychain."
            }
            statusIsError = false
        } catch {
            statusMessage = error.localizedDescription
            statusIsError = true
        }
    }

    private func removeOpenAIKey() {
        do {
            try keychainService.delete(account: KeychainService.openAIAPIKeyAccount)
            openAIAPIKey = ""
            statusMessage = "OpenAI API key removed."
            statusIsError = false
        } catch {
            statusMessage = error.localizedDescription
            statusIsError = true
        }
    }
}
