# Licences des contenus de ce dossier (campagne B du 19/12, mis à jour le 20/12)

Ce dossier ne contient **aucun texte de notice Joconde** (voir `NON_ARCHIVES.md`). Les textes intégraux d'origine
musée qui y figurent sont ceux de deux fichiers séparés par licence, dans `corpus/` (décision Q-B4 de la propriétaire,
20/12/2026 : archivage public des seuls textes dont la réutilisation est permise) :

| fichier | source | licence | provenance | attribution exigée |
|---|---|---|---|---|
| `corpus/textes_en_cleveland_cc0.jsonl` (1000 lignes) | Cleveland Museum of Art (Open Access) | CC0 1.0 (« waived all copyright […] using Creative Commons Zero ») | API `https://openaccess-api.clevelandart.org/api/artworks/`, récoltée le 19/12/2026 (12:21 à 12:33 UTC) | aucune exigée ; donnée par courtoisie |
| `corpus/textes_en_aic_cc_by_4_0.jsonl` (1000 lignes) | Art Institute of Chicago | CC BY 4.0 pour le champ `description` ; CC0 1.0 pour le reste (titre, etc.) | API `https://api.artic.edu/api/v1/artworks/search`, récoltée le 19/12/2026 (12:24 à 12:30 UTC) ; conditions `https://www.artic.edu/terms` | **« Art Institute of Chicago, CC BY 4.0 »**, avec l'URL `https://www.artic.edu/terms` (ou la page de l'œuvre indiquée dans chaque ligne) |

Chaque ligne garde son `url`, son `institution`, sa `licence` et son `source` d'origine.

**La licence du dépôt ne s'applique pas à ces contenus tiers.** Les contenus tiers ci-dessus gardent leur licence
propre, dite ici ; la licence des contenus originaux du projet est décrite dans `NOTICES.md` de la racine de la branche.

Les autres fichiers du dossier (clés, comptes, rapports, scripts, mesures) sont des contenus originaux du projet
ou des identifiants, sous la règle de `NOTICES.md`.

Les licences vérifiées figurent dans `outils_corpus/licences_verifiees.json` (dans la source).
