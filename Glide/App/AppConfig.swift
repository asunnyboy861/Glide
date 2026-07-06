import Foundation

enum AppConfig {
    static let bundleId = "com.zzoutuo.Glide"
    static let appName = "Glide"
    static let appGroup = "group.com.zzoutuo.Glide"
    static let cloudKitContainer = "iCloud.com.zzoutuo.Glide"
    static let iapProductId = "com.zzoutuo.Glide.pro"
    static let freeHabitLimit = 3
    static let momentumWeeks = 16
    static let momentumWindowDays = 28

    static let feedbackBackendURL = "https://feedback-board.iocompile67692.workers.dev"
    static let githubUser = "asunnyboy861"
    static let contactEmail = "iocompile67692@gmail.com"

    static var supportPageURL: URL {
        URL(string: "https://\(githubUser).github.io/Glide/support.html")!
    }
    static var privacyPageURL: URL {
        URL(string: "https://\(githubUser).github.io/Glide/privacy.html")!
    }
    static var termsPageURL: URL {
        URL(string: "https://\(githubUser).github.io/Glide/terms.html")!
    }

    static var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "Version \(version) (\(build))"
    }
}
