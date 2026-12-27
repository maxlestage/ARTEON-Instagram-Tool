import SwiftUI

struct TirageView: View {
    @Environment(Studio.self) private var studio
    @Environment(\.accessibilityReduceMotion) private var calme
    @State private var chemin: [String] = []
    @State private var enPlace = false
    @State private var enMain = false
    @State private var visible: String?
    @State private var publication = Reglage.ouvrir == "publier"
    @Namespace private var espace

    var body: some View {
        NavigationStack(path: $chemin) {
            ScrollView {
                VStack(spacing: 22) {
                    entete
                    cartes
                    points
                    boutons
                    liste
                }
                .padding(.vertical)
            }
            .scrollBounceBehavior(.basedOnSize, axes: .vertical)
            .background { Nuit() }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { id in
                if let oeuvre = studio.tirage.first(where: { $0.id == id }) {
                    OeuvreView(oeuvre: oeuvre)
                        .navigationTransition(.zoom(sourceID: id, in: espace))
                }
            }
            .sheet(isPresented: $publication) { PublierView() }
        }
        .sensoryFeedback(.impact(weight: .heavy), trigger: studio.tour)
        .onAppear {
            withAnimation(.spring(duration: 0.9, bounce: 0.35)) { enPlace = true }
            if Reglage.ouvrir == "oeuvre", let premiere = studio.tirage.first { chemin = [premiere.id] }
        }
    }

    private var entete: some View {
        HStack(spacing: 6) {
            VStack(alignment: .leading, spacing: 4) {
                TitreAnime(texte: L("Sept œuvres,\nau hasard", "Seven works,\nat random", "Siete obras\nal azar"))
                Text(L("\(studio.oeuvres.count) œuvres dans le chapeau", "\(studio.oeuvres.count) works in the hat",
                       "\(studio.oeuvres.count) obras en el sombrero"))
                    .font(.subheadline).foregroundStyle(Color.papier.opacity(0.75))
                    .contentTransition(.numericText())
                    .animation(.snappy, value: studio.oeuvres.count)
            }
            Spacer(minLength: 0)
            Astre(taille: 46)
        }
        .padding(.horizontal, 20)
    }

    /// Le jeu de sept cartes : il part et revient à chaque tirage, et tourne quand on le fait défiler.
    private var cartes: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 14) {
                ForEach(Array(studio.tirage.enumerated()), id: \.element.id) { rang, oeuvre in
                    NavigationLink(value: oeuvre.id) { Carte(oeuvre: oeuvre, rang: rang) }
                        .buttonStyle(Enfoncer())
                        .matchedTransitionSource(id: oeuvre.id, in: espace)
                        .containerRelativeFrame(.horizontal) { largeur, _ in min(largeur * 0.74, 380) }
                        .scrollTransition(.interactive, axis: .horizontal) { carte, phase in
                            carte
                                .scaleEffect(phase.isIdentity ? 1 : 0.86)
                                .rotation3DEffect(.degrees(phase.value * -32), axis: (0, 1, 0), perspective: 0.5)
                                .opacity(phase.isIdentity ? 1 : 0.65)
                        }
                        .offset(x: decale(rang), y: enMain ? 60 : 0)
                        .rotationEffect(.degrees(enMain ? Double(rang * 9 - 27) : 0))
                        .scaleEffect(enPlace && !enMain ? 1 : 0.5)
                        .opacity(enPlace && !enMain ? 1 : 0)
                        .animation(calme ? nil : .spring(duration: 0.6, bounce: 0.38).delay(Double(rang) * 0.055), value: enMain)
                        .animation(calme ? nil : .spring(duration: 0.8, bounce: 0.35).delay(Double(rang) * 0.09), value: enPlace)
                }
            }
            .scrollTargetLayout()
            .frame(height: 420)
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
        .contentMargins(.horizontal, 40, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $visible)
        .sensoryFeedback(.selection, trigger: visible)
    }

    private func decale(_ rang: Int) -> CGFloat { enMain ? CGFloat(-120 - rang * 60) : 0 }

    private var points: some View {
        HStack(spacing: 7) {
            ForEach(studio.tirage) { oeuvre in
                let actif = oeuvre.id == (visible ?? studio.tirage.first?.id)
                Capsule().fill(actif ? Color.soleil : .white.opacity(0.28))
                    .frame(width: actif ? 24 : 7, height: 7)
            }
        }
        .animation(.spring(duration: 0.35, bounce: 0.4), value: visible)
        .accessibilityHidden(true)
    }

    private var boutons: some View {
        GlassEffectContainer(spacing: 12) {
            HStack(spacing: 12) {
                Button(action: relancer) {
                    Label(L("Tirer", "Draw", "Sortear"), systemImage: "dice.fill")
                        .symbolEffect(.bounce.up.byLayer, value: studio.tour)
                        .frame(maxWidth: .infinity, minHeight: 34)
                }
                .buttonStyle(.glass)
                Button { publication = true } label: {
                    Label(L("Publier", "Publish", "Publicar"), systemImage: "paperplane.fill")
                        .foregroundStyle(Color.encre)
                        .frame(maxWidth: .infinity, minHeight: 34)
                }
                .buttonStyle(.glassProminent)
            }
            .font(.headline)
        }
        .disabled(enMain)
        .padding(.horizontal, 20)
    }

    private var liste: some View {
        VStack(spacing: 10) {
            ForEach(Array(studio.tirage.enumerated()), id: \.element.id) { rang, oeuvre in
                Ligne(oeuvre: oeuvre, rang: rang) {
                    withAnimation(.spring(duration: 0.55, bounce: 0.3)) { studio.changer(rang) }
                } ouvrir: {
                    chemin = [oeuvre.id]
                }
                .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .scale(scale: 0.8).combined(with: .opacity)))
                .scrollTransition { ligne, phase in
                    ligne.opacity(phase.isIdentity ? 1 : 0.3).offset(y: phase.value * 22).scaleEffect(phase.isIdentity ? 1 : 0.95)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 6)
    }

    /// Les cartes rentrent dans la main, le hasard choisit, elles reviennent une à une.
    private func relancer() {
        guard !calme else { return studio.nouveauTirage() }
        enMain = true
        Task {
            try? await Task.sleep(for: .milliseconds(620))
            studio.nouveauTirage()
            visible = studio.tirage.first?.id
            try? await Task.sleep(for: .milliseconds(60))
            enMain = false
        }
    }
}

