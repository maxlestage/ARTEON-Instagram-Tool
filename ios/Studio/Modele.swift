import Foundation

/// Les textes d'une œuvre dans une langue.
struct Texte: Codable, Hashable, Sendable {
    var titre: String
    var artiste: String
    var annee: String
    var description: String
    var note: String
    var technique: String
    var collection: String
    var mouvement: String
}

/// Une œuvre d'ARTEON, comme l'outil l'écrit dans catalogue.json.
struct Oeuvre: Codable, Hashable, Identifiable, Sendable {
    var id: String
    var image: String
    var couleur: String
    var credit: String
    var licence: String
    var source: String
    var fr: Texte
    var en: Texte
    var es: Texte

    func texte(_ langue: Langue) -> Texte {
        switch langue {
        case .francais: fr
        case .anglais: en
        case .espagnol: es
        }
    }

    var adresseImage: URL? { URL(string: "https://raw.githubusercontent.com/maxlestage/ARTEON/master/\(image)") }
}

struct Catalogue: Codable, Sendable {
    var version: Int
    var oeuvres: [Oeuvre]
}

/// Ce que l'outil a déjà publié (historique.json, branche « publications »).
struct Publication: Codable, Identifiable, Hashable, Sendable {
    struct Fiche: Codable, Identifiable, Hashable, Sendable {
        var id: String
        var titre: String
        var artiste: String
        var image: String
        var lien: String

        var adresseImage: URL? { URL(string: "\(Depot.brut)/publications/\(image)") }
    }

    var date: String
    var format: String
    var oeuvres: [Fiche]

    var id: String { date }

    /// « 2026-12-27-183000 » : le jour et l'heure (UTC) du tirage.
    var jour: Date? {
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_US_POSIX")
        format.timeZone = TimeZone(identifier: "UTC")
        format.dateFormat = "yyyy-MM-dd-HHmmss"
        return format.date(from: date)
    }
}

/// Tire `nombre` œuvres au sort, chacune d'un artiste différent, sans celles déjà publiées
/// tant qu'il en reste assez : la même règle que l'outil.
func tirer(_ nombre: Int, parmi oeuvres: [Oeuvre], sauf deja: Set<String> = []) -> [Oeuvre] {
    func varier(_ melangees: [Oeuvre]) -> [Oeuvre] {
        var artistes = Set<String>()
        let varies = melangees.filter { artistes.insert($0.fr.artiste).inserted }.prefix(nombre)
        let ids = Set(varies.map(\.id))
        return Array(varies) + melangees.filter { !ids.contains($0.id) }.prefix(nombre - varies.count)
    }
    let choix = varier(oeuvres.filter { !deja.contains($0.id) }.shuffled())
    guard choix.count < nombre else { return choix }
    let ids = Set(choix.map(\.id))
    return choix + oeuvres.filter { !ids.contains($0.id) }.shuffled().prefix(nombre - choix.count)
}

/// Une œuvre pour remplacer celle du rang donné : ni déjà tirée, ni du même artiste que les autres.
func remplacer(_ rang: Int, dans tirage: [Oeuvre], parmi oeuvres: [Oeuvre], sauf deja: Set<String> = []) -> Oeuvre? {
    let ids = Set(tirage.map(\.id))
    let artistes = Set(tirage.enumerated().filter { $0.offset != rang }.map(\.element.fr.artiste))
    let libres = oeuvres.filter { !ids.contains($0.id) }
    return libres.filter { !deja.contains($0.id) && !artistes.contains($0.fr.artiste) }.randomElement()
        ?? libres.randomElement()
}
