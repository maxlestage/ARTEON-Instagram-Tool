import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Où en est une publication lancée depuis l'application.
enum Etat: Equatable, Sendable {
    case attente
    case enCours
    case reussie
    case echouee(String)

    /// D'après l'état d'un run de GitHub Actions.
    init(status: String, conclusion: String?) {
        switch (status, conclusion) {
        case ("completed", "success"): self = .reussie
        case ("completed", let fin): self = .echouee(fin ?? "")
        case ("in_progress", _): self = .enCours
        default: self = .attente
        }
    }

    var finie: Bool {
        switch self {
        case .reussie, .echouee: true
        default: false
        }
    }
}

struct Run: Decodable, Identifiable, Hashable, Sendable {
    var id: Int
    var status: String
    var conclusion: String?
    var html_url: URL
    var created_at: String

    var etat: Etat { Etat(status: status, conclusion: conclusion) }
}

enum Erreur: Error, Equatable {
    case jetonRefuse
    case serveur(Int)
    case introuvable

    var message: String {
        switch self {
        case .jetonRefuse:
            L("GitHub refuse ce jeton. Il lui faut le droit « Actions : lecture et écriture » sur le dépôt.",
              "GitHub refuses this token. It needs the “Actions: read and write” permission on the repository.",
              "GitHub rechaza este token. Necesita el permiso «Actions: lectura y escritura» en el repositorio.")
        case .serveur(let code):
            L("GitHub a répondu \(code).", "GitHub answered \(code).", "GitHub respondió \(code).")
        case .introuvable:
            L("La publication n'apparaît pas encore sur GitHub.", "The publication does not show on GitHub yet.",
              "La publicación aún no aparece en GitHub.")
        }
    }
}

/// Comment publier les œuvres du tirage.
enum Format: String, CaseIterable, Identifiable, Sendable {
    case separees
    case carrousel

    var id: String { rawValue }
}

/// Le dépôt de l'outil : ses données publiques, et le lancement d'une publication.
enum Depot {
    static let nom = "maxlestage/ARTEON-Instagram-Tool"
    static let brut = "https://raw.githubusercontent.com/\(nom)"
    static let api = "https://api.github.com/repos/\(nom)"
    static let catalogue = URL(string: "https://maxlestage.github.io/ARTEON-Instagram-Tool/catalogue.json")!
    static let historique = URL(string: "\(brut)/publications/historique.json")!

    static func lire<T: Decodable>(_ type: T.Type, _ adresse: URL) async throws -> T {
        var demande = URLRequest(url: adresse)
        demande.cachePolicy = .reloadRevalidatingCacheData
        let (donnees, reponse) = try await URLSession.shared.data(for: demande)
        try verifier(reponse)
        return try JSONDecoder().decode(type, from: donnees)
    }

    static func demandePublication(_ oeuvres: [Oeuvre], format: Format, langues: [Langue], jeton: String) throws -> URLRequest {
        var demande = requete("/actions/workflows/publier.yml/dispatches", jeton: jeton)
        demande.httpMethod = "POST"
        demande.httpBody = try JSONSerialization.data(withJSONObject: [
            "ref": "master",
            "inputs": [
                "mode": "publier",
                "oeuvres": oeuvres.map(\.id).joined(separator: ","),
                "format": format.rawValue,
                "langues": langues.map(\.rawValue).joined(separator: ","),
            ],
        ] as [String: Any], options: .sortedKeys)
        return demande
    }

    /// Lance la publication, puis donne le run que GitHub vient de créer.
    static func publier(_ oeuvres: [Oeuvre], format: Format, langues: [Langue], jeton: String) async throws -> Run {
        let avant = try await runs(jeton: jeton).map(\.id)
        let (_, reponse) = try await URLSession.shared.data(
            for: demandePublication(oeuvres, format: format, langues: langues, jeton: jeton))
        try verifier(reponse)
        for _ in 0..<15 {
            try await Task.sleep(for: .seconds(2))
            if let run = try await runs(jeton: jeton).first(where: { !avant.contains($0.id) }) { return run }
        }
        throw Erreur.introuvable
    }

    static func run(_ id: Int, jeton: String) async throws -> Run {
        let (donnees, reponse) = try await URLSession.shared.data(for: requete("/actions/runs/\(id)", jeton: jeton))
        try verifier(reponse)
        return try JSONDecoder().decode(Run.self, from: donnees)
    }

    private struct Runs: Decodable { var workflow_runs: [Run] }

    private static func runs(jeton: String) async throws -> [Run] {
        let (donnees, reponse) = try await URLSession.shared.data(
            for: requete("/actions/workflows/publier.yml/runs?event=workflow_dispatch&per_page=10", jeton: jeton))
        try verifier(reponse)
        return try JSONDecoder().decode(Runs.self, from: donnees).workflow_runs
    }

    private static func requete(_ chemin: String, jeton: String) -> URLRequest {
        var demande = URLRequest(url: URL(string: api + chemin)!)
        demande.cachePolicy = .reloadIgnoringLocalCacheData
        demande.setValue("Bearer \(jeton)", forHTTPHeaderField: "Authorization")
        demande.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        demande.setValue("2022-11-28", forHTTPHeaderField: "X-GitHub-Api-Version")
        return demande
    }

    private static func verifier(_ reponse: URLResponse) throws {
        guard let code = (reponse as? HTTPURLResponse)?.statusCode, !(200..<300).contains(code) else { return }
        throw [401, 403, 404].contains(code) && reponse.url?.host == "api.github.com" ? Erreur.jetonRefuse : Erreur.serveur(code)
    }
}
