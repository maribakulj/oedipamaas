# Reproductibilité de l'archive « r_b » (campagne c5 suivante)

Archive construite par `outils/archives/archiver_campagne.pl` (commit de la branche de code : voir le manifeste
`CAMPAGNE.json`, champ `protocole` et `moteur`). Contrôlée par `outils/archives/verifier_campagne.pl`.

## Ce que contient cette archive publique

- 31 fichiers en clair (scripts, consignes, journaux, résultats chiffrés, manifestes d'empreintes) ;
- 39 fichiers privés, remplacés par des manifestes d'empreintes `EMPREINTES_PRIVEES_<rôle>.tsv` (chemin, taille,
  SHA-256, rôle, motif) et listés dans `exclus` du manifeste, avec la recette pour les retrouver.

Un fichier est privé s'il contient des textes du corpus (feuilles, entrées, populations, extraits d'annotation, sorties
par texte) ou s'il est une référence adjugée. Le contrôle est fait par chevauchement de 8 mots avec les textes du
corpus, et par motifs d'identifiants de texte (`classement.tsv` du brouillon de session, non publié).

## Ce qui est privé

L'archive complète (sources, sorties par texte, index dérivé d'Iconclass) est `r_b_privee.tar.xz`, hors dépôt, dans
`/mnt/project-files/archives_2012/`. Son empreinte figure dans `SHA256SUMS` de ce dossier et dans le manifeste (`exclus`).

## Licences

Les contenus originaux de la campagne sont versés sous CC0 1.0 (décision du 16/12, `NOTICES.md` de cette branche).
Les fichiers privés ont la licence « non_decidee » dans l'archive privée. Aucune ressource tierce n'est archivée : les
ressources sont déclarées avec leur empreinte et leur recette (`ressources` du manifeste).

## Limites

- Cette archive garantit l'intégrité et la reproductibilité de la constitution des fichiers. Elle ne certifie ni les
  mesures ni les conclusions qu'elles portent.
- Les variables du moteur déclarées sont celles qui figurent dans les manifestes d'exécution ; les autres réglages
  éventuels ne sont pas garantis complets.

## Points à trancher (signalés, non résolus ici)

- Le LISEZMOI de r_b et celui de mesure_e7 déclarent « conservation privée » : ils sont privés ici.
- L'index de recherche Iconclass est privé par précaution (licence de l'ensemble à confirmer) ; sa recette est
  `python3 -I outils/chercher_iconclass.py construire`.
- Le manifeste de mesure_e7 enregistre un commit de requete_fermee (7a2e984b) différent du moteur E7 (853b607a) ; les
  deux sont décrits dans `requete_fermee` et ici.
