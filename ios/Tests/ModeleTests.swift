import Foundation
import Testing
@testable import Studio

private func oeuvre(_ n: Int, artiste: String? = nil) -> Oeuvre {
    func texte(_ langue: String) -> Texte {
        Texte(titre: "\(langue) \(n)", artiste: artiste ?? "Artiste \(n)", annee: "1900", description: "Une description.",
              note: "Une note.", technique: "Huile", collection: "Musée", mouvement: "Essai")
    }
    return Oeuvre(id: "essai/\(n)", image: "public/tableaux/essai/\(n).jpg", couleur: "#2f7d6d", credit: "", licence: "",
                  source: "", fr: texte("fr"), en: texte("en"), es: texte("es"))
}

@Suite("Le tirage")
struct TirageTests {
    @Test("sept œuvres d'artistes différents, jamais déjà publiées")
    func sept() {
        let toutes = (0..<20).map { oeuvre($0, artiste: "Artiste \($0 % 10)") }
        for _ in 0..<200 {
            let choix = tirer(7, parmi: toutes, sauf: ["essai/3"])
            #expect(choix.count == 7)
            #expect(Set(choix.map(\.fr.artiste)).count == 7)
            #expect(!choix.contains { $0.id == "essai/3" })
        }
    }

    @Test("quand il en reste trop peu, toutes reviennent")
    func reviennent() {
        let toutes = (0..<9).map { oeuvre($0) }
        let choix = tirer(7, parmi: toutes, sauf: Set((0..<6).map { "essai/\($0)" }))
        #expect(Set(choix.map(\.id)).count == 7)
    }

    @Test("un remplacement n'est ni déjà tiré, ni du même artiste")
    func remplacement() throws {
        let toutes = (0..<9).map { oeuvre($0) } + [oeuvre(10, artiste: "Artiste 1")]
        let tirage = Array(toutes.prefix(7))
        for _ in 0..<100 {
            let neuve = try #require(remplacer(0, dans: tirage, parmi: toutes))
            #expect(["essai/7", "essai/8"].contains(neuve.id))
        }
    }
}

@Suite("Les données")
struct DonneesTests {
    @Test("les œuvres embarquées se lisent, dans les trois langues")
    func embarquees() throws {
        let fichier = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appending(path: "Studio/Ressources/oeuvres.json")
        let catalogue = try JSONDecoder().decode(Catalogue.self, from: Data(contentsOf: fichier))
        #expect(catalogue.oeuvres.count >= 30)
        for oeuvre in catalogue.oeuvres {
            for langue in Langue.allCases {
                #expect(!oeuvre.texte(langue).titre.isEmpty && !oeuvre.texte(langue).description.isEmpty)
            }
            #expect(oeuvre.adresseImage != nil)
        }
    }

    @Test("la langue de l'appareil, le français sinon")
    func langue() {
        #expect(Langue.choisir(["es-MX", "en-US"]) == .espagnol)
        #expect(Langue.choisir(["ja-JP", "en-GB"]) == .anglais)
        #expect(Langue.choisir(["ja-JP"]) == .francais)
    }

    @Test("la date d'une publication")
    func date() throws {
        let publication = Publication(date: "2026-12-27-183000", format: "separees", oeuvres: [])
        #expect(try #require(publication.jour).timeIntervalSince1970 == 1_798_396_200)
    }
}

@Suite("La publication")
struct PublicationTests {
    @Test("la demande nomme les œuvres, le format et les langues")
    func demande() throws {
        let demande = try Depot.demandePublication([oeuvre(1), oeuvre(2)], format: .carrousel, langues: [.francais, .espagnol], jeton: "j")
        let donnees = try #require(demande.httpBody)
        let corps = try #require(try JSONSerialization.jsonObject(with: donnees) as? [String: Any])
        let entrees = try #require(corps["inputs"] as? [String: String])
        #expect(corps["ref"] as? String == "master")
        #expect(entrees == ["mode": "publier", "oeuvres": "essai/1,essai/2", "format": "carrousel", "langues": "fr,es"])
        #expect(demande.value(forHTTPHeaderField: "Authorization") == "Bearer j")
        #expect(demande.url?.path().hasSuffix("/actions/workflows/publier.yml/dispatches") == true)
    }

    @Test("l'état d'un run")
    func etats() {
        #expect(Etat(status: "queued", conclusion: nil) == .attente)
        #expect(Etat(status: "in_progress", conclusion: nil) == .enCours)
        #expect(Etat(status: "completed", conclusion: "success") == .reussie)
        #expect(Etat(status: "completed", conclusion: "failure") == .echouee("failure"))
    }
}
