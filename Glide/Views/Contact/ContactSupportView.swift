import SwiftUI

struct ContactSupportView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTopic: SupportTopic?
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var message: String = ""
    @State private var isSending = false
    @State private var sendResult: SendResult?
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("Tell us what's on your mind. We read every message.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Section("Topic") {
                    ForEach(SupportTopic.allCases) { topic in
                        Button {
                            selectedTopic = topic
                            HapticManager.shared.selection()
                        } label: {
                            HStack {
                                Image(systemName: topic.icon)
                                    .foregroundStyle(Color.accentColor)
                                    .frame(width: 24)
                                Text(topic.title)
                                Spacer()
                                if selectedTopic == topic {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(Color.accentColor)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }

                Section("Your Info") {
                    TextField("Name", text: $name)
                        .textInputAutocapitalization(.words)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section("Message") {
                    ZStack(alignment: .topLeading) {
                        if message.isEmpty {
                            Text("Describe your issue or feedback…")
                                .foregroundStyle(Color(.placeholderText))
                                .padding(.top, 8)
                                .padding(.leading, 4)
                        }
                        TextEditor(text: $message)
                            .frame(minHeight: 120)
                    }
                }

                Section {
                    Button {
                        Task { await sendMessage() }
                    } label: {
                        HStack {
                            if isSending {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("Send Message")
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(selectedTopic == nil || name.trimmingCharacters(in: .whitespaces).isEmpty || email.trimmingCharacters(in: .whitespaces).isEmpty || message.trimmingCharacters(in: .whitespaces).isEmpty || isSending)
                    .accessibilityHint("Submit your message to support")
                } footer: {
                    Text("Your message will be sent to \(AppConfig.contactEmail) via our feedback service.")
                        .font(.caption)
                }
            }
            .navigationTitle("Contact Support")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.secondary)
                }
            }
            .alert("Sent", isPresented: Binding(
                get: { sendResult == .success },
                set: { newValue in if !newValue { sendResult = nil } }
            )) {
                Button("Done") { dismiss() }
            } message: {
                Text("Thanks for reaching out. We'll reply within 1 business day.")
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
    }

    private func sendMessage() async {
        guard let topic = selectedTopic else { return }
        isSending = true

        let payload: [String: Any] = [
            "topic": topic.title,
            "name": name,
            "email": email,
            "message": message,
            "app": AppConfig.appName,
            "bundleId": AppConfig.bundleId,
            "version": AppConfig.appVersion
        ]

        guard let url = URL(string: "\(AppConfig.feedbackBackendURL)/api/feedback") else {
            isSending = false
            errorMessage = "Invalid feedback URL."
            showError = true
            return
        }

        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            request.timeoutInterval = 15

            let (_, response) = try await URLSession.shared.data(for: request)
            if let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) {
                sendResult = .success
            } else {
                throw URLError(.badServerResponse)
            }
        } catch {
            errorMessage = "Could not send message. Please email us at \(AppConfig.contactEmail) directly."
            showError = true
        }
        isSending = false
    }

    private enum SendResult { case success }

    enum SupportTopic: String, CaseIterable, Identifiable {
        case bugReport = "Bug Report"
        case featureRequest = "Feature Request"
        case question = "Question"
        case feedback = "General Feedback"
        case accountBilling = "Account & Billing"
        case dataExport = "Data & Export"
        case other = "Other"

        var id: String { rawValue }

        var title: String { rawValue }

        var icon: String {
            switch self {
            case .bugReport: return "ladybug"
            case .featureRequest: return "lightbulb"
            case .question: return "questionmark.circle"
            case .feedback: return "heart"
            case .accountBilling: return "creditcard"
            case .dataExport: return "square.and.arrow.up"
            case .other: return "ellipsis.circle"
            }
        }
    }
}
