# Política de Privacidade — Meus Gastos Família

Última atualização: 29 de dezembro de 2026

Esta Política de Privacidade descreve como o aplicativo **Meus Gastos Família** (identificador `com.meusgastosmensais`, disponível para iOS na Apple App Store e para Android na Google Play Store) e o site **https://www.meusgastosmensais.com.br** coletam, utilizam, armazenam e protegem os dados dos usuários.

O serviço é desenvolvido e operado por **Daniel Avelar** (Controlador de Dados), em conformidade com a Lei Geral de Proteção de Dados Pessoais (LGPD — Lei nº 13.709/2018), com as Diretrizes de Privacidade da Apple App Store e com as políticas de segurança de dados da Google Play.

## 1. Valor do aplicativo e processamento de pagamento

O download do aplicativo **Meus Gastos Família** nas lojas oficiais (Apple App Store e Google Play Store) possui o valor de **R$ 49,90 em pagamento único**, sem cobranças mensais, sem anúncios e sem assinaturas recorrentes dentro do aplicativo.

Todo o pagamento é processado exclusivamente pela loja onde o usuário realiza a compra (Apple Inc. na App Store ou Google LLC na Google Play). O desenvolvedor não coleta, não visualiza e não armazena números de cartão de crédito, dados bancários, senhas financeiras ou informações de faturamento do usuário. Pedidos de recibo, estorno ou reembolso seguem as regras e o fluxo oficial da respectiva loja (por exemplo, `reportaproblem.apple.com` na Apple App Store).

## 2. Dados coletados

O aplicativo coleta apenas os dados estritamente necessários para autenticar o usuário, registrar gastos e sincronizar o controle financeiro entre os membros convidados de uma mesma família.

### Dados de conta e acesso

- Nome de exibição e endereço de e-mail fornecidos no cadastro ou login.
- Identificador técnico da conta, método de login, data de criação e data do último acesso.
- Credenciais de senha armazenadas exclusivamente em formato criptografado (hash forte com salt individual) quando o usuário cria conta com e-mail e senha.
- Cookies de sessão estritamente necessários para manter o usuário autenticado com segurança.

### Dados da família e permissões

- Nome da família criada e orçamento mensal definido pelo usuário.
- Perfis individuais cadastrados para identificar o responsável por cada gasto.
- Convites enviados (e-mail ou identificador informado, código de convite e status) e nível de permissão atribuído a cada membro (administrador, membro ou somente visualização).

### Registros financeiros inseridos pelo usuário

- Descrição do gasto, valor, data, categoria (padrão ou personalizada), forma de pagamento informada (Crédito, Débito, Dinheiro ou Pix) e observações opcionais.
- Dados de lançamentos que o próprio usuário optar por importar manualmente a partir de arquivos CSV, arquivos JSON, migração local ou textos colados pelo usuário.

O aplicativo **não** acessa contas bancárias, **não** lê mensagens automaticamente de aplicativos terceiros e **não** coleta dados financeiros sem ação manual do usuário.

### Recursos locais no dispositivo (iOS e Web)

- **Preferências locais (`UserDefaults` / `localStorage`):** usadas apenas no próprio aparelho para salvar configurações como bloqueio biométrico (Face ID / Touch ID), ocultação de valores no alternador de aplicativos e horários de lembretes locais.
- **Biometria (Face ID / Touch ID):** a autenticação biométrica no iOS é processada integralmente pelo sistema operacional da Apple; o aplicativo nunca recebe nem armazena dados biométricos.
- **Notificações locais:** os lembretes diários e mensais configurados no iPhone são agendados localmente no dispositivo.

## 3. Como os dados são utilizados

Os dados coletados são usados exclusivamente para:

- Criar, autenticar e proteger a conta do usuário.
- Registrar, categorizar, filtrar e exibir relatórios e gráficos individuais e familiares.
- Sincronizar os lançamentos entre dispositivos e entre os membros autorizados da mesma família.
- Permitir a importação e exportação manual de dados (CSV/JSON) pelo próprio usuário.
- Garantir a estabilidade, a segurança técnica e a prevenção contra acessos não autorizados.

O **Meus Gastos Família** não exibe anúncios de terceiros, não realiza rastreamento entre aplicativos ou sites (`NSPrivacyTracking = false`) e não vende nem aluga dados pessoais ou financeiros dos usuários.

## 4. Bases legais (LGPD)

O tratamento dos dados pessoais ocorre com fundamento na Lei nº 13.709/2018, principalmente:

