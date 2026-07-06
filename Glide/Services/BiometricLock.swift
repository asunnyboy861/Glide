import Foundation
import LocalAuthentication
import Combine

@MainActor
final class BiometricLock: ObservableObject {
    static let shared = BiometricLock()

    @Published var isEnabled: Bool {
        didSet { UserDefaults.standard.set(isEnabled, forKey: "biometricLockEnabled") }
    }
    @Published var isLocked: Bool = false

    private init() {
        self.isEnabled = UserDefaults.standard.bool(forKey: "biometricLockEnabled")
    }

    var canEvaluate: Bool {
        let context = LAContext()
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    var biometryType: LABiometryType {
        let context = LAContext()
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
        return context.biometryType
    }

    func lockIfEnabled() {
        if isEnabled {
            isLocked = true
        }
    }

    func unlock() async -> Bool {
        let context = LAContext()
        context.localizedFallbackTitle = "Enter Passcode"
        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: "Unlock Glide"
            )
            if success {
                isLocked = false
            }
            return success
        } catch {
            return false
        }
    }
}
