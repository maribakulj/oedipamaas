# Conservation des fichiers de campagne du 07 au 15/12 : bilan, causes, reconstruction

Ce document répond à la demande de la propriétaire du 16/12 : « un bilan précis des fichiers perdus, des causes de
cette perte et des possibilités de reconstruction ».

Il corrige le constat D-10 du bilan (`docs/BILAN_NOYAU_0_4.md`) et le § 1.2 de `docs/CONTRE_ANNOTATION_HUMAINE.md`.
Ces deux textes tenaient pour perdues les listes de population des campagnes du 14/12. Ils restent tels quels : ce
document les corrige, sans les effacer.

## 1. Constat : aucun fichier n'est perdu

| | fichiers | taille |
|---|---|---|
| Fichiers de campagne inventoriés sous `/home/user/donnees/` (conteneur de la session d'orchestration) | 12 389 | 1,997 Go |
| — déjà présents sur la branche `donnees/banc-graphes` (même contenu, comparé par blob git) | 200 | — |
| — **absents de la branche**, donc présents dans un seul conteneur éphémère | **12 189** | **1,952 Go** |

Ce que D-10 et CAH § 1.2 tenaient pour perdu est présent, avec ses sommes de contrôle :

| campagne | contenu retrouvé | emplacement (sous `/home/user/donnees/`) |
|---|---|---|
| P1, P2a, P2b (alignements de K, gelés) | listes finales, annotations, adjudications | `etudes/lexicalisation_fr_1412/` (`*_gel/p*_final.json`) |
| c5, précision du codage libre | population (`population.jsonl`, `population_effectifs.json`), tirage (`tirage.json`, graine 20261214), clé, manifeste, annotations, adjudication | `bancs_phase1/v3/precision_codage_libre/` |
| X7.1 (développement) | feuilles, annotations, adjudication, analyse | `bancs_phase1/v3/diagnostic_x71_dev/` |
| G0 (critère iconographique) | population, annotations, adjudications, scripts | `etudes/critere_iconographique_1412/` |
| Banc de compilation, vague 0 et partition de développement | `echantillon.tsv`, lots, accords, arbitrages avec leurs sceaux de lecture première, second arbitre | `banc_compilation/developpement/` |
| M1 (c), préférence | jeux adjugés fr et en | `bancs_phase1/v3/mesure_preference_c5f8ca7/m1c/` |
| Mesures NOYAU 0.4, décision Q1, chantier A | résultats bruts, journaux, scripts | `bancs_phase1/v3/mesure_noyau04_*`, `decision_q1_exhaustivite`, `etudes/compilation_A_1412/` |

## 2. Causes

1. **Les fichiers n'ont jamais été poussés.** Ils ont été produits dans le conteneur de la session d'orchestration, sous
   `/home/user/donnees/`. Ce dossier est hors de tout dépôt git. La règle du dépôt (« les données vont sous
   `/home/user/donnees/` et sur la branche orpheline `donnees/banc-graphes` ») a été appliquée pour la première moitié
   seulement : pour ces campagnes, l'écriture sur la branche n'a pas eu lieu.
2. **Les sessions ne partagent pas de disque.** Chaque session cloud a son propre conteneur. Le constat D-10 a été écrit
   dans un autre conteneur, d'après la branche de données et `/home/user/donnees/` local, qui y était vide. Le constat
   était exact pour ce conteneur ; il était faux pour le projet.
3. **Aucune règle ne déclarait une campagne inachevée tant qu'elle n'était pas archivée.** Une campagne passait pour
   finie dès ses résultats écrits. `docs/ARCHIVAGE_CAMPAGNES.md` § 1 corrige ce point : une campagne n'est terminée
   qu'une fois archivée sur la branche de données et vérifiée.

**Risque couru.** Un conteneur est réclamé après inactivité. Jusqu'à ce sauvetage, la fin de la session aurait perdu
définitivement ces 1,95 Go. Parmi eux, les populations nécessaires à F-21 (b) et toute la preuve des adjudications.

## 3. Intégrité des fichiers retrouvés

Les 66 fichiers `SHA256SUMS*` d'origine ont été vérifiés : 9 523 lignes sont conformes. 16 fichiers présentaient des
écarts. Un nouvel examen montre qu'**aucun ne révèle une altération** :

| écarts | cause | vérification |
|---|---|---|
| 11 `lots/accord/{combine,lot_01..10}/SHA256SUMS.txt`, et `pilote/accord_v2/SHA256SUMS.txt` | Le chemin `scripts/accord_lots_v21.py` (ou `accord_pilote_v2.py`) est relatif au dossier parent, et non au dossier du fichier de sommes. | Vérifiés depuis le dossier parent : `scripts/accord_lots_v21.py: OK`, `scripts/accord_pilote_v2.py: OK`. Les scripts sont présents et intacts. |
| `adjudication/f5a_p1/SHA256SUMS`, `pilote/annotations_initiales/SHA256SUMS.txt` | Le fichier de sommes contient sa propre ligne. Elle ne peut pas être juste. | Toutes les autres lignes sont conformes. |
| `decision_q1_exhaustivite/SHA256SUMS.txt` | Il cite un chemin absolu, `/home/user/donnees/base/requetes_index.pl`. Cet index a été reconstruit depuis. | Écart attendu. L'empreinte d'origine reste la trace de l'index mesuré. Les fichiers propres à la campagne sont conformes. |
| `critere_iconographique_1412/g0/SHA256SUMS.avant_correction.txt` | Il enregistre volontairement l'empreinte du script `23_g0_comparaison_x71.py` **avant** sa correction documentée. Cette version n'existe plus. | Écart attendu, par construction. Le script corrigé est présent et vérifié par le `SHA256SUMS` courant. |

Les fichiers de sommes d'origine sont gardés tels quels dans l'archive, écarts compris.

## 4. Reconstruction : par sauvetage, non par recalcul

Rien n'est à reconstruire par un nouveau calcul. Les fichiers sont copiés sur la branche de données, sous
`campagnes/`, chemins relatifs à `donnees/` conservés :
- les fichiers de 2 Mo au plus sont copiés en clair ;
- les fichiers plus gros sont rangés dans des archives `tar.xz` déterministes ;
- l'archive contient `MANIFESTE.tsv` (chemin, taille, empreinte d'origine, forme, rôle), `EXCLUSIONS.tsv`,
  `SHA256SUMS`, `VERIFICATION.txt` et `LISEZMOI.md`.

