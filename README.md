# ARTEON 7

**Chaque matin, sept œuvres au hasard, avec leur description et leur artiste, prêtes à publier à la main sur Instagram : un carrousel et sa story. Tout se fait depuis un téléphone.**

- La série du jour : [**maxlestage.github.io/ARTEON-Instagram-Tool/today**](https://maxlestage.github.io/ARTEON-Instagram-Tool/today)
- Le site : https://maxlestage.github.io/ARTEON-Instagram-Tool/ (français, anglais, espagnol)
- Le compte : [@arteon.virtuel](https://www.instagram.com/arteon.virtuel/)

L'outil tire sept œuvres de sept artistes et de sept musées différents, parmi toutes celles du site et de l'application [ARTEON](https://maxlestage.github.io/ARTEON/) : ses expositions en 3D et les collections de plus de 150 musées, près de 900 000 œuvres. Il dessine leurs images sur le modèle de la première publication du compte, écrit la légende en trois langues, et réunit les sept œuvres dans une story. Une œuvre déjà proposée ne revient pas. Il n'a aucun accès à Instagram.

L'outil et le site sont écrits en [Rythme](https://github.com/maxlestage/Rythme) ; le site utilise [Facile](https://github.com/maxlestage/Facile), feuille de style comprise. Seule exception : `site/public/partage.js`, qui ouvre la feuille de partage du téléphone.

## Publier, depuis un téléphone

1. Ouvrir [la série du jour](https://maxlestage.github.io/ARTEON-Instagram-Tool/today).
2. Toucher **Tout enregistrer dans Photos**, puis **Enregistrer 8 images** : les sept images et la story arrivent dans Photos. Ou bien appuyer longuement sur chaque image, puis **Enregistrer dans Photos**.
3. Appuyer longuement sur la légende : elle se sélectionne en entier. Toucher **Copier**.
4. Dans Instagram, créer une publication, choisir les sept images ensemble, coller la légende.
5. Publier la plus haute des images, la story, en story.

La série est préparée chaque jour à 8 h 17 à Paris (9 h 17 en été). GitHub peut avoir du retard.

### Préparer une autre série

Ouvrir [Préparer la publication](https://github.com/maxlestage/ARTEON-Instagram-Tool/actions/workflows/preparer.yml), connecté à GitHub, puis **Run workflow** et le bouton vert. Deux minutes plus tard, la nouvelle série remplace la précédente ; la page peut mettre cinq minutes de plus à la montrer.

Pour choisir les œuvres, écrire leurs identifiants dans le champ prévu : le nom du fichier de l'exposition, puis celui de l'œuvre, par exemple `van-gogh/nuit-etoilee, klimt/baiser`. Pour une œuvre d'un musée : la clé du musée, puis le numéro de l'œuvre, par exemple `versailles/Q136768178`. Le résumé de chaque série donne ces identifiants.

### D'où viennent les œuvres

Les listes sont celles que lisent le site et l'application : la branche [`listes`](https://github.com/maxlestage/ARTEON/tree/listes) d'ARTEON, musée par musée, avec les mêmes règles (artiste mort en 1955 ou avant, œuvre d'avant 1931). Un musée ajouté à ARTEON l'est donc aussi ici, sans rien changer.

Le hasard choisit d'abord les musées, puis une œuvre dans chacun. Sont laissées de côté celles dont l'artiste est inconnu, dont l'image est trop petite, ou dont on ne sait presque rien. Les descriptions viennent de [Wikidata](https://www.wikidata.org/) (CC0) et des fiches des musées : technique, dimensions, sujet, mouvement, artiste. Un titre qui n'existe pas en français reste dans la langue du musée. La photographie d'une sculpture est créditée dans la légende quand sa licence le demande.

Pour tout arrêter : sur la page du workflow, menu **⋯**, **Disable workflow**.

## Changer le texte de l'image

[`outil/publication.json`](outil/publication.json) contient le surtitre de l'image, et les chiffres du musée montrés sur le site quand ceux du jour ne répondent pas. Il se modifie sur GitHub, avec le crayon.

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
