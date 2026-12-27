import SwiftUI

/// Tout ce qui sera dans la publication : l'image, l'artiste, la description en trois langues.
struct OeuvreView: View {
    let oeuvre: Oeuvre
    @State private var langue = Langue.courante
    @State private var visible = false
    @State private var copie = 0

    var body: some View {
        let texte = oeuvre.texte(langue)
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Tableau(adresse: oeuvre.adresseImage, mode: .fit)
                    .frame(maxWidth: .infinity, minHeight: 240)
                    .clipShape(.rect(cornerRadius: 6))
                    .padding(8).background(Color.papier, in: .rect(cornerRadius: 8))
                    .padding(3).background(Color.soleil.gradient, in: .rect(cornerRadius: 10))
                    .shadow(color: .black.opacity(0.5), radius: 26, y: 16)
                    .visualEffect { image, geometrie in
                        // L'image s'étire quand on tire vers le bas.
                        let haut = geometrie.frame(in: .scrollView).minY
                        return image.scaleEffect(haut > 0 ? 1 + haut / 900 : 1, anchor: .bottom)
                    }
                Picker(L("Langue", "Language", "Idioma"), selection: $langue.animation(.smooth)) {
                    ForEach(Langue.allCases) { Text($0.nom).tag($0) }
                }
                .pickerStyle(.segmented)
                VStack(alignment: .leading, spacing: 6) {
                    TitreAnime(texte: texte.titre, police: .system(.largeTitle, design: .rounded, weight: .black))
                    Text([texte.artiste, texte.annee].filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(.title3.weight(.semibold)).foregroundStyle(Color.soleil)
                }
                .id(langue)
                .transition(.blurReplace)
                Text(texte.description).font(.body).lineSpacing(5)
                    .contentTransition(.opacity)
                VStack(alignment: .leading, spacing: 10) {
                    detail("paintbrush.fill", texte.technique)
                    detail("building.columns.fill", texte.collection)
                    detail("camera.fill", [oeuvre.credit, oeuvre.licence].filter { !$0.isEmpty }.joined(separator: " · "))
                }
                .font(.subheadline)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(.white.opacity(0.07), in: .rect(cornerRadius: 20))
            }
            .padding(20)
            .foregroundStyle(.white)
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 24)
        }
        .background { Nuit() }
        .toolbar {
            ToolbarItem {
                Button {
                    UIPasteboard.general.string = "\(texte.titre)\n\(texte.artiste)\n\n\(texte.description)"
                    copie += 1
                } label: {
                    Image(systemName: "doc.on.doc").symbolEffect(.bounce, value: copie)
                }
                .accessibilityLabel(L("Copier le texte", "Copy the text", "Copiar el texto"))
            }
            if let image = oeuvre.adresseImage {
                ToolbarItem { ShareLink(item: image, message: Text("\(texte.titre), \(texte.artiste)")) }
            }
        }
        .sensoryFeedback(.success, trigger: copie)
        .onAppear { withAnimation(.smooth(duration: 0.6).delay(0.12)) { visible = true } }
    }

    @ViewBuilder
    private func detail(_ symbole: String, _ texte: String) -> some View {
        if !texte.isEmpty {
            Label { Text(texte) } icon: { Image(systemName: symbole).foregroundStyle(Color.soleil) }
        }
    }
}
