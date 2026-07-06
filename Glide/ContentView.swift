import SwiftUI
import SwiftData

struct ContentView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @StateObject private var biometricLock = BiometricLock.shared

    var body: some View {
        Group {
            if !hasCompletedOnboarding {
                OnboardingView()
            } else if biometricLock.isLocked {
                LockScreenView()
            } else {
                TodayView()
            }
        }
    }
}

private struct LockScreenView: View {
    @StateObject private var biometricLock = BiometricLock.shared

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "lock.fill")
                .font(.system(size: 56))
                .foregroundStyle(Color.accentColor)
                .accessibilityHidden(true)

            VStack(spacing: 6) {
                Text("Glide is Locked")
                    .font(.title2.bold())
                Text("Authenticate to continue")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Button {
                Task {
                    _ = await biometricLock.unlock()
                }
            } label: {
                Label("Unlock", systemImage: "faceid")
                    .font(.headline)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        .onAppear {
            Task {
                _ = await biometricLock.unlock()
            }
        }
    }
}


