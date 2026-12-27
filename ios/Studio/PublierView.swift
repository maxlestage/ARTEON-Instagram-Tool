import SwiftUI

/// Lance la publication sur GitHub, qui dessine les images et les envoie à Instagram, et la suit.
struct PublierView: View {
    @Environment(Studio.self) private var studio
    @Environment(\.dismiss) private var fermer
    @AppStorage("format") private var format = Format.separees.rawValue
    @AppStorage("langues") private var langues = "fr,en,es"
    @State private var demande = false
    @State private var etat: Etat?
    @State private var run: Run?

    private var choisies: [Langue] { langues.split(separator: ",").compactMap { Langue(rawValue: String($0)) } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    eventail
                    if let etat { suivi(etat) } else { options }
                }
                .padding(20)
                .frame(maxWidth: .infinity)
            }
            .background { Nuit() }
            .overlay { if etat == .reussie { Confettis().ignoresSafeArea() } }
            .navigationTitle(L("Publier", "Publish", "Publicar"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { fermer() }
                }
            }
        }
        .sensoryFeedback(trigger: etat) { _, nouvel in
            switch nouvel {
            case .reussie: .success
            case .echouee: .error
            case nil: nil
            default: .impact
            }
        }
    }

    /// Les sept images en éventail ; elles s'envolent quand la publication part.
    private var eventail: some View {
        ZStack {
            ForEach(Array(studio.tirage.enumerated()), id: \.element.id) { rang, oeuvre in
                let ecart = Double(rang) - 3
                Tableau(adresse: oeuvre.adresseImage)
                    .frame(width: 104, height: 138)
                    .clipShape(.rect(cornerRadius: 12))
                    .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(Color.papier, lineWidth: 3) }
                    .shadow(color: .black.opacity(0.4), radius: 8, y: 6)
                    .rotationEffect(.degrees(ecart * 9), anchor: .bottom)
                    .offset(x: ecart * 27, y: abs(ecart) * 5)
                    .phaseAnimator([false, true], trigger: etat) { carte, envol in
                        carte.offset(y: envol ? -26 - abs(ecart) * 6 : 0).scaleEffect(envol ? 1.08 : 1)
                    } animation: { _ in .spring(duration: 0.45, bounce: 0.45).delay(Double(rang) * 0.05) }
            }
        }
        .frame(height: 190)
        .accessibilityHidden(true)
    }

    private var options: some View {
        VStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 14) {
                Text(L("Sur Instagram", "On Instagram", "En Instagram")).font(.headline)
                Picker(L("Format", "Format", "Formato"), selection: $format.animation(.snappy)) {
                    Text(L("7 publications", "7 posts", "7 publicaciones")).tag(Format.separees.rawValue)
                    Text(L("1 carrousel", "1 carousel", "1 carrusel")).tag(Format.carrousel.rawValue)
                }
                .pickerStyle(.segmented)
                Text(format == Format.separees.rawValue
                    ? L("Chaque œuvre a sa publication, avec sa description complète et son artiste.",
                        "Each work gets its own post, with its full description and its artist.",
                        "Cada obra tiene su publicación, con su descripción completa y su artista.")
                    : L("Une seule publication de sept images, avec l'artiste et une note pour chacune.",
                        "A single post of seven images, with the artist and a note for each.",
                        "Una sola publicación de siete imágenes, con el artista y una nota para cada una."))
                    .font(.subheadline).foregroundStyle(.secondary)
                    .contentTransition(.opacity)
                Divider()
                Text(L("Langues des légendes", "Languages of the captions", "Idiomas de los textos")).font(.headline)
                ForEach(Langue.allCases) { langue in
                    Toggle(langue.nom, isOn: Binding(
                        get: { choisies.contains(langue) },
                        set: { oui in
                            let neuves = Langue.allCases.filter { $0 == langue ? oui : choisies.contains($0) }
                            if !neuves.isEmpty { langues = neuves.map(\.rawValue).joined(separator: ",") }
                        }))
                }
            }
            .padding(18)
            .background(.white.opacity(0.07), in: .rect(cornerRadius: 24))

            if studio.jeton.isEmpty {
                Label(L("Ajoutez d'abord votre jeton GitHub dans Réglages.", "First add your GitHub token in Settings.",
                        "Primero añade tu token de GitHub en Ajustes."), systemImage: "key.fill")
                    .font(.subheadline).foregroundStyle(Color.soleil)
            }
            Button { demande = true } label: {
                Label(L("Publier ces 7 œuvres", "Publish these 7 works", "Publicar estas 7 obras"), systemImage: "paperplane.fill")
                    .foregroundStyle(Color.encre)
                    .frame(maxWidth: .infinity, minHeight: 38)
            }
            .buttonStyle(.glassProminent).font(.headline)
            .disabled(studio.jeton.isEmpty || studio.tirage.isEmpty)
            .confirmationDialog(L("Publier maintenant sur Instagram ?", "Publish on Instagram now?", "¿Publicar ahora en Instagram?"),
                                isPresented: $demande, titleVisibility: .visible) {
                Button(L("Publier", "Publish", "Publicar")) { Task { await lancer() } }
            } message: {
                Text(L("Les œuvres seront visibles de tous vos abonnés.", "The works will be visible to all your followers.",
                       "Las obras serán visibles para todos tus seguidores."))
            }
        }
        .transition(.blurReplace)
    }

    private func suivi(_ etat: Etat) -> some View {
        VStack(spacing: 18) {
            Group {
                switch etat {
                case .reussie: Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.soleil)
                case .echouee: Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(Color.brique)
                default: Astre(taille: 64)
                }
            }
            .font(.system(size: 76))
            .transition(.scale.combined(with: .opacity))
            .frame(height: 120)
            Text(titre(etat)).font(.system(.title2, design: .rounded, weight: .bold)).contentTransition(.interpolate)
            if case .echouee(let message) = etat, !message.isEmpty {
                Text(message).font(.subheadline).foregroundStyle(.secondary)
            }
            if let run {
                Link(L("Voir le détail sur GitHub", "See the details on GitHub", "Ver los detalles en GitHub"), destination: run.html_url)
            }
            if case .echouee = etat {
                Button(L("Revenir", "Go back", "Volver")) { withAnimation(.smooth) { self.etat = nil } }.buttonStyle(.glass)
            }
        }
        .multilineTextAlignment(.center)
        .transition(.blurReplace)
    }

    private func titre(_ etat: Etat) -> String {
        switch etat {
        case .attente: L("Un ordinateur de GitHub se prépare…", "A GitHub computer is getting ready…", "Un ordenador de GitHub se prepara…")
        case .enCours: L("Les œuvres partent vers Instagram…", "The works are on their way to Instagram…", "Las obras viajan a Instagram…")
        case .reussie: L("C'est en ligne !", "It's online!", "¡Ya está en línea!")
        case .echouee: L("La publication n'a pas abouti", "The publication did not go through", "La publicación no se completó")
        }
    }

    private func lancer() async {
        withAnimation(.smooth) { etat = .attente }
        do {
            var suivi = try await Depot.publier(studio.tirage, format: Format(rawValue: format) ?? .separees,
                                                langues: choisies, jeton: studio.jeton)
            run = suivi
            while !suivi.etat.finie {
                withAnimation(.smooth) { etat = suivi.etat }
                try await Task.sleep(for: .seconds(5))
                suivi = try await Depot.run(suivi.id, jeton: studio.jeton)
            }
            withAnimation(.bouncy) { etat = suivi.etat }
            if suivi.etat == .reussie { await studio.charger() }
        } catch let erreur as Erreur {
            withAnimation(.smooth) { etat = .echouee(erreur.message) }
        } catch {
            withAnimation(.smooth) { etat = .echouee(error.localizedDescription) }
        }
    }
}
