# Reproductibilité : archive `cah_v2`

Archive publique de la campagne « contre-annotation humaine P1 et c5, version 2 » (dispositif du 20/12/2026, aucune annotation
humaine réalisée). Vérifiée par `outils/archives/verifier_campagne.pl` ; l'empreinte du manifeste `CAMPAGNE.json` est donnée dans le
message du commit qui l'archive.

## Source et régénération
- Source : copie de lecture seule du dossier de travail de la campagne ; aucune source modifiée.
- Description de l'archive : `campagnes_2012/descriptions/cah_v2.pl` ; classement fichier à fichier : `campagnes_2012/descriptions/classement_cah_v2.tsv`.
- Régénération : `swipl outils/archives/archiver_campagne.pl -- campagnes_2012/descriptions/cah_v2.pl RACINE campagnes_2012/cah_v2`,
  où RACINE est une copie de la source incluant les fichiers privés (ils sont empreintés, jamais recopiés) ; puis
  `swipl outils/archives/verifier_campagne.pl -- campagnes_2012/cah_v2`.
- Moteur : commit 853b607a. Protocole : `campagnes_2012/protocoles/PROTOCOLE_ANALYSE_CAH_V2.md` (commit b0ec0b37).

## Ce qui est publié
- 44 fichiers publics (consignes, documents, tirage, scripts sauf `test_cah_v2.py`).
- 25 fichiers privés, décrits par leur SHA-256, leur taille et leur motif dans `exclus` (CAMPAGNE.json) et dans les manifestes
  `EMPREINTES_PRIVEES_<rôle>.tsv` (un par rôle concerné). Archive privée : `/mnt/project-files/archives_2012/cah_v2_privee.tar.xz`
  (SHA-256 7536df1557bf41cd0546ff39d5b4180c69946e7de42b3647ce595453ab389f6f), membre `cah_v2/<chemin>`.
- Motifs : « étiquettes et jugements » (clés, étiquettes finales, poids par élément, test contenant un identifiant réel) ; « licence »
  (textes du corpus, lemmes et gloses de DBnary et WOLF, textes de c5 dont la licence n'est pas décidée).
- Rôles sans objet : `annotations`, `resultats_bruts`, `mesures` (rien n'a été annoté ni mesuré, LISEZMOI.md).
- Ressources : les versions sont décrites par l'empreinte SHA-256 de leur manifeste de version (Iconclass, WordNet 3.0, WOLF, DBnary) ; les ressources tierces ne sont pas archivées.

## Écarts et points ouverts
- Licence des contenus originaux de `campagnes_2012/` : non décidée (les notices ne couvrent que `campagnes/`, CC0 du 16/12).
  Déclarée « non_decidee » : aucune licence n'est accordée par cette archive.
- Liste d'empreintes interdites du § 5 non fournie : le contrôle de cloisonnement est par chemin seul (déclaré dans le manifeste).
- Les documents du projet (LISEZMOI, PROTOCOLE_ANALYSE, CONDITIONS_ANNOTATEUR, SHA256SUMS) sont dans le rôle `consignes`,
  faute de rôle dédié dans l'archiveur.
- JOURNAL.md et population/empreintes.json sont privés (motif « étiquettes et jugements ») : ils citent l'identifiant d'un élément
  avec son étiquette (règle 3 de la délégation, « doute -> privé »). Ce choix retire ces deux fichiers du public ; à confirmer par la propriétaire.