/// Un bouton qui s'enfonce sous le doigt.
struct Enfoncer: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(duration: 0.3, bounce: 0.5), value: configuration.isPressed)
    }
}

/// Une œuvre encadrée, avec son cartel, comme l'image publiée.
private struct Carte: View {
    let oeuvre: Oeuvre
    let rang: Int

    var body: some View {
        let texte = oeuvre.texte(.courante)
        VStack(alignment: .leading, spacing: 12) {
            Color.clear
                .overlay { Tableau(adresse: oeuvre.adresseImage, mode: .fit).padding(10) }
                .frame(maxHeight: .infinity)
            VStack(alignment: .leading, spacing: 3) {
                Text(texte.titre).font(.system(.title3, design: .rounded, weight: .bold)).lineLimit(2)
                Text([texte.artiste, texte.annee].filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(.subheadline).foregroundStyle(Color.soleil).lineLimit(1)
            }
            .multilineTextAlignment(.leading)
            .foregroundStyle(.white)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            Tableau(adresse: oeuvre.adresseImage).blur(radius: 34).overlay(Color.encre.opacity(0.62))
        }
        .clipShape(.rect(cornerRadius: 30))
        .overlay { RoundedRectangle(cornerRadius: 30).strokeBorder(.white.opacity(0.16)) }
        .overlay(alignment: .topTrailing) {
            Text("\(rang + 1)").font(.system(.headline, design: .rounded, weight: .black)).foregroundStyle(Color.encre)
                .frame(width: 34, height: 34).background(Color.soleil, in: .circle).padding(12)
        }
        .shadow(color: .black.opacity(0.45), radius: 22, y: 14)
        .accessibilityElement(children: .combine)
    }
}

private struct Ligne: View {
    let oeuvre: Oeuvre
    let rang: Int
    let changer: () -> Void
    let ouvrir: () -> Void
    @State private var tours = 0

    var body: some View {
        let texte = oeuvre.texte(.courante)
        HStack(spacing: 12) {
            Button(action: ouvrir) {
                HStack(spacing: 12) {
                    Tableau(adresse: oeuvre.adresseImage).frame(width: 52, height: 52).clipShape(.rect(cornerRadius: 13))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(texte.titre).font(.headline).lineLimit(1)
                        Text(texte.artiste).font(.subheadline).foregroundStyle(.secondary).lineLimit(1)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(.rect)
            }
            .buttonStyle(Enfoncer())
            Button {
                tours += 1
                changer()
            } label: {
                Image(systemName: "arrow.triangle.2.circlepath").symbolEffect(.rotate, value: tours)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(L("Remplacer cette œuvre", "Replace this work", "Cambiar esta obra"))
        }
        .padding(8)
        .background(.white.opacity(0.07), in: .rect(cornerRadius: 20))
        .sensoryFeedback(.impact, trigger: tours)
    }
}
