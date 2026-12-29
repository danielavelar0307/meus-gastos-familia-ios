# Guia Completo de Publicação na Apple App Store — Meus Gastos Família

Este guia reúne todas as etapas, metadados prontos para copiar e colar e verificações obrigatórias exigidas pela Apple em 2026 para aprovar o aplicativo **Meus Gastos Família** (`com.meusgastosmensais`) na primeira submissão.

---

## 1. Por que o arquivo entregue é um projeto Xcode pronto (e não um `.ipa` compilado em Linux)

Diferente do Android (`.aab`), a Apple **exige obrigatoriamente** que todo arquivo `.ipa` enviado ao App Store Connect seja:

1. Compilado em **macOS com Xcode 26 ou superior e iOS 26 SDK** (regra vigente desde 28 de abril de 2026).
2. Assinado criptograficamente com o **certificado Apple Distribution** e o **Provisioning Profile** vinculados à sua conta ativa do **Apple Developer Program** (US$ 99/ano).

Por isso, entregamos o **projeto nativo Xcode completo e validado** (`meus-gastos-familia-ios-appstore.zip`) com **três caminhos prontos** para gerar o `.ipa` assinado (inclusive **sem precisar ter um Mac**).

---

## 2. Checklist de conformidade Apple já resolvido no pacote

| Exigência da Apple | Regra oficial | Como está atendida no pacote |
|---|---|---|
| **SDK obrigatório 2026** | Xcode 26 + iOS 26 SDK | Projeto configurado para Xcode 26 (`LastUpgradeCheck = 2600`), Deployment Target `iOS 16.0` (exigência mínima: iOS 13+), workflow em `macos-26`. |
| **Funcionalidade Mínima (não ser mero WebView)** | Guideline 4.2 | App SwiftUI nativo com 3 abas (`Gastos`, `Lembretes`, `Ajustes`), bloqueio biométrico **Face ID / Touch ID**, escudo de privacidade no alternador de apps, **notificações locais iOS**, tela offline nativa (`NWPathMonitor`), pull-to-refresh tátil, `SFSafariViewController` e Share Sheet nativo para CSV/JSON. |
| **Serviços de Login (Sign in with Apple)** | Guideline 4.8 | No iOS, o app oculta o botão de login Google e autentica exclusivamente com o sistema próprio de **e-mail e senha** (isento da obrigatoriedade de Sign in with Apple pela própria regra 4.8). Web e Android continuam inalterados. |
| **Exclusão de conta dentro do app** | Guideline 5.1.1(v) | O site já possui `Excluir minha conta` e o app iOS implementa `WKUIDelegate` nativo (`UIAlertController` destrutivo), garantindo que a confirmação funcione perfeitamente no iPhone. |
| **Privacy Manifest obrigatório** | Required Reason APIs | `PrivacyInfo.xcprivacy` incluído no bundle com `NSPrivacyTracking = false`, motivo `CA92.1` para `UserDefaults` e declaração dos dados coletados. |
| **Criptografia / Export Compliance** | `ITSAppUsesNonExemptEncryption` | Configurado como `false` no `Info.plist` (dispensa preenchimento manual a cada build). |
| **Ícone 1024×1024 sem transparência** | ITMS-90717 | `AppIcon-1024.png` gerado a partir do vetor oficial em `1024×1024` modo **RGB opaco** (sem canal alfa e sem cantos arredondados embutidos). |
| **Purpose Strings claras** | Guideline 5.1.1(ii) | `NSFaceIDUsageDescription` preenchida em português claro e objetivo no `Info.plist`. |
| **HTTPS estrito (ATS)** | App Transport Security | `NSAllowsArbitraryLoads = false`, tráfego exclusivo via HTTPS em `www.meusgastosmensais.com.br`. |
| **Sem referências a Android / Google Play** | Guideline 2.3.10 | Zero menções a Android ou Google Play no código iOS e nos metadados abaixo. |

---

## 3. Dois ajustes obrigatórios no site ANTES de enviar para revisão da Apple

Antes de clicar em **Enviar para revisão** no App Store Connect, recomendamos publicar estes dois ajustes em `https://www.meusgastosmensais.com.br` (já entregues prontos nesta tarefa):

