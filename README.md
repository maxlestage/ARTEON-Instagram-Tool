# ARTEON 7

**Chaque matin, sept œuvres au hasard, avec leur description et leur artiste, prêtes à publier à la main sur Instagram : un carrousel et sa story. Tout se fait depuis un téléphone.**

- La série du jour : [**maxlestage.github.io/ARTEON-Instagram-Tool/today**](https://maxlestage.github.io/ARTEON-Instagram-Tool/today)
- Le site : https://maxlestage.github.io/ARTEON-Instagram-Tool/ (français, anglais, espagnol)
- Le compte : [@arteon.virtuel](https://www.instagram.com/arteon.virtuel/)

L'outil tire sept œuvres de sept artistes différents dans [ARTEON](https://github.com/maxlestage/ARTEON), dessine leurs images sur le modèle de la première publication du compte, écrit la légende en trois langues, et réunit les sept œuvres dans une story. Une œuvre déjà proposée ne revient qu'une fois toutes les autres passées. Il n'a aucun accès à Instagram.

L'outil et le site sont écrits en [Rythme](https://github.com/maxlestage/Rythme) ; le site utilise [Facile](https://github.com/maxlestage/Facile), feuille de style comprise.

## Publier, depuis un téléphone

1. Ouvrir [la série du jour](https://maxlestage.github.io/ARTEON-Instagram-Tool/today).
2. Toucher **Tout télécharger (zip)** : les sept images et la story. Sur iPhone, ouvrir Fichiers, Téléchargements, toucher le zip, puis dans le dossier créé : **⋯**, **Sélectionner**, **Tout sélectionner**, **Partager**, **Enregistrer les images**. Ou bien appuyer longuement sur chaque image, puis **Enregistrer dans Photos**.
3. Appuyer longuement sur la légende : elle se sélectionne en entier. Toucher **Copier**.
4. Dans Instagram, créer une publication, choisir les sept images ensemble, coller la légende.
5. Publier la dernière image, `story`, en story.

La série est préparée chaque jour à 8 h 17 à Paris (9 h 17 en été). GitHub peut avoir du retard.

### Préparer une autre série

Ouvrir [Préparer la publication](https://github.com/maxlestage/ARTEON-Instagram-Tool/actions/workflows/preparer.yml), connecté à GitHub, puis **Run workflow** et le bouton vert. Deux minutes plus tard, la nouvelle série remplace la précédente ; la page peut mettre cinq minutes de plus à la montrer.

Pour choisir les œuvres, écrire leurs identifiants dans le champ prévu : le nom du fichier de l'exposition, puis celui de l'œuvre, par exemple `van-gogh/nuit-etoilee, klimt/baiser`.

Pour tout arrêter : sur la page du workflow, menu **⋯**, **Disable workflow**.

## Changer le texte de l'image

[`outil/publication.json`](outil/publication.json) contient le surtitre de l'image, et les quatre chiffres du musée montrés sur le site. Il se modifie sur GitHub, avec le crayon.

## Le site

Il se publie tout seul à chaque changement. Une seule fois, il faut activer GitHub Pages : [Settings, Pages](https://github.com/maxlestage/ARTEON-Instagram-Tool/settings/pages), **Source : GitHub Actions**, puis lancer le workflow [GitHub Pages](https://github.com/maxlestage/ARTEON-Instagram-Tool/actions/workflows/site.yml).

C'est une application installable : dans Safari, Partager, « Sur l'écran d'accueil ». Elle fonctionne sans réseau.

## Pour développer

```sh
rythme install facile
rythme test outil/tests/outil_test.ry      # ImageMagick est nécessaire
facile test site
facile dev site                            # http://localhost:3000
rythme site/exporter.ry dist               # les fichiers publiés sur GitHub Pages
```

| | |
|---|---|
| `outil/` | tirage, images, légende, story |
| `site/` | site de présentation : pages, style, îlots, exportation |
| `.github/workflows/preparer.yml` | la série, chaque matin et à la demande |
| `.github/workflows/site.yml` | le site, sur GitHub Pages |
| `.github/workflows/verifier.yml` | les tests, puis la fusion automatique dans `master` |

Une branche dont les tests passent est fusionnée dans `master` toute seule.

L'historique et la dernière série sont sur la branche `publications`.

## Droits

Code et textes : voir [LICENSE](LICENSE). Les œuvres sont dans le domaine public ; une photographie sous licence libre est créditée dans la légende. Police Inter, licence SIL Open Font. Projet indépendant, sans lien avec Instagram, Meta ou GitHub.