- **Execução de contrato ou procedimentos preliminares (art. 7º, V):** para fornecer as funcionalidades de login, registro de gastos e compartilhamento familiar contratadas pelo usuário.
- **Cumprimento de obrigação legal ou regulatória (art. 7º, II):** quando exigido por lei ou autoridade competente.
- **Legítimo interesse (art. 7º, IX):** para manter a segurança, a integridade do banco de dados e a prevenção de fraudes ou abusos técnicos.

## 5. Compartilhamento de dados

Os dados dos usuários não são compartilhados com terceiros para fins comerciais ou publicitários. O compartilhamento ocorre apenas nos seguintes casos estritamente necessários:

- **Membros da mesma família:** os registros financeiros e perfis vinculados a uma família ficam visíveis aos usuários formalmente convidados e aceitos naquela família, respeitando o nível de permissão configurado.
- **Infraestrutura técnica:** provedores de hospedagem, autenticação e banco de dados em nuvem utilizados para manter o site e o aplicativo em funcionamento, sempre sob medidas de segurança e confidencialidade compatíveis com esta política.
- **Lojas oficiais de aplicativos:** exclusivamente para distribuição do aplicativo e processamento do pagamento único pela Apple App Store ou Google Play Store.
- **Requisição legal:** mediante ordem judicial ou obrigação legal aplicável.

## 6. Segurança e retenção dos dados

Toda a comunicação entre o aplicativo, o navegador e os servidores utiliza criptografia em trânsito via HTTPS/TLS. O acesso às famílias e aos lançamentos é protegido por autenticação de sessão e validação de permissões no servidor.

Os dados permanecem armazenados enquanto a conta do usuário estiver ativa ou enquanto forem necessários para a prestação do serviço. Quando o usuário exclui lançamentos, categorias, famílias ou a própria conta, os registros correspondentes são removidos do banco de dados ativo, ressalvados eventuais prazos legais obrigatórios ou backups técnicos temporários de segurança.

## 7. Exclusão de conta e de dados

O usuário pode excluir sua conta e seus dados a qualquer momento de duas formas:

1. **Diretamente dentro do aplicativo ou site:** após fazer login, acesse a seção de ajustes da conta e toque em **“Excluir minha conta”**. Após a confirmação, a conta, os perfis e os lançamentos associados são removidos permanentemente.
2. **Por solicitação via e-mail:** caso não consiga acessar sua conta, envie mensagem para **daniel.avelar0307@gmail.com** com o assunto `"Exclusão de conta — Meus Gastos Família"`, informando o e-mail cadastrado. A solicitação será atendida em até 15 dias corridos.

A exclusão da conta remove o perfil de autenticação e seus vínculos de acesso; solicitações de reembolso seguem o canal oficial da loja onde o aplicativo foi adquirido.

## 8. Direitos do titular de dados

Nos termos do art. 18 da LGPD, o titular pode solicitar a qualquer momento:

- Confirmação da existência de tratamento e acesso aos seus dados.
- Correção de dados incompletos, inexatos ou desatualizados.
- Anonimização, bloqueio ou eliminação de dados desnecessários ou excessivos.
- Portabilidade ou exportação dos seus registros financeiros.
- Eliminação dos dados pessoais tratados e revogação de consentimento, quando aplicável.
- Informações sobre com quais entidades os dados são compartilhados.

## 9. Privacidade de crianças e adolescentes

O **Meus Gastos Família** não é direcionado a crianças menores de 13 anos e não coleta intencionalmente dados pessoais desse público. Caso um responsável identifique que uma criança criou conta sem autorização, basta entrar em contato pelo e-mail abaixo para a remoção imediata dos dados.

## 10. Alterações nesta Política de Privacidade

Esta Política de Privacidade pode ser atualizada para refletir melhorias no aplicativo, mudanças técnicas ou exigências legais. A versão vigente estará sempre disponível na página oficial de privacidade com a data da última atualização no topo do documento.

## 11. Contato do controlador e suporte

Para dúvidas sobre esta Política de Privacidade, suporte técnico, exercício de direitos da LGPD ou solicitações de exclusão de conta e dados, entre em contato com:

- **Responsável / Desenvolvedor:** Daniel Avelar
- **Aplicativo:** Meus Gastos Família (`com.meusgastosmensais`)
- **Site:** https://www.meusgastosmensais.com.br
- **E-mail de contato e suporte:** daniel.avelar0307@gmail.com
