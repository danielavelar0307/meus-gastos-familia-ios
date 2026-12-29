import Foundation
import LocalAuthentication
import UIKit

@MainActor
final class SecurityManager: ObservableObject {
    private enum Keys {
        static let biometricLockEnabled = "meusgastos.security.biometricLockEnabled"
        static let privacyBlurEnabled = "meusgastos.security.privacyBlurEnabled"
    }

    @Published var biometricLockEnabled: Bool {
        didSet {
            UserDefaults.standard.set(biometricLockEnabled, forKey: Keys.biometricLockEnabled)
            if !biometricLockEnabled {
                isUnlocked = true
            }
        }
    }

    @Published var privacyBlurEnabled: Bool {
        didSet {
            UserDefaults.standard.set(privacyBlurEnabled, forKey: Keys.privacyBlurEnabled)
        }
    }

    @Published var isUnlocked: Bool = true
    @Published var lastAuthError: String?

    init() {
        let lockEnabled = UserDefaults.standard.bool(forKey: Keys.biometricLockEnabled)
        let blurEnabled = UserDefaults.standard.object(forKey: Keys.privacyBlurEnabled) as? Bool ?? true
        self.biometricLockEnabled = lockEnabled
        self.privacyBlurEnabled = blurEnabled
        self.isUnlocked = !lockEnabled
    }

    var biometricLabel: String {
        let context = LAContext()
        var error: NSError?
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
        switch context.biometryType {
        case .faceID:
            return "Face ID"
        case .touchID:
            return "Touch ID"
        case .opticID:
            return "Optic ID"
        default:
            return "Senha do iPhone"
        }
    }

    var biometricSystemImage: String {
        let context = LAContext()
        var error: NSError?
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
        switch context.biometryType {
        case .faceID:
            return "faceid"
        case .touchID:
            return "touchid"
        default:
            return "lock.shield"
        }
    }

    func lockIfNeeded() {
        if biometricLockEnabled {
            isUnlocked = false
        }
    }

    func authenticate() {
        guard biometricLockEnabled else {
            isUnlocked = true
            return
        }

        let context = LAContext()
        context.localizedFallbackTitle = "Usar senha do iPhone"
        var authError: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &authError) else {
            lastAuthError = "Autenticação do dispositivo indisponível neste aparelho."
            isUnlocked = true
            return
        }

        let reason = "Desbloqueie para acessar os gastos da sua família."
        context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) { [weak self] success, error in
            Task { @MainActor in
                guard let self else { return }
                if success {
                    self.lastAuthError = nil
                    self.isUnlocked = true
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                } else {
                    self.lastAuthError = "Não foi possível confirmar sua identidade. Tente novamente."
                    UINotificationFeedbackGenerator().notificationOccurred(.warning)
                }
            }
        }
    }
}
