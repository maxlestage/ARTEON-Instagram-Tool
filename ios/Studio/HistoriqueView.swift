import SwiftUI

/// Ce qui est déjà sur Instagram, publication par publication.
struct HistoriqueView: View {
    @Environment(Studio.self) private var studio

    private let colonnes = [GridItem(.adaptive(minimum: 104), spacing: 10)]

    var body: some View {
        NavigationStack {
            ScrollView {
                if studio.publications.isEmpty {
                    vide
                } else {
                    LazyVStack(alignment: .leading, spacing: 28) {
                        ForEach(studio.publications, content: groupe)
                    }
                    .padding(20)
                }
            }
            .background { Nuit() }
            .refreshable { await studio.charger() }
            .navigationTitle(L("Publiées", "Published", "Publicadas"))
        }
    }

    private var vide: some View {
        VStack(spacing: 18) {
            Image(systemName: "photo.stack").font(.system(size: 72)).foregroundStyle(Color.soleil)
                .symbolEffect(.breathe)
            TitreAnime(texte: L("Rien de publié encore", "Nothing published yet", "Nada publicado aún"),
                       police: .system(.title2, design: .rounded, weight: .bold))
            Text(L("Les œuvres publiées arrivent ici, et ne reviennent pas au tirage suivant.",
                   "Published works land here, and do not come back in the next draw.",
                   "Las obras publicadas llegan aquí y no vuelven en el próximo sorteo."))
                .foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
        .padding(40)
        .containerRelativeFrame(.vertical)
        .frame(maxWidth: .infinity)
    }

    private func groupe(_ publication: Publication) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(publication.jour?.formatted(.dateTime.locale(Locale(identifier: Langue.courante.rawValue)).day().month(.wide).year()) ?? publication.date)
                .font(.system(.title3, design: .rounded, weight: .bold))
            LazyVGrid(columns: colonnes, spacing: 10) {
                ForEach(publication.oeuvres) { fiche in
                    Lien(fiche: fiche)
                        .scrollTransition { image, phase in
                            image.scaleEffect(phase.isIdentity ? 1 : 0.8).opacity(phase.isIdentity ? 1 : 0.4)
                        }
                }
            }
        }
    }
}

private struct Lien: View {
    let fiche: Publication.Fiche

    var body: some View {
        let image = Color.clear.aspectRatio(4 / 5, contentMode: .fit)
            .overlay { Tableau(adresse: fiche.adresseImage) }
            .clipShape(.rect(cornerRadius: 14))
            .accessibilityLabel("\(fiche.titre), \(fiche.artiste)")
        if let adresse = URL(string: fiche.lien) {
            Link(destination: adresse) { image }.buttonStyle(Enfoncer())
        } else {
            image
        }
    }
}
