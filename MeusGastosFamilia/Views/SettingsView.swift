import SwiftUI
import UIKit

struct SettingsView: View {
    @ObservedObject var security: SecurityManager
    @ObservedObject var webStore: WebViewStore
    let onOpenExpensesTab: () -> Void

    @State private var showingPrivacySafari = false
    @State private var feedbackMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Segurança e privacidade") {
                    Toggle(isOn: $security.biometricLockEnabled) {
                        Label("Bloquear app com \(security.biometricLabel)", systemImage: security.biometricSystemImage)
                    }
                    .tint(BrandTheme.primary)

                    Toggle(isOn: $security.privacyBlurEnabled) {
                        Label("Ocultar valores no alternador de apps", systemImage: "eye.slash")
                    }
                    .tint(BrandTheme.primary)
                }

                Section("Sincronização") {
                    Button {
                        webStore.reload()
                        onOpenExpensesTab()
                    } label: {
                        Label("Atualizar dados agora", systemImage: "arrow.clockwise")
                            .foregroundStyle(BrandTheme.primary)
                    }

                    Button {
                        Task {
                            await webStore.clearWebCache()
                            feedbackMessage = "Cache local atualizado com sucesso."
                        }
                    } label: {
                        Label("Limpar cache temporário", systemImage: "sparkles")
                            .foregroundStyle(BrandTheme.primary)
                    }
                }

                Section {
                    Button {
                        showingPrivacySafari = true
                    } label: {
                        Label("Política de Privacidade", systemImage: "hand.raised.fill")
                            .foregroundStyle(BrandTheme.primary)
                    }

                    Button {
                        onOpenExpensesTab()
                    } label: {
                        Label("Gerenciar ou excluir minha conta", systemImage: "person.crop.circle.badge.minus")
                            .foregroundStyle(.red)
                    }
                } header: {
                    Text("Conta e privacidade")
                } footer: {
                    Text("Você pode excluir sua conta e todos os seus dados permanentemente a qualquer momento em Ajustes da conta dentro da aba Gastos.")
                }

                Section("Suporte") {
                    Button {
                        let subject = "Suporte — Meus Gastos Família (iOS)".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                        if let url = URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Enviar e-mail ao suporte", systemImage: "envelope.fill")
                            .foregroundStyle(BrandTheme.primary)
                    }

                    Button {
                        UIPasteboard.general.string = AppConfig.supportEmail
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        feedbackMessage = "E-mail \(AppConfig.supportEmail) copiado."
                    } label: {
                        Label("Copiar e-mail: \(AppConfig.supportEmail)", systemImage: "doc.on.doc")
                            .foregroundStyle(BrandTheme.primary)
                    }
                }

                Section("Sobre") {
                    LabeledContent("Aplicativo", value: AppConfig.appDisplayName)
                    LabeledContent("Versão", value: AppConfig.appVersionString)
                    LabeledContent("Responsável", value: "Daniel Avelar")
                }

                if let feedbackMessage {
                    Section {
                        Text(feedbackMessage)
                            .font(.footnote)
                            .foregroundStyle(BrandTheme.primary)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(BrandTheme.background)
            .navigationTitle("Ajustes")
            .sheet(isPresented: $showingPrivacySafari) {
                SafariView(url: AppConfig.privacyPolicyURL)
                    .ignoresSafeArea()
            }
        }
    }
}
