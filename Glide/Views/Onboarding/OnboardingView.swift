import SwiftUI

struct OnboardingPage {
    let icon: String
    let title: String
    let subtitle: String
    let body: String
    let color: Color
}

struct OnboardingView: View {
    @State private var currentPage = 0
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "leaf.fill",
            title: "Welcome to Glide",
            subtitle: "Build habits without the streak trap",
            body: "Glide replaces the punishment of broken streaks with gentle momentum. Miss a day? Your score fades — and bounces back the moment you return.",
            color: .accentColor
        ),
        OnboardingPage(
            icon: "drop.fill",
            title: "One Tap to Check In",
            subtitle: "Friction-free habit tracking",
            body: "Tap any habit to mark it done. Long press to set a 0–5 intensity — partial credit counts. Every check-in nudges your momentum forward.",
            color: .blue
        ),
        OnboardingPage(
            icon: "chart.bar.fill",
            title: "Momentum Over Perfection",
            subtitle: "See 16 weeks at a glance",
            body: "Your 28-day weighted momentum score rewards consistency and forgives slip-ups. The grid shows your history with honest, beautiful clarity.",
            color: .purple
        ),
        OnboardingPage(
            icon: "hand.thumbsup.fill",
            title: "Today is a Fresh Start",
            subtitle: "Backfill yesterday, then move on",
            body: "Glide invites you to backfill any missed habit when you return — no shame, no streaks lost. Just one kind, forward-moving motion.",
            color: .orange
        )
    ]

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                    OnboardingPageView(page: page)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            .background(Color(.systemBackground))

            VStack(spacing: 12) {
                Button {
                    if currentPage < pages.count - 1 {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentPage += 1
                        }
                        HapticManager.shared.light()
                    } else {
                        hasCompletedOnboarding = true
                        HapticManager.shared.success()
                    }
                } label: {
                    Text(currentPage == pages.count - 1 ? "Get Started" : "Continue")
                        .font(.headline.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)

                if currentPage < pages.count - 1 {
                    Button {
                        hasCompletedOnboarding = true
                    } label: {
                        Text("Skip")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
            .padding(.top, 8)
        }
    }
}

private struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: page.icon)
                .font(.system(size: 72))
                .foregroundStyle(page.color)
                .accessibilityHidden(true)

            VStack(spacing: 8) {
                Text(page.title)
                    .font(.title.bold())
                Text(page.subtitle)
                    .font(.headline)
                    .foregroundStyle(page.color)
            }
            .multilineTextAlignment(.center)

            Text(page.body)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24)

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 20)
    }
}
