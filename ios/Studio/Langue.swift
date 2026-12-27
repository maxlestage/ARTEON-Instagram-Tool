import Foundation

/// Les trois langues de l'application : celle de l'appareil, le français sinon.
enum Langue: String, CaseIterable, Identifiable, Codable, Sendable {
    case francais = "fr"
    case anglais = "en"
    case espagnol = "es"

    var id: String { rawValue }

    var nom: String {
        switch self {
        case .francais: "Français"
        case .anglais: "English"
        case .espagnol: "Español"
        }
    }

    static let courante = choisir(Locale.preferredLanguages)

    static func choisir(_ preferees: [String]) -> Langue {
        preferees.lazy.compactMap { Langue(rawValue: String($0.prefix(2))) }.first ?? .francais
    }
}

/// Un texte de l'interface, dans les trois langues côte à côte.
func L(_ fr: String, _ en: String, _ es: String) -> String {
    switch Langue.courante {
    case .francais: fr
    case .anglais: en
    case .espagnol: es
    }
}
