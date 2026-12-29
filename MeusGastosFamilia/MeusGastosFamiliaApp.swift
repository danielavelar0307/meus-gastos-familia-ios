import SwiftUI

@main
struct MeusGastosFamiliaApp: App {
    @Environment(\.scenePhase) private var scenePhase

    @StateObject private var webStore = WebViewStore()
    @StateObject private var security = SecurityManager()
    @StateObject private var reminders = ReminderManager()
    @StateObject private var network = NetworkMonitor()

    @State private var showPrivacyShield = false

    var body: some Scene {
        WindowGroup {
            ZStack {
                MainTabView(
                    webStore: webStore,
                    security: security,
                    reminders: reminders,
                    network: network
                )

                if !security.isUnlocked {
                    LockScreenView(security: security)
                        .transition(.opacity)
                } else if showPrivacyShield && security.privacyBlurEnabled {
                    PrivacyShieldOverlay()
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.18), value: security.isUnlocked)
            .animation(.easeInOut(duration: 0.15), value: showPrivacyShield)
            .onChange(of: scenePhase) { newPhase in
                switch newPhase {
                case .active:
                    showPrivacyShield = false
                    if !security.isUnlocked {
                        security.authenticate()
                    }
                case .inactive:
                    if security.privacyBlurEnabled {
                        showPrivacyShield = true
                    }
                case .background:
                    if security.privacyBlurEnabled {
                        showPrivacyShield = true
                    }
                    security.lockIfNeeded()
                @unknown default:
                    break
                }
            }
        }
    }
}
