# Préparation de l'adjudication des lots de développement (guide v2.1)

`preparer_adjudication.py` calcule le relevé des désaccords (`GUIDE_ADJUDICATION.md`, § 2), fabrique les paquets de l'arbitre
(§ 1, § 3.1, § 4) et la correspondance cachée X/Y (§ 6). **Il ne juge aucune fiche et n'en modifie aucune.**

Langage : Python, bibliothèque standard seulement. Justification : mesure externe sur des fiches JSON, construite comme
`lots/accord/scripts/accord_lots_v21.py`, dont elle réutilise les fonctions sans les modifier (alignement par
(déclencheur, étendue), normalisation de Φ, écart de clé E-3, lanceur du contrôle de conformité).

## Usage

```
export LANG=C.UTF-8 LC_ALL=C.UTF-8
python3 -I preparer_adjudication.py preparer  [--lots-dir LOTS] [--sortie DOSSIER]
python3 -I preparer_adjudication.py controles [--lots-dir LOTS] [--sortie DOSSIER]
python3 -m pytest -q tests/
```

Les lots dont les deux fichiers de fiches (ou la feuille) manquent sont ignorés, et le disent (`RELEVE.md`, `MANIFESTE.json`).
Un lot dont les fichiers existent mais dont les unités diffèrent arrête l'outil (aucun repli silencieux).
L'outil relance `controle_conformite.py` sur chaque fichier de fiches des lots traités.

## La décision de l'orchestrateur sur le § 2 (`ERRATA_GUIDE_V2_1.md`, E-5)

Le § 2 n'envoie à l'arbitre que les unités en désaccord. **Une unité sans désaccord, mais dont l'une des deux fiches est
`non_conforme` ou `indetermine` au contrôle R-F1, va aussi à l'arbitre, avec le motif « conformité ».** Raison : un accord ne
prouve pas la justesse (E-1 : deux fiches peuvent écrire le même Φ, et ce Φ peut être faux). Le relevé marque ce motif à part
(`motif_conformite`, `motif_conformite_seul`), et `RELEVE.md` le compte séparément (« conformité seule »). L'arbitre de phase 1 ne
voit aucun motif (§ 3.1) ; le relevé de phase 2 donne les verdicts R-F1 de X et de Y.

## Les désaccords relevés (§ 2)

Les noms `X` et `Y` sont ceux du tirage (§ 1). L'appariement des constructions se calcule avec la fiche 1 du lot comme fiche A, comme
dans les scripts d'accord.

