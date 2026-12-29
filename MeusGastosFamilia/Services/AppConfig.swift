import SwiftUI

enum AppConfig {
    static let appDisplayName = "Meus Gastos Família"
    static let bundleIdentifier = "com.meusgastosmensais"
    static let appURL = URL(string: "https://www.meusgastosmensais.com.br/")!
    static let privacyPolicyURL = URL(string: "https://www.meusgastosmensais.com.br/privacidade")!
    static let supportEmail = "daniel.avelar0307@gmail.com"
    static let userAgentSuffix = "MeusGastosFamilia-iOS/1.0"

    static let allowedInternalHosts: Set<String> = [
        "www.meusgastosmensais.com.br",
        "meusgastosmensais.com.br"
    ]

    static var appVersionString: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}

enum BrandTheme {
    static let background = Color(red: 248/255, green: 245/255, blue: 239/255)      // #F8F5EF
    static let primary = Color(red: 15/255, green: 74/255, blue: 56/255)           // #0F4A38
    static let primarySoft = Color(red: 15/255, green: 74/255, blue: 56/255).opacity(0.10)
    static let accentLime = Color(red: 205/255, green: 235/255, blue: 110/255)     // #CDEB6E
    static let surface = Color.white
    static let primaryUIColor = UIColor(red: 15/255, green: 74/255, blue: 56/255, alpha: 1.0)
    static let backgroundUIColor = UIColor(red: 248/255, green: 245/255, blue: 239/255, alpha: 1.0)
}
