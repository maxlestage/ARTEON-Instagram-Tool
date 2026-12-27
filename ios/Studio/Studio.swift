import SwiftUI

/// L'état de l'application : le catalogue, le tirage du moment et ce qui est déjà publié.
@MainActor
@Observable
final class Studio {
    private(set) var oeuvres: [Oeuvre] = []
    private(set) var tirage: [Oeuvre] = []
    private(set) var publications: [Publication] = []
    private(set) var chargement = false
    /// Le nombre de tirages : chaque nouveau relance les animations.
    private(set) var tour = 0

    var jeton: String {
        didSet { Trousseau.garder(jeton) }
    }

    init() {
        jeton = Trousseau.lire()
        if let fichier = Bundle.main.url(forResource: "oeuvres", withExtension: "json"),
           let donnees = try? Data(contentsOf: fichier),
           let catalogue = try? JSONDecoder().decode(Catalogue.self, from: donnees) {
            oeuvres = catalogue.oeuvres
            // Le premier mur est toujours le même ; le hasard commence au premier tirage.
            tirage = Array(oeuvres.prefix(7))
        }
    }

    private var dejaPubliees: Set<String> { Set(publications.flatMap { $0.oeuvres.map(\.id) }) }

    /// Le catalogue complet du site, et l'historique. Sans réseau, les œuvres embarquées restent.
    func charger() async {
        chargement = true
        defer { chargement = false }
        async let complet = try? Depot.lire(Catalogue.self, Depot.catalogue)
        async let passe = try? Depot.lire([Publication].self, Depot.historique)
        if let complet = await complet, complet.oeuvres.count > oeuvres.count { oeuvres = complet.oeuvres }
        if let passe = await passe { publications = passe }
    }

    func nouveauTirage() {
        tirage = tirer(7, parmi: oeuvres, sauf: dejaPubliees)
        tour += 1
    }

    func changer(_ rang: Int) {
        guard tirage.indices.contains(rang),
              let neuve = remplacer(rang, dans: tirage, parmi: oeuvres, sauf: dejaPubliees) else { return }
        tirage[rang] = neuve
    }
}

/// Le jeton GitHub, dans le trousseau de l'iPhone : chiffré, jamais dans une sauvegarde
/// ni sur un autre appareil.
enum Trousseau {
    private static let cle: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "com.maxlestage.arteon.studio",
        kSecAttrAccount as String: "github",
    ]

    static func lire() -> String {
        var resultat: CFTypeRef?
        let demande = cle.merging([kSecReturnData as String: true]) { $1 }
        guard SecItemCopyMatching(demande as CFDictionary, &resultat) == errSecSuccess,
              let donnees = resultat as? Data else { return "" }
        return String(decoding: donnees, as: UTF8.self)
    }

    static func garder(_ jeton: String) {
        SecItemDelete(cle as CFDictionary)
        guard !jeton.isEmpty else { return }
        SecItemAdd(cle.merging([
            kSecValueData as String: Data(jeton.utf8),
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
        ]) { $1 } as CFDictionary, nil)
    }
}
