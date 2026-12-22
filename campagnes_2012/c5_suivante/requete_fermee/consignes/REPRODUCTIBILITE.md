# Reproductibilité de l'archive « requete_fermee » (campagne c5 suivante)

Archive construite par `outils/archives/archiver_campagne.pl` (commit de la branche de code : voir le manifeste
`CAMPAGNE.json`, champ `protocole` et `moteur`). Contrôlée par `outils/archives/verifier_campagne.pl`.

## Ce que contient cette archive publique

- 14 fichiers en clair (scripts, consignes, journaux, résultats chiffrés, manifestes d'empreintes) ;
- 6 fichiers privés, remplacés par des manifestes d'empreintes `EMPREINTES_PRIVEES_<rôle>.tsv` (chemin, taille,
  SHA-256, rôle, motif) et listés dans `exclus` du manifeste, avec la recette pour les retrouver.

Un fichier est privé s'il contient des textes du corpus (feuilles, entrées, populations, extraits d'annotation, sorties
par texte) ou s'il est une référence adjugée. Le contrôle est fait par chevauchement de 8 mots avec les textes du
corpus, et par motifs d'identifiants de texte (`classement.tsv` du brouillon de session, non publié).

## Ce qui est privé

L'archive complète (sources, sorties par texte, index dérivé d'Iconclass) est `requete_fermee_privee.tar.xz`, hors dépôt, dans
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

- Le manifeste d'exécution de `ra1_E7` enregistre le commit de code 34131652 (moteur) ; l'outil requete_fermee est au
  commit 7a2e984b. Les deux sont déclarés ; le moteur de l'archive est 34131652, celui que le manifeste enregistre.
- Index périmé accepté (OEDIPAMAAS_INDEX_PERIME=accepter) : déclaré dans `moteur`, non corrigé.
