import SwiftUI

struct ReglagesView: View {
    @Environment(Studio.self) private var studio
    @State private var saisie = ""
    @State private var garde = 0

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if studio.jeton.isEmpty {
                        SecureField("github_pat_…", text: $saisie)
                            .textInputAutocapitalization(.never).autocorrectionDisabled()
                        Button(L("Enregistrer", "Save", "Guardar"), systemImage: "key.fill") {
                            withAnimation(.bouncy) { studio.jeton = saisie.trimmingCharacters(in: .whitespacesAndNewlines) }
                            saisie = ""
                            garde += 1
                        }
                        .disabled(saisie.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        Link(destination: URL(string: "https://github.com/settings/personal-access-tokens/new")!) {
                            Label(L("Créer un jeton", "Create a token", "Crear un token"), systemImage: "arrow.up.right.square")
                        }
                    } else {
                        Label(L("Jeton enregistré", "Token saved", "Token guardado"), systemImage: "checkmark.seal.fill")
                            .symbolEffect(.bounce, value: garde)
                            .transition(.scale.combined(with: .opacity))
                        Button(L("Effacer le jeton", "Delete the token", "Borrar el token"), role: .destructive) {
                            withAnimation(.smooth) { studio.jeton = "" }
                        }
                    }
                } header: {
                    Text(L("Publier depuis l'iPhone", "Publish from the iPhone", "Publicar desde el iPhone"))
                } footer: {
                    Text(L("Un jeton « fine-grained », limité au dépôt ARTEON-Instagram-Tool, avec le seul droit « Actions : lecture et écriture ». Il reste dans le trousseau de cet iPhone.",
                           "A fine-grained token, limited to the ARTEON-Instagram-Tool repository, with only the “Actions: read and write” permission. It stays in this iPhone's keychain.",
                           "Un token «fine-grained», limitado al repositorio ARTEON-Instagram-Tool, con el único permiso «Actions: lectura y escritura». Se queda en el llavero de este iPhone."))
                }
                Section(L("ARTEON", "ARTEON", "ARTEON")) {
                    lien("Instagram", "camera.fill", "https://www.instagram.com/arteon.virtuel/")
                    lien(L("Le site de présentation", "The presentation site", "El sitio de presentación"), "globe", "https://maxlestage.github.io/ARTEON-Instagram-Tool/")
                    lien(L("Le code", "The code", "El código"), "chevron.left.forwardslash.chevron.right", "https://github.com/\(Depot.nom)")
                }
                Section {
                    HStack(spacing: 14) {
                        Astre(taille: 34)
                        VStack(alignment: .leading) {
                            Text("ARTEON Studio").font(.headline)
                            Text("© 2026 Maxime Nathan Lestage").font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                } footer: {
                    Text(L("Application indépendante, sans lien avec Instagram, Meta, GitHub ou Apple. Les œuvres sont dans le domaine public ; le crédit des photographies accompagne chacune.",
                           "An independent app, not affiliated with Instagram, Meta, GitHub or Apple. The works are in the public domain; each comes with the credit of its photograph.",
                           "Aplicación independiente, sin relación con Instagram, Meta, GitHub ni Apple. Las obras son de dominio público; cada una lleva el crédito de su fotografía."))
                }
            }
            .scrollContentBackground(.hidden)
            .background { Nuit() }
            .navigationTitle(L("Réglages", "Settings", "Ajustes"))
            .sensoryFeedback(.success, trigger: garde)
        }
    }

    private func lien(_ titre: String, _ symbole: String, _ adresse: String) -> some View {
        Link(destination: URL(string: adresse)!) { Label(titre, systemImage: symbole) }
    }
}
