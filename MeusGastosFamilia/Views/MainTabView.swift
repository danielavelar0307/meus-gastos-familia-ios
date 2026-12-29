import SwiftUI

struct MainTabView: View {
    @ObservedObject var webStore: WebViewStore
    @ObservedObject var security: SecurityManager
    @ObservedObject var reminders: ReminderManager
    @ObservedObject var network: NetworkMonitor

    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            expenseWorkspaceTab
                .tabItem {
                    Label("Gastos", systemImage: "list.bullet.rectangle.portrait")
                }
                .tag(0)

            RemindersView(reminders: reminders)
                .tabItem {
                    Label("Lembretes", systemImage: "bell.badge")
                }
                .tag(1)

            SettingsView(
                security: security,
                webStore: webStore,
                onOpenExpensesTab: { selectedTab = 0 }
            )
            .tabItem {
                Label("Ajustes", systemImage: "gearshape")
            }
            .tag(2)
        }
        .tint(BrandTheme.primary)
        .sheet(item: Binding(
            get: { webStore.externalURLToPresent.map(IdentifiableURL.init) },
            set: { webStore.externalURLToPresent = $0?.url }
        )) { item in
            SafariView(url: item.url)
                .ignoresSafeArea()
        }
        .sheet(item: Binding(
            get: { webStore.shareFileURL.map(IdentifiableURL.init) },
            set: { webStore.shareFileURL = $0?.url }
        )) { item in
            ActivityShareSheet(items: [item.url])
        }
    }

    private var expenseWorkspaceTab: some View {
        ZStack(alignment: .top) {
            BrandTheme.background.ignoresSafeArea()

            WebContainerView(store: webStore)
                .ignoresSafeArea(edges: .bottom)

            if webStore.isLoading && webStore.estimatedProgress < 1.0 {
                ProgressView(value: webStore.estimatedProgress)
                    .progressViewStyle(.linear)
                    .tint(BrandTheme.primary)
                    .animation(.easeOut(duration: 0.2), value: webStore.estimatedProgress)
            }

            if !network.isConnected || webStore.loadError != nil {
                offlineOverlay
            }
        }
    }

    private var offlineOverlay: some View {
        ZStack {
            BrandTheme.background.ignoresSafeArea()
            VStack(spacing: 18) {
                Image(systemName: network.isConnected ? "exclamationmark.icloud" : "wifi.slash")
                    .font(.system(size: 44))
                    .foregroundStyle(BrandTheme.primary)

                Text(network.isConnected ? "Não foi possível conectar" : "Sem conexão com a internet")
                    .font(.title3.bold())
                    .foregroundStyle(BrandTheme.primary)

                Text(webStore.loadError ?? "Conecte-se ao Wi-Fi ou dados móveis para sincronizar os gastos da sua família.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                Button {
                    webStore.reload()
                } label: {
                    Label("Tentar novamente", systemImage: "arrow.clockwise")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 13)
                        .background(BrandTheme.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            .padding()
        }
    }
}

private struct IdentifiableURL: Identifiable {
    let url: URL
    var id: String { url.absoluteString }
}