**Exclusions** (dépôt public). Elles sont listées dans `EXCLUSIONS.tsv`, avec l'empreinte et la source ou la recette
de régénération de chaque fichier :
- les articles tiers en PDF ;
- les copies de ressources tierces (DBnary, WOLF, WoNeF, AAT, Garnier, listes Joconde, corpus) et leurs tables
  dérivées complètes ;
- les entrées régénérables (`iconclass.pl`, `libelles_lus.pl`), les index et les caches.

**Cloisonnement.** Aucun fichier de qualification ni de jeu scellé ne figure dans l'inventaire : aucun chemin ne
contient `banc_scelle`, `banc_qualif`, `reference_autorisee`, `qualification_independante` ou `oedipamaas-qualif-wt`.
Les sceaux de l'adjudication de développement sont archivés : ce sont les empreintes des lectures premières
(`SCELLE_PREMIERE.sha256`), qui prouvent F-22.

**Limites déclarées.**
- Les sessions qui ont produit ces fichiers ne sont pas rejouées. Leur archivage n'en certifie pas le contenu
  scientifique : il le conserve.
- Les recettes de régénération de `iconclass.pl` et `libelles_lus.pl` (copies du 15/12 de la base) restent à écrire.
- Le rattachement au commit exact du moteur se fait campagne par campagne, par le `CAMPAGNE.json` de
  `docs/ARCHIVAGE_CAMPAGNES.md`.

## 5. Conséquences

- **CAH.Q9.** On peut contre-annoter les campagnes passées sur leurs populations d'origine
  (`docs/BILAN_QUESTIONS_OUVERTES_1612.md`, C12). Les effectifs de CAH, dits « à recalculer », se recalculent sur ces
  fichiers.
- **Bilan D-10.** La phrase « fichiers perdus » est corrigée par renvoi à ce document. Elle n'est pas effacée.
- **Toute nouvelle campagne** suit `docs/ARCHIVAGE_CAMPAGNES.md`. Elle n'est terminée qu'archivée et vérifiée.
