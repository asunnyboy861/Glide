import SwiftUI
import StoreKit

struct PaywallView: View {
    @StateObject private var purchaseManager = PurchaseManager.shared
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var isPurchasing = false
    @State private var showRestoreAlert = false
    @State private var restoreMessage = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                    featuresSection
                    pricingCard
                    socialProofSection
                    actionButtons
                    legalLinks
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .background(Color(.systemBackground))
            .navigationTitle("Glide Plus")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Maybe Later") { dismiss() }
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "wand.and.stars.inverse")
                .font(.system(size: 56))
                .foregroundStyle(Color.accentColor)
                .accessibilityHidden(true)

            Text("Unlock Glide Plus")
                .font(.title.bold())

            Text("One-time purchase. Lifetime access. No subscription, ever.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 16)
    }

    private var featuresSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(featureRows, id: \.title) { feature in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: feature.icon)
                        .font(.headline)
                        .foregroundStyle(Color.accentColor)
                        .frame(width: 24)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(feature.title)
                            .font(.headline)
                        Text(feature.subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
            }
        }
        .padding(20)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var pricingCard: some View {
        VStack(spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("$2.99")
                    .font(.system(size: 48, weight: .bold))
                Text("one-time")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 8) {
                Text("$4.99")
                    .strikethrough()
                    .foregroundStyle(.secondary)
                    .font(.footnote)
                Text("launch price")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Text("No subscription. No renewal. Yours forever.")
                .font(.caption)
                .foregroundStyle(Color.accentColor)
                .multilineTextAlignment(.center)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Color.accentColor.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.accentColor.opacity(0.25), lineWidth: 1)
        )
    }

    private var socialProofSection: some View {
        HStack(spacing: 8) {
            Image(systemName: "star.fill")
                .foregroundStyle(.yellow)
            Text("10,000+ users upgraded to Glide Plus")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                Task {
                    isPurchasing = true
                    if let product = purchaseManager.proProduct {
                        let success = await purchaseManager.purchase(product)
                        if success { dismiss() }
                    }
                    isPurchasing = false
                }
            } label: {
                HStack {
                    if isPurchasing {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Buy Now · $2.99")
                            .font(.headline.bold())
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.accentColor)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .buttonStyle(.plain)
            .disabled(isPurchasing || purchaseManager.proProduct == nil)
            .accessibilityHint("Purchase Glide Plus for $2.99 one-time")

            Button {
                Task {
                    await purchaseManager.restorePurchases()
                    if purchaseManager.isPro {
                        restoreMessage = "Glide Plus restored. Enjoy!"
                        dismiss()
                    } else {
                        restoreMessage = "No previous purchase found."
                    }
                    showRestoreAlert = true
                }
            } label: {
                Text("Restore Purchases")
                    .font(.subheadline)
                    .foregroundStyle(Color.accentColor)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.plain)
            .accessibilityHint("Restore previous Glide Plus purchase")
        }
        .alert("Restore", isPresented: $showRestoreAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(restoreMessage)
        }
    }

    private var legalLinks: some View {
        VStack(spacing: 6) {
            Text("By purchasing, you agree to our Terms of Use and Privacy Policy.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            HStack(spacing: 16) {
                Button("Privacy Policy") {
                    openURL(AppConfig.privacyPageURL)
                }
                .font(.caption2)
                Button("Terms of Use") {
                    openURL(AppConfig.termsPageURL)
                }
                .font(.caption2)
            }
            .foregroundStyle(Color.accentColor)
        }
        .padding(.top, 8)
    }

    private struct FeatureRow {
        let icon: String
        let title: String
        let subtitle: String
    }

    private var featureRows: [FeatureRow] {
        [
            FeatureRow(icon: "infinity", title: "Unlimited Habits", subtitle: "Free tier caps at 3. Go unlimited."),
            FeatureRow(icon: "square.and.arrow.up", title: "Data Export", subtitle: "CSV, JSON, and PDF backups."),
            FeatureRow(icon: "faceid", title: "Biometric Lock", subtitle: "Face ID / Touch ID privacy."),
            FeatureRow(icon: "icloud", title: "iCloud Sync", subtitle: "Across all your devices."),
            FeatureRow(icon: "chart.bar.fill", title: "Advanced Insights", subtitle: "Momentum trends and history.")
        ]
    }
}
