import SwiftUI

@main
struct StudioApp: App {
    @State private var studio = Studio()

    var body: some Scene {
        WindowGroup {
            Accueil()
                .environment(studio)
                .tint(.soleil)
                .preferredColorScheme(.dark)
                .task { await studio.charger() }
        }
    }
}

enum Onglet: String, Hashable {
    case tirage, historique, reglages
}

struct Accueil: View {
    @State private var onglet = Reglage.onglet

    var body: some View {
        TabView(selection: $onglet) {
            Tab(L("Tirage", "Draw", "Sorteo"), systemImage: "dice.fill", value: Onglet.tirage) {
                TirageView()
            }
            Tab(L("Publiées", "Published", "Publicadas"), systemImage: "photo.stack.fill", value: Onglet.historique) {
                HistoriqueView()
            }
            Tab(L("Réglages", "Settings", "Ajustes"), systemImage: "gearshape.fill", value: Onglet.reglages) {
                ReglagesView()
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
        .sensoryFeedback(.selection, trigger: onglet)
    }
}

/// Ce que les captures d'écran demandent au lancement : -onglet historique, -ouvrir oeuvre.
enum Reglage {
    static var onglet: Onglet { Onglet(rawValue: UserDefaults.standard.string(forKey: "onglet") ?? "") ?? .tirage }
    static var ouvrir: String { UserDefaults.standard.string(forKey: "ouvrir") ?? "" }
}
