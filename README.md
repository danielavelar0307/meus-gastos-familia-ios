# Meus Gastos Família — Projeto Nativo iOS (App Store)

Aplicativo nativo iOS em **SwiftUI + UIKit** preparado para compilação com **Xcode 26 / iOS 26 SDK** e submissão ao **Apple App Store Connect**.

- **Bundle Identifier:** `com.meusgastosmensais`
- **Nome exibido:** `Meus Gastos`
- **Versão:** `1.0.0` (Build `1`)
- **Deployment Target:** `iOS 16.0` (iPhone)
- **Domínio conectado:** `https://www.meusgastosmensais.com.br/`

## Recursos nativos incluídos (Conformidade Apple App Review)

- **Diretriz 4.2 (Funcionalidade Mínima):** arquitetura SwiftUI em 3 abas nativas (`Gastos`, `Lembretes`, `Ajustes`), bloqueio biométrico nativo com **Face ID / Touch ID** (`LocalAuthentication`), ocultação de valores financeiros no alternador de aplicativos (`scenePhase`), **notificações locais iOS** (`UserNotifications`) para lembrete diário e fechamento mensal, tela offline nativa (`NWPathMonitor`), pull-to-refresh com retorno tátil (`UIImpactFeedbackGenerator`), abertura de links externos em `SFSafariViewController` e exportação nativa via Share Sheet (`UIActivityViewController`).
- **Diretriz 4.8 (Login Services):** no aplicativo iOS, o login usa exclusivamente o sistema próprio de e-mail e senha do aplicativo (ocultando o botão de terceiros do Google no iOS, preservando-o intacto na Web e no Android).
- **Diretriz 5.1.1(v) (Exclusão de conta no app):** `WKUIDelegate` implementa diálogos nativos `UIAlertController` (incluindo estilo destrutivo vermelho) para que o botão **“Excluir minha conta”** funcione integralmente no iOS.
- **Privacy Manifest (`PrivacyInfo.xcprivacy`):** incluído no bundle com `NSPrivacyTracking = false`, motivo `CA92.1` para `UserDefaults` e declaração dos dados coletados.
- **Export Compliance:** `ITSAppUsesNonExemptEncryption = false` no `Info.plist`.
- **AppIcon 1024×1024 RGB opaco:** renderizado sem canal alfa e sem cantos arredondados embutidos (evita erro `ITMS-90717`).

## Como gerar o `.ipa` assinado

1. **Com Mac (Xcode 26+):** abra `MeusGastosFamilia.xcodeproj`, selecione sua conta Apple Developer em **Signing & Capabilities**, escolha **Any iOS Device (arm64)** e execute **Product → Archive → Distribute App → App Store Connect**.
2. **Sem Mac (GitHub Actions `macos-26` — assinatura automática na nuvem, sem `.p12`):** suba esta pasta para um repositório privado no GitHub, cadastre apenas 4 segredos (`APPLE_TEAM_ID`, `ASC_API_KEY_ID`, `ASC_ISSUER_ID`, `ASC_API_PRIVATE_KEY_P8` com função **Admin**) e execute **Actions → Build iOS & Upload App Store Connect (Xcode 26) → Run workflow**.
3. **Sem Mac (Codemagic — alternativa pronta):** conecte o repositório privado no Codemagic usando o `codemagic.yaml` incluso e a mesma chave de API do App Store Connect, e inicie o build.
