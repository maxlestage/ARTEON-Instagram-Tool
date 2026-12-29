// Le seul JavaScript écrit pour ce site : ouvrir la feuille de partage du téléphone avec
// toutes les images du jour, pour les enregistrer d'un coup. Rythme et Facile ne le font pas.
// L'état du bouton est sur <html data-partage> : attente, pret ou echec (site/style.ry).

const dire = (etat) => { document.documentElement.dataset.partage = etat; };
const image = (contenu, nom) => new File([contenu], nom, { type: "image/jpeg" });
const possible = () => navigator.canShare?.({ files: [image("x", "essai.jpg")] });

let fichiers = null;

// Les images sont prêtes avant le toucher : l'iPhone refuse un partage qui se fait attendre.
async function preparer(bouton) {
  dire("attente");
  try {
    fichiers = await Promise.all(bouton.dataset.images.split(" ").map(async (adresse) => {
      const reponse = await fetch(adresse);
      if (!reponse.ok) throw new Error(adresse);
      return image(await reponse.blob(), `arteon-${adresse.match(/[^/]+$/)[0]}`);
    }));
    dire("pret");
  } catch {
    dire("echec");
  }
}

// Le bouton n'arrive qu'avec la série, lue par l'îlot.
function guetter() {
  const bouton = document.querySelector("#partager");
  if (!bouton) return false;
  preparer(bouton);
  return true;
}

if (possible() && !guetter()) {
  const guet = new MutationObserver(() => { if (guetter()) guet.disconnect(); });
  guet.observe(document.body, { childList: true, subtree: true });
}

document.addEventListener("click", async (toucher) => {
  if (!fichiers || !toucher.target.closest("#partager")) return;
  try {
    await navigator.share({ files: fichiers });
  } catch (erreur) {
    if (erreur.name !== "AbortError") dire("echec");
  }
});
