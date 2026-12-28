# ARTEON 7

**Chaque jour, un carrousel de sept œuvres au hasard, avec leur description et leur artiste, et sa story, sur Instagram. Tout se fait depuis un téléphone.**

- Le site : **https://maxlestage.github.io/ARTEON-Instagram-Tool/** (français, anglais, espagnol)
- Le compte : [@arteon.virtuel](https://www.instagram.com/arteon.virtuel/)
- Lancer une publication : [**Publier sur Instagram**](https://github.com/maxlestage/ARTEON-Instagram-Tool/actions/workflows/publier.yml)

L'outil tire sept œuvres de sept artistes différents dans [ARTEON](https://github.com/maxlestage/ARTEON), dessine leurs images sur le modèle de la première publication du compte, écrit la légende, publie le carrousel, puis met en ligne une story qui réunit les sept œuvres. Une œuvre déjà publiée ne revient qu'une fois toutes les autres passées.

L'outil et le site sont écrits en [Rythme](https://github.com/maxlestage/Rythme) ; le site utilise [Facile](https://github.com/maxlestage/Facile), feuille de style comprise.

## Publier, depuis un téléphone

1. Ouvrir [Publier sur Instagram](https://github.com/maxlestage/ARTEON-Instagram-Tool/actions/workflows/publier.yml), connecté à GitHub.
2. Toucher **Run workflow**.
3. Choisir le mode : **essai** montre les images, la story et la légende sans rien envoyer ; **verifier** teste le jeton d'Instagram ; **publier** publie le carrousel et sa story.
4. Toucher le bouton vert. Le résumé de l'exécution montre tout.

Pour choisir les œuvres, écrire leurs identifiants dans le champ prévu : le nom du fichier de l'exposition, puis celui de l'œuvre, par exemple `van-gogh/nuit-etoilee, klimt/baiser`.

Chaque jour à 18 h 17 à Paris (19 h 17 en été), le carrousel et sa story partent tout seuls, dès qu'Instagram est relié. GitHub peut avoir quelques minutes de retard. Il n'y a jamais deux publications le même jour ; si la story a manqué, relancer « publier » ne publie qu'elle. Pour tout arrêter : sur la page du workflow, menu **⋯**, **Disable workflow**.

## Relier Instagram

À faire une fois, dans Safari ou Chrome sur le téléphone. Si une page de Meta s'affiche mal, demander la « version pour ordinateur ». Aucune page Facebook n'est nécessaire.

**1. Le compte Instagram.** Il doit être **public** et **professionnel** : Réglages, Type de compte et outils, Passer à un compte professionnel. Choisir « entreprise » plutôt que « créateur » : la documentation de Meta ne garantit pas les stories pour les créateurs.

**2. L'application Meta.**

1. Ouvrir [developers.facebook.com](https://developers.facebook.com/), toucher **Login**, puis **Démarrer** pour s'inscrire comme développeur (la première fois).
2. **Mes applications**, **Créer une application**, avec le cas d'utilisation **Gérer les messages et les contenus sur Instagram**, et un portefeuille professionnel.

**3. Le jeton.**

1. Dans l'application : **Cas d'utilisation**, **Gérer les messages et les contenus sur Instagram**, **Personnaliser**, puis **API setup with Unified login** (connexion unifiée). La connexion Facebook est obsolète.
2. Ouvrir **Generate access tokens**, toucher **Add account** et inviter arteon.virtuel comme testeur Instagram.
3. Accepter l'invitation sur instagram.com, connecté à arteon.virtuel : Réglages, Autorisations du site web, Applications et sites web, Invitations de testeur.
4. Toucher **Generate token**, accepter, et copier le jeton : Meta ne l'affiche qu'une fois.

Les autorisations nécessaires sont `instagram_basic` et `instagram_content_publish`. Pour son propre compte, l'accès standard suffit : la validation de l'application par Meta n'est pas demandée.

**4. Le secret.** Ouvrir [New secret](https://github.com/maxlestage/ARTEON-Instagram-Tool/settings/secrets/actions/new), écrire `INSTAGRAM_TOKEN` dans **Name**, coller le jeton dans **Secret**, puis **Add secret**. Ne jamais mettre le jeton ailleurs : ce dépôt est public.

**5. La vérification.** Lancer [Publier sur Instagram](https://github.com/maxlestage/ARTEON-Instagram-Tool/actions/workflows/publier.yml) en mode **verifier** : le résumé dit si le jeton fonctionne, sans rien publier. Ensuite, le mode **publier** envoie le premier carrousel.

Le secret est chiffré par GitHub et n'est jamais affiché.

### Prolonger le jeton

Le jeton de la connexion unifiée commence par `EAA`. Sa durée est choisie chez Meta, et l'outil ne le prolonge pas : s'il expire, le mode **verifier** le dit, et il faut refaire les étapes 3 et 4.

L'outil accepte aussi un jeton de la connexion Instagram, qui commence par `IG` et vaut 60 jours. Pour qu'il soit prolongé chaque lundi, créer un [jeton GitHub limité](https://github.com/settings/personal-access-tokens/new) à ce dépôt, avec l'autorisation « Secrets : Read and write », et le ranger dans un second secret nommé `JETON_GITHUB`.

## Changer le texte de l'image

[`outil/publication.json`](outil/publication.json) contient le compte où publier (l'outil refuse tous les autres), le surtitre de l'image, et les quatre chiffres du musée montrés sur le site. Il se modifie sur GitHub, avec le crayon.

## Le site

Il se publie tout seul à chaque changement. Une seule fois, il faut activer GitHub Pages : [Settings, Pages](https://github.com/maxlestage/ARTEON-Instagram-Tool/settings/pages), **Source : GitHub Actions**, puis lancer le workflow [GitHub Pages](https://github.com/maxlestage/ARTEON-Instagram-Tool/actions/workflows/site.yml).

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
| `.github/workflows/publier.yml` | la publication, à la demande et chaque jour |
| `.github/workflows/site.yml` | le site, sur GitHub Pages |
| `.github/workflows/verifier.yml` | les tests, puis la fusion automatique dans `master` |

Une branche dont les tests passent est fusionnée dans `master` toute seule.

L'historique et les images de la dernière publication sont sur la branche `publications`, le dernier essai sur la branche `apercu`.

## Droits

Code et textes : voir [LICENSE](LICENSE). Les œuvres sont dans le domaine public ; une photographie sous licence libre est créditée dans la légende. Police Inter, licence SIL Open Font. Projet indépendant, sans lien avec Instagram, Meta ou GitHub.