1. **Atualizar `/privacidade` com o arquivo `politica-de-privacidade-multiplataforma.md`:** a página atual em `https://www.meusgastosmensais.com.br/privacidade` cita exclusivamente Android e Google Play, o que pode gerar rejeição pela **Diretriz 2.3.10** da Apple. A nova versão cobre Apple App Store, Google Play e Web com total segurança.
2. **Publicar a página `/suporte` com o arquivo `pagina-suporte.md`:** o App Store Connect exige uma **URL de suporte** pública e funcional (`https://www.meusgastosmensais.com.br/suporte`).

*(Se você confirmar no chat, posso solicitar a atualização e publicação dessas duas páginas no seu site automaticamente, sem tocar no app antigo nem nos dados já cadastrados.)*

---

## 4. Pré-requisitos na sua conta Apple

1. **Apple Developer Program ativo:** inscreva-se em [developer.apple.com/programs](https://developer.apple.com/programs/) (US$ 99/ano).
2. **Contrato de Apps Pagos (Paid Apps Agreement):** como o app custará **R$ 49,90 (pagamento único)**, acesse [App Store Connect](https://appstoreconnect.apple.com) → **Negócios (Business)** → assine o **Contrato de Apps Pagos** e cadastre conta bancária e formulários fiscais (W-8BEN).
3. **Registrar Bundle ID:** em [developer.apple.com/account/resources/identifiers](https://developer.apple.com/account/resources/identifiers/list), crie o App ID explícito:
   - **Description:** `Meus Gastos Familia`
   - **Bundle ID (Explicit):** `com.meusgastosmensais`
4. **Criar o app no App Store Connect:** em **Apps → (+) Novo app**:
   - **Plataforma:** iOS
   - **Nome:** `Meus Gastos Família`
   - **Idioma principal:** Português (Brasil)
   - **ID do pacote:** `com.meusgastosmensais`
   - **SKU:** `meusgastosfamilia-ios-001`

---

## 5. Como gerar o arquivo `.ipa` assinado e enviar à Apple

Escolha a opção mais prática para você:

### Opção A — Você tem um Mac (mais direto, ~5 minutos)
1. Instale o **Xcode 26** (ou superior) pela Mac App Store.
2. Descompacte `meus-gastos-familia-ios-appstore.zip` e abra **`MeusGastosFamilia.xcodeproj`**.
3. Clique no projeto `MeusGastosFamilia` → target `MeusGastosFamilia` → aba **Signing & Capabilities**.
4. Marque **Automatically manage signing** e selecione seu **Team** (sua conta Apple Developer).
5. No topo do Xcode, selecione o destino **Any iOS Device (arm64)**.
6. No menu superior, clique em **Product → Archive**.
7. Quando abrir a janela **Organizer**, clique em **Distribute App → App Store Connect → Upload** (ou **Export** para salvar o arquivo `.ipa` no computador).

### Opção B — Você NÃO tem um Mac (Codemagic na nuvem — recomendado, plano gratuito de 500 min/mês)
1. Crie um repositório **privado** no GitHub e suba os arquivos da pasta `MeusGastosFamilia/` (que já contém `codemagic.yaml`).
2. No App Store Connect, acesse **Usuários e acesso → Integrações → API do App Store Connect → (+)**, crie uma chave com função **Gerente de apps (App Manager)** e baixe o arquivo `.p8` (anote o **Key ID** e o **Issuer ID**).
3. Crie uma conta em [codemagic.io](https://codemagic.io), conecte o repositório GitHub e cadastre essa chave em **Teams → Integrations → Developer Portal** com o nome **`AppStoreConnectKey`**.
4. Clique em **Start new build** no workflow `ios-app-store`: o Codemagic usa um Mac na nuvem com Xcode 26, cuida da assinatura automaticamente, gera o **`.ipa`** para download e já envia o build direto ao **TestFlight / App Store Connect**.

### Opção C — Você NÃO tem um Mac (GitHub Actions em `macos-26`)
1. Suba o conteúdo da pasta `MeusGastosFamilia/` (incluindo `.github/workflows/ios-appstore.yml`) para um repositório privado no GitHub.
2. Cadastre em **Settings → Secrets and variables → Actions** os seguintes secrets:
   - `APPLE_DIST_CERT_BASE64`: certificado Apple Distribution `.p12` em Base64
   - `APPLE_DIST_CERT_PASSWORD`: senha do arquivo `.p12`
   - `APPLE_PROVISION_PROFILE_BASE64`: perfil de provisionamento App Store (`.mobileprovision`) em Base64
   - `APP_STORE_CONNECT_API_KEY_ID`: Key ID da chave API `.p8`
   - `APP_STORE_CONNECT_ISSUER_ID`: Issuer ID do App Store Connect
   - `APP_STORE_CONNECT_PRIVATE_KEY_BASE64`: conteúdo do arquivo `.p8` em Base64
3. Execute **Actions → Build iOS IPA & Upload App Store Connect → Run workflow**. O `.ipa` assinado ficará disponível para download nos artefatos e será validado e enviado ao App Store Connect.

---

## 6. Metadados prontos para copiar e colar no App Store Connect

> **Atenção às regras 2.3.7 e 2.3.10:** não coloque preço no nome/subtítulo/capturas e não cite Android ou Google Play em nenhum campo.

- **Nome (máx. 30 caracteres):**
  `Meus Gastos Família` *(19 caracteres)*
- **Subtítulo (máx. 30 caracteres):**
  `Controle financeiro familiar` *(28 caracteres)*
- **Categoria principal:** `Finanças` (Finance)
- **Categoria secundária (opcional):** `Produtividade` (Productivity)
- **Texto promocional (máx. 170 caracteres):**
  `Organize seus gastos diários e o orçamento da casa em segundos, com visão individual, total familiar, lembretes no iPhone e proteção com Face ID.`
- **Palavras-chave (máx. 100 caracteres, separadas por vírgula sem espaço extra):**
  `gastos,financas,orcamento,familia,despesas,controle financeiro,dinheiro,mensal,contas,pix` *(89 caracteres)*
- **URL da Política de Privacidade:**
  `https://www.meusgastosmensais.com.br/privacidade`
- **URL de Suporte:**
  `https://www.meusgastosmensais.com.br/suporte` *(após publicar; alternativa provisória não recomendada)*
- **Copyright:**
  `© 2026 Daniel Avelar`

### Descrição completa (pronta para colar)

```text
O Meus Gastos Família ajuda você e sua casa a acompanharem o dinheiro do dia a dia com clareza, simplicidade e tranquilidade — sem planilhas complexas, sem anúncios e sem mensalidades.

PRINCIPAIS RECURSOS

• Registro rápido de despesas: lance valor, categoria, forma de pagamento (Crédito, Débito, Dinheiro ou Pix), data e responsável em poucos segundos.
• Visão individual e total familiar: acompanhe quanto cada pessoa gastou e veja o consolidado da família inteira em tempo real.
• Perfis e convites seguros: convide membros da família com permissões de Administrador, Membro ou Somente visualização.
• Orçamento mensal e gráficos claros: compare gastos por dia, por categoria e acompanhe quanto ainda resta no orçamento do mês.
• Proteção no iPhone: ative o bloqueio biométrico com Face ID ou Touch ID e oculte valores no alternador de aplicativos.
• Lembretes nativos: configure alertas diários para não esquecer lançamentos e um aviso mensal para revisar o fechamento do orçamento.
• Importação e exportação: importe anotações ou arquivos CSV/JSON e compartilhe backups facilmente pelo menu nativo do iOS.
• Controle total dos seus dados: exclua lançamentos, famílias ou sua conta permanentemente quando desejar, direto no aplicativo.

Ideal para quem busca uma rotina financeira mais leve — seja no controle individual ou compartilhado com toda a família.
```

---

## 7. Preço, Privacidade, Classificação Etária e Revisão (App Store Connect)

### Preço e disponibilidade
- Acesse **Monetização → Preços e disponibilidade** → selecione **R$ 49,90 (BRL)** (faixa de preço de pagamento único da App Store; ajuste o país base para **Brasil**).
- Disponibilidade: **Brasil** (ou todos os territórios desejados).

### Privacidade do app (Etiqueta de Privacidade — idêntica ao `PrivacyInfo.xcprivacy`)
Responda **Sim, coletamos dados deste app** e marque apenas estes **3 tipos**:
1. **Informações de contato → Nome:** vinculado à identidade do usuário, **não** usado para rastreamento, finalidade: **Funcionalidade do app**.
2. **Informações de contato → Endereço de e-mail:** vinculado à identidade do usuário, **não** usado para rastreamento, finalidade: **Funcionalidade do app**.
3. **Financeiro → Outras informações financeiras** *(gastos lançados manualmente)*: vinculado à identidade do usuário, **não** usado para rastreamento, finalidade: **Funcionalidade do app**.

### Classificação indicativa (Age Rating — questionário atualizado 2026)
- Responda **Nenhum / Não** para todos os itens sensíveis (violência, conteúdo adulto, apostas, drogas, conteúdo médico/saúde, compras/loot boxes, acesso irrestrito à web).
- Resultado esperado: **4+**.

### Capturas de tela obrigatórias (especificação oficial Apple 2026)
Como o projeto está configurado para **iPhone (`TARGETED_DEVICE_FAMILY = 1`)**, você **NÃO** precisa enviar capturas de iPad — basta um conjunto de 3 a 6 telas reais do app em uso (não apenas a tela de login, conforme Diretriz 2.3.3), sem transparência (PNG RGB ou JPEG):
- **iPhone (Dynamic Island — tela média, obrigatório):** `1206 × 2622 px` ou `1179 × 2556 px` (retrato)
- **iPhone (Dynamic Island — tela grande, recomendado):** `1320 × 2868 px` ou `1290 × 2796 px` (retrato)

Dica de telas para capturar no Simulador do Xcode ou no seu iPhone:
1. Resumo mensal familiar com orçamento e gráfico por categoria (dados fictícios — nunca use dados reais de terceiros, Diretriz 2.3.9).
2. Tela de lançamento rápido de despesa (Crédito/Débito/Dinheiro/Pix + perfil do responsável).
3. Filtro de visão individual vs. família inteira.
4. Aba nativa **Lembretes** (alerta diário + fechamento mensal).
5. Aba nativa **Ajustes** mostrando **Face ID** e controles de privacidade.

### Informações de Revisão do App (App Review Information — OBRIGATÓRIO!)
Como o app exige login, crie uma conta de demonstração (por exemplo, `revisor.apple@meusgastosmensais.com.br` com senha forte, já populada com uma família e alguns gastos fictícios de exemplo) e preencha:

- **Login obrigatório:** Sim (informe e-mail e senha da conta de teste criada).
- **Observações para revisão (copie e cole em inglês/português):**

```text
Thank you for reviewing Meus Gastos Família.

Demo Account:
- Please sign in using the Email & Password credentials provided in the Sign-In Information section above.
- The demo account is pre-populated with sample family profiles and monthly expenses so you can immediately test individual vs. family totals, category charts, filters, and expense creation.

Native iOS Features:
1. "Lembretes" tab: Native iOS local notifications (UNUserNotificationCenter) for daily expense reminders and monthly budget closing alerts, including a 5-second test notification button.
2. "Ajustes" tab: Native Face ID / Touch ID app lock (LocalAuthentication) and App Switcher privacy shield to hide financial figures when switching apps.
3. Native Share Sheet (UIActivityViewController) for CSV/JSON expense exports, native pull-to-refresh with haptics, and native offline detection (NWPathMonitor).
4. In-App Account Deletion (Guideline 5.1.1(v)): Available inside the "Gastos" tab under account settings ("Excluir minha conta") with native confirmation dialog. Please feel free to test account creation and deletion with a separate test email.
```

---

## 8. Atualizações futuras após publicado

Assim como no Android, melhorias nas telas de gastos, gráficos, categorias, famílias e banco de dados publicadas em `https://www.meusgastosmensais.com.br` aparecem **automaticamente** no aplicativo iOS. Você só precisará gerar uma nova versão (`.ipa` com `CURRENT_PROJECT_VERSION` incrementado para `2`, `3`...) se alterar o ícone, o nome do app, recursos nativos Swift ou quando a Apple exigir novo SDK (previsto para abril de 2027 com iOS 27 SDK).
