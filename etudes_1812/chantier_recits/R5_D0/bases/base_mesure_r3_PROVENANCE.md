# Provenance de la base_mesure_r3

- Code : commit 16e54e63e5e9a9a5ded9e12fd32c8f1044573f44 (main), worktree détaché /home/user/oedipamaas-r3-wt (aucune branche créée, aucun commit).
- Date de la reconstruction finale : 2026-12-18 (début 00:33:47, fin 00:48:28 UTC).
- Premier passage (superseded, sans liens .pl) : journal conservé dans /home/user/scratch/data-operator_r3_base/reconstruction.premier_passage_sans_pl.log ; ses empreintes d'entrée divergeaient de la base (iconclass.pl et wordnet.pl hachés sur le .qlf). Refait après ajout des liens .pl.

## Liens (cibles : /home/user/donnees/base/)
- iconclass.qlf, wordnet.qlf, ressources.qlf
- manifeste-iconclass.json, manifeste-wordnet.json, manifeste-ressources.json
- iconclass.pl, wordnet.pl, ressources.pl (le chargeur hache le .pl quand il existe)
Aucune écriture dans /home/user/donnees/base/.

## Registre des défauts
- Source : /home/user/donnees/registre_ressources/registre.jsonl, VERSION 1.0.1, sha256 93b9758498108cdf5bf1b512a5bfb2aed85806e187df6d9743747e92f43f1d0d.
- Commande : cd /home/user/oedipamaas-r3-wt && LANG=C.UTF-8 LC_ALL=C.UTF-8 swipl outils/requetes/defauts_ressource.pl /home/user/donnees/registre_ressources/registre.jsonl /home/user/donnees/base_mesure_r3
- Bilan : 139 entrées, 117 défauts établis, 2 écartés, exclus par catégorie [ambiguite_du_referentiel-3, anomalie_suspectee-17, divergence_semantique-1].
- Premier essai sans LANG UTF-8 : avertissements d'encodage, fichier réécrit ensuite avec l'encodage UTF-8.

## Reconstruction (version finale)
- Commande : cd /home/user/oedipamaas-r3-wt && env -u OEDIPAMAAS_BASE -u OEDIPAMAAS_NECESSAIRE_PALIERS LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c 'ulimit -v 7300000; swipl outils/base/reconstruire_chaine.pl /home/user/donnees/base_mesure_r3 --tout --analyses=/home/user/donnees/base/libelles_lus.pl'
- Journal : /home/user/scratch/data-operator_r3_base/reconstruction.log (rc=0).
- Analyseur : stanza (identique à celui enregistré dans la base) ; analyses réemployées : 69 509 (en) et 69 587 (fr), 0 texte analysé.
- Durées : libelles_lus 69 s ; definitions_index 601 s ; requetes_index 197 s. Total de l'ordre de 15 min pour l'ensemble de la session.

## Contrôle
- Commande : swipl outils/base/reconstruire_chaine.pl /home/user/donnees/base_mesure_r3 --controle (LANG=C.UTF-8 LC_ALL=C.UTF-8)
- Sortie : « chaîne à jour : /home/user/donnees/base_mesure_r3 », code 0. Journal : /home/user/scratch/data-operator_r3_base/controle.log.

## sha256 des fichiers produits
- libelles_lus.pl         da4e5bd926d3445170e289a6eefaf4a7df224d54336b798700f9d093d6bb4935
- definitions_index.pl    84e335dfd3ab1387046d89339250a56d54767d1fcc3acabbf55ba0101561b369
- requetes_index.pl       8cde07e3dfbe5c545d6d954e99832749b8c4a1ff308edffcaa1e5e8c8bbc48dc
- defauts_ressource.pl    dfe0fb6b76f9778322bab61b72a70b0de43c0ce3e84cf28521070a93a42784a5
- libelles_lus.code.empreinte      676e9d3b77205c358f803c404d81822826e85b07b21a45bc66501326537d9fe0
- definitions_index.code.empreinte 9ce8a1975f6329578773b1db45b59c83818a3a9a6f9d0d1651be139d70b5c22e
- requetes_index.code.empreinte    28fd274910a22467a37eb212eb4069adec251f553c80924fc9feb70a9b0e5bb6

## Comparaison avec la base
- libelles_lus.pl : identique octet à octet à /home/user/donnees/base/libelles_lus.pl.
- definitions_index.pl : identique à la base (entrées d'empreinte identiques).
- requetes_index.pl : différent de la base, attendu (correction C14 via defauts_ressource.pl ajoutée ; entrée supplémentaire 'defauts_ressource.pl' dans l'empreinte).
