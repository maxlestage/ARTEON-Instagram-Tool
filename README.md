# ARTEON 7

**Sept œuvres au hasard, avec leur description et leur artiste, publiées sur Instagram. Tout se lance depuis un téléphone.**

- Le site : **https://maxlestage.github.io/ARTEON-Instagram-Tool/** (français, anglais, espagnol)
- Le compte : [@arteon.virtuel](https://www.instagram.com/arteon.virtuel/)
- Lancer une publication : [**Publier sur Instagram**](https://github.com/maxlestage/ARTEON-Instagram-Tool/actions/workflows/publier.yml)

L'outil tire sept œuvres de sept artistes différents dans [ARTEON](https://github.com/maxlestage/ARTEON), dessine leur image sur le modèle de la première publication du compte, écrit la légende en trois langues et publie. Une œuvre déjà publiée ne revient qu'une fois toutes les autres passées.

L'outil et le site sont écrits en [Rythme](https://github.com/maxlestage/Rythme) ; le site utilise [Facile](https://github.com/maxlestage/Facile), feuille de style comprise.

## Publier, depuis un téléphone

1. Ouvrir [Publier sur Instagram](https://github.com/maxlestage/ARTEON-Instagram-Tool/actions/workflows/publier.yml), connecté à GitHub.
2. Toucher **Run workflow**.
3. Choisir le mode : **essai** montre les images et les légendes sans rien envoyer ; **publier** les envoie sur Instagram.
4. Toucher le bouton vert. Le résumé de l'exécution montre les sept images.

Pour choisir les œuvres, écrire leurs identifiants dans le champ prévu : le nom du fichier de l'exposition, puis celui de l'œuvre, par exemple `van-gogh/nuit-etoilee, klimt/baiser`.

Chaque lundi vers 17 h 17 (heure universelle), une série part toute seule, dès qu'Instagram est relié. Pour l'arrêter : sur la page du workflow, menu **⋯**, **Disable workflow**.

## Relier Instagram

À faire une fois. Tout se fait dans le navigateur du téléphone (demander la « version pour ordinateur » si une page de Meta s'affiche mal).

1. **Un compte professionnel.** Dans Instagram : Réglages, Type de compte et outils, Passer à un compte professionnel. C'est gratuit.
2. **Une application Meta.** Sur [developers.facebook.com/apps](https://developers.facebook.com/apps/), créer une application de type Business et lui ajouter le produit **Instagram**.
3. **Le jeton.** Dans Instagram, « API setup with Instagram business login », ajouter le compte arteon.virtuel, puis toucher **Generate token**. Autoriser `instagram_business_basic` et `instagram_business_content_publish`, et copier le jeton. Pour publier sur son propre compte, aucune validation par Meta n'est nécessaire.
4. **Le secret.** Ici : [Settings, Secrets and variables, Actions](https://github.com/maxlestage/ARTEON-Instagram-Tool/settings/secrets/actions), **New repository secret**, nom `INSTAGRAM_TOKEN`, coller le jeton.

Le jeton est chiffré par GitHub et n'est jamais affiché.

### Prolonger le jeton

Le jeton d'Instagram vaut 60 jours. Deux façons de faire :

- **À la main** : refaire les étapes 3 et 4 avant la date.
- **Tout seul** : créer un [jeton GitHub limité](https://github.com/settings/personal-access-tokens/new) à ce dépôt, avec l'autorisation « Secrets : Read and write », et le ranger dans un second secret nommé `JETON_GITHUB`. Le jeton d'Instagram est alors prolongé à chaque publication.

## Changer les textes de l'image

[`outil/publication.json`](outil/publication.json) contient le surtitre, l'accroche et les quatre chiffres. Il se modifie sur GitHub, avec le crayon. L'image publiée et le site suivent.

## Le site

Il se publie tout seul à chaque changement. Une seule fois, il faut activer GitHub Pages : [Settings, Pages](https://github.com/maxlestage/ARTEON-Instagram-Tool/settings/pages), **Source : GitHub Actions**, puis lancer [Publier le site](https://github.com/maxlestage/ARTEON-Instagram-Tool/actions/workflows/site.yml).

C'est une application installable : dans Safari, Partager, « Sur l'écran d'accueil ». Elle fonctionne sans réseau.

## Pour développer

```sh
rythme install facile
rythme test outil/tests/outil_test.ry      # ImageMagick est nécessaire ; rien n'est publié
facile test site
facile dev site                            # http://localhost:3000
rythme site/exporter.ry dist               # les fichiers publiés sur GitHub Pages
```

| | |
|---|---|
| `outil/` | tirage, image, légende, API d'Instagram |
| `site/` | site de présentation : pages, style, îlots, exportation |
| `.github/workflows/publier.yml` | la publication, à la demande et chaque lundi |
| `.github/workflows/site.yml` | le site, sur GitHub Pages |
| `.github/workflows/verifier.yml` | les tests, puis la fusion automatique dans `master` |

Une branche dont les tests passent est fusionnée dans `master` toute seule.

Les images et l'historique des publications sont sur la branche `publications`, le dernier essai sur la branche `apercu`.

## Droits

Code et textes : voir [LICENSE](LICENSE). Les œuvres sont dans le domaine public ; une photographie sous licence libre est créditée dans la légende. Police Inter, licence SIL Open Font. Projet indépendant, sans lien avec Instagram, Meta ou GitHub.
