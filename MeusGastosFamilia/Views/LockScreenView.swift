import SwiftUI

struct LockScreenView: View {
    @ObservedObject var security: SecurityManager

    var body: some View {
        ZStack {
            BrandTheme.background.ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                Image("LaunchLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 84, height: 84)
                    .shadow(color: BrandTheme.primary.opacity(0.18), radius: 14, y: 6)

                VStack(spacing: 8) {
                    Text("Meus Gastos Família")
                        .font(.title2.bold())
                        .foregroundStyle(BrandTheme.primary)

                    Text("Seus lançamentos financeiros estão protegidos com \(security.biometricLabel).")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                if let error = security.lastAuthError {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                Button {
                    security.authenticate()
                } label: {
                    Label("Desbloquear com \(security.biometricLabel)", systemImage: security.biometricSystemImage)
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(BrandTheme.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .padding(.horizontal, 32)

                Spacer()
            }
        }
        .onAppear {
            security.authenticate()
        }
    }
}

struct PrivacyShieldOverlay: View {
    var body: some View {
        ZStack {
            BrandTheme.background.ignoresSafeArea()
            VStack(spacing: 14) {
                Image("LaunchLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 72, height: 72)
                Text("Meus Gastos Família")
                    .font(.headline)
                    .foregroundStyle(BrandTheme.primary)
            }
        }
    }
}
