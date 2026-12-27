import SwiftUI

extension Color {
    static let nuit = Color(red: 0x0a / 255, green: 0x10 / 255, blue: 0x24 / 255)
    static let encre = Color(red: 0x0f / 255, green: 0x1a / 255, blue: 0x3a / 255)
    static let bleu = Color(red: 0x1d / 255, green: 0x3f / 255, blue: 0x8f / 255)
    static let azur = Color(red: 0x3d / 255, green: 0x63 / 255, blue: 0xc9 / 255)
    static let soleil = Color(red: 0xf2 / 255, green: 0xb7 / 255, blue: 0x05 / 255)
    static let brique = Color(red: 0xd4 / 255, green: 0x57 / 255, blue: 0x2a / 255)
    static let papier = Color(red: 0xf4 / 255, green: 0xec / 255, blue: 0xd8 / 255)
}

/// La nuit d'ARTEON, qui ondule lentement derrière chaque écran.
struct Nuit: View {
    @Environment(\.accessibilityReduceMotion) private var calme

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: calme)) { temps in
            let t = calme ? 0 : temps.date.timeIntervalSinceReferenceDate
            let x = Float(0.5 + 0.22 * sin(t * 0.31))
            let y = Float(0.42 + 0.14 * cos(t * 0.23))
            MeshGradient(
                width: 3, height: 3,
                points: [
                    [0, 0], [Float(0.5 + 0.12 * cos(t * 0.27)), 0], [1, 0],
                    [0, Float(0.5 + 0.12 * sin(t * 0.21))], [x, y], [1, Float(0.5 + 0.12 * cos(t * 0.19))],
                    [0, 1], [Float(0.5 + 0.12 * sin(t * 0.17)), 1], [1, 1],
                ],
                colors: [.nuit, .encre, .bleu, .encre, .bleu, .nuit, .nuit, .encre, .nuit]
            )
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

/// Le soleil et la lune du logo : la lune tourne, le soleil respire.
struct Astre: View {
    var taille: CGFloat = 40
    @Environment(\.accessibilityReduceMotion) private var calme

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 60, paused: calme)) { temps in
            let t = calme ? 0.9 : temps.date.timeIntervalSinceReferenceDate
            ZStack {
                Circle().fill(Color.soleil.opacity(0.28)).scaleEffect(1.35 + 0.12 * sin(t * 1.6)).blur(radius: taille * 0.12)
                Circle().fill(Color.soleil.gradient)
                Circle().fill(Color.papier)
                    .frame(width: taille * 0.34)
                    .offset(x: taille * 0.72 * cos(t * 0.7), y: taille * 0.72 * sin(t * 0.7))
            }
            .frame(width: taille, height: taille)
        }
        .padding(taille * 0.4)
        .accessibilityHidden(true)
    }
}

/// Un titre dont les lettres montent une à une.
struct TitreAnime: View {
    let texte: String
    var police: Font = .system(size: 34, weight: .black, design: .rounded)
    @State private var visible = false
    @Environment(\.accessibilityReduceMotion) private var calme

    var body: some View {
        Text(texte)
            .font(police)
            .textRenderer(Lettres(avancee: visible || calme ? 1 : 0))
            .onAppear {
                withAnimation(.easeOut(duration: 1.1)) { visible = true }
            }
    }
}

private struct Lettres: TextRenderer, Animatable {
    var avancee: Double
    var animatableData: Double {
        get { avancee }
        set { avancee = newValue }
    }

    func draw(layout: Text.Layout, in contexte: inout GraphicsContext) {
        let lettres = layout.flatMap { ligne in ligne.flatMap { $0 } }
        for (rang, lettre) in lettres.enumerated() {
            let debut = Double(rang) / Double(max(lettres.count, 1)) * 0.6
            let part = min(max((avancee - debut) / 0.4, 0), 1)
            var copie = contexte
            copie.opacity = part
            copie.translateBy(x: 0, y: (1 - part) * 26)
            if part < 1 { copie.addFilter(.blur(radius: (1 - part) * 6)) }
            copie.draw(lettre)
        }
    }
}

/// L'image d'une œuvre, qui se découvre quand elle arrive.
struct Tableau: View {
    let adresse: URL?
    var mode: ContentMode = .fill

    var body: some View {
        AsyncImage(url: adresse, transaction: Transaction(animation: .easeOut(duration: 0.5))) { phase in
            switch phase {
            case .success(let image):
                image.resizable().aspectRatio(contentMode: mode)
                    .transition(.opacity.combined(with: .scale(scale: 1.08)))
            case .failure:
                Image(systemName: "photo.badge.exclamationmark").font(.title).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            default:
                Attente()
            }
        }
    }
}

/// Un reflet qui passe, le temps qu'une image arrive.
private struct Attente: View {
    @State private var passe = false

    var body: some View {
        Rectangle().fill(Color.white.opacity(0.07))
            .overlay {
                LinearGradient(colors: [.clear, .white.opacity(0.18), .clear], startPoint: .leading, endPoint: .trailing)
                    .scaleEffect(x: 0.6)
                    .offset(x: passe ? 420 : -420)
            }
            .clipped()
            .onAppear { withAnimation(.linear(duration: 1.3).repeatForever(autoreverses: false)) { passe = true } }
    }
}

/// Des confettis aux couleurs d'ARTEON : ils tombent une fois, quand les œuvres sont publiées.
struct Confettis: View {
    private struct Grain {
        let x = Double.random(in: 0...1), vitesse = Double.random(in: 0.55...1.2), retard = Double.random(in: 0...0.7)
        let taille = Double.random(in: 6...13), tour = Double.random(in: -7...7), vague = Double.random(in: 10...38)
        let couleur = [Color.soleil, .azur, .brique, .papier].randomElement()!
    }

    @State private var grains = (0..<110).map { _ in Grain() }
    @State private var debut = Date.now
    @Environment(\.accessibilityReduceMotion) private var calme

    var body: some View {
        TimelineView(.animation(paused: calme)) { temps in
            Canvas { contexte, taille in
                let t = temps.date.timeIntervalSince(debut)
                for grain in grains {
                    let chute = (t - grain.retard) * grain.vitesse * 0.42
                    guard chute > 0, chute < 1.1, !calme else { continue }
                    var copie = contexte
                    copie.translateBy(x: grain.x * taille.width + sin(t * 3 + grain.x * 9) * grain.vague, y: chute * taille.height)
                    copie.rotate(by: .radians(t * grain.tour))
                    let largeur = grain.taille * abs(cos(t * grain.tour * 0.8)) + 1
                    copie.fill(Path(roundedRect: CGRect(x: -largeur / 2, y: -grain.taille / 3, width: largeur, height: grain.taille * 0.66), cornerRadius: 1.5),
                               with: .color(grain.couleur))
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