1. **Constructions.** Appariement un-à-un par (déclencheur, étendue) (`accord_pilote_v2.aligner_v2` : même ensemble de
   déclencheurs, au moins un mot d'étendue commun, maximum de mots communs). Désaccord : une construction sans correspondante
   (`non_appariees`), ou deux constructions correspondantes dont les ensembles de `fonctions` diffèrent (`fonctions_differentes`).
2. **Ambiguïté.** `aucune` contre `intrinseque`.
3. **Lectures.** Le comparateur d'inclusion n'est pas branché. Deux lectures dont le Φ normalisé (sans marque) est identique sont
   équivalentes (`accord_pilote_v2.forme_normale_v2`). Il y a désaccord s'il reste des lectures sans équivalente. Toute paire
   (lecture restante de X, lecture restante de Y) est marquée **à juger**. Si l'un des côtés n'a plus de lecture restante, ses
   lectures sont listées en `sans_candidate` (pas de paire à former ; l'arbitre décide).
4. **Représentabilité.** Les trois classes, comparées pour deux lectures **correspondantes** (de Φ identique). Pour une paire « à
   juger », la différence de classe est notée à titre d'information (`representabilite_differe`), pas comme motif : la
   correspondance n'est pas établie.
5. **Marquage.** Désaccord mineur, compté à part. Sur deux lectures correspondantes, la forme normale **avec marque** diffère.
   Écart avec `accord_pilote_v2` : celui-ci perd la marque d'un élément `type` quand il le convertit en type du référent ; l'outil
   la rejoint au type avant la conversion (guide d'annotation § 5.13 : « avec sa propre marque »). Le champ `vu_par_accord_pilote_v2`
   dit si le script d'accord aurait vu le désaccord ; `RELEVE.md` compte à part ceux qu'il ne verrait pas.

La confiance, le commentaire et les **précisions** ne font pas de désaccord (le § 2 ne les liste pas ; § 4.2 bis : une précision se
juge par son effet sur Φ). Les précisions différentes de deux constructions de mêmes fonctions sont notées en `information`.

### Écart de clé de nom dû au schéma (ERRATA E-3)

Même définition que `accord_lots_v21.py` (`cles_derivees_e3`, `normaliser_e3`) : la clé de la notation contient « , » ou « & »,
le Φ n'est pas identique en brut, et il l'est après retrait des clés dérivées de la notation. L'unité est marquée
(`ecart_cle_E3`), **le désaccord de lecture n'est pas retiré** : l'arbitre en décide. Le relevé de phase 2 le signale. Un contrôle
croise la liste avec `accord_lots_v21.mesurer_e3` (l'outil s'arrête en cas de différence).

## Les sorties

| chemin | contenu |
|---|---|
| `releve/releve_lot_NN.json` | toutes les unités du lot : motifs, détail de chaque désaccord, conformité, tirage, comptes |
| `RELEVE.md` | comptes par lot et par motif, lots ignorés |
| `paquets/lot_NN/phase1/<id>.md` | la feuille de l'unité seule, copie de la section de `feuille_1.md`, sans motif |
| `paquets/lot_NN/index_phase1.md` | les ids des unités à adjuger, dans l'ordre de `sha256("adj-phase1-" + id)` croissant |
| `paquets/lot_NN/phase2/<id>/` | `fiche_X.json`, `fiche_Y.json` (champ `annotateur` : `X` ou `Y`, le reste inchangé), `releve.md` |
| `correspondance_xy.tsv` | **réservée à l'orchestrateur** : id, lot, X, Y (lettres des annotateurs) ; les unités à adjuger seulement |
| `MANIFESTE.json` | commandes, empreintes des entrées, des scripts et du règlement, graine, effectifs |
| `SHA256SUMS.txt` | empreintes de `releve/`, `paquets/`, `RELEVE.md`, `correspondance_xy.tsv`, `MANIFESTE.json` |
| `CONTROLES.md` | écrit par la commande `controles` |

**Tirage X/Y (§ 1).** Si le premier octet de `sha256("xy-" + id)` est pair, la fiche 1 du lot (E, G, I, K, N, P, R, U, W, Y) est
X ; sinon c'est la fiche 2. La graine (les deux préfixes `xy-` et `adj-phase1-`) est dans `MANIFESTE.json`.

Le relevé de phase 2 ne cite jamais une lettre d'annotateur ; pour une unité sans désaccord, il dit que le seul motif d'envoi est la
conformité.

## Les contrôles (`controles`)

1. déterminisme : deux exécutions (PYTHONHASHSEED différents), comparées entre elles et aux sorties publiées ;
2. sommes de `SHA256SUMS.txt` ;
3. anonymat : champ `annotateur` des fiches, mentions « annotateur <lettre> » et « fiche <lettre> », jetons d'une seule majuscule
   dans les relevés et les index ;
4. mots `strate`, `quota`, `F11`, `compilee`, `partielle` dans `paquets/`, avec leur origine : `feuille` (libellé Iconclass), `fiche`
   (texte d'un annotateur, conservé) ou `outil` (anomalie) ;
5. sommes de `annotations_initiales/SHA256SUMS.txt`.

## Limites

- Les fiches sont supposées déjà validées par le schéma et les contrôles croisés (§ 2, § 10 du guide d'annotation). L'outil ne valide
  que ce que `accord_lots_v21.indexer` valide (schéma `2.1`, énumération `ellipse`, identifiants uniques) et la cohérence avec la
  clé des lots et les feuilles.
- L'identité de Φ normalisé n'est pas l'inclusion mutuelle : deux lectures qui disent la même chose avec des Φ différents sont
  « à juger ». Le raffinement de couleurs n'est pas un test complet d'isomorphisme de graphes (limite de `accord_pilote_v2`).
- Des lectures de Φ identique répétées dans une même fiche sont appariées dans l'ordre des lectures.
