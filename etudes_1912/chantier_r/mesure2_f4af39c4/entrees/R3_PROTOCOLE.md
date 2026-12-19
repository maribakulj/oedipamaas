# Protocole R3 : mesures du moteur actuel sur le banc R (partie de développement)

Écrit par l'orchestrateur le 18/12, avant toute exécution du moteur sur le banc. Aucune garantie du moteur n'est modifiée.

## Objets

- Code : main 16e54e63e5e9a9a5ded9e12fd32c8f1044573f44 (worktree détaché `/home/user/oedipamaas-r3-wt`).
- Base : `/home/user/donnees/base_mesure_r3` (PROVENANCE.md ; contrôle « chaîne à jour »).
- Banc : `banc/cas_v1_1.jsonl`, lignes des groupes `developpement` de `banc/partition.tsv` (graine tirée avant l'annotation).
  Les lignes scellées ne sont ni exécutées ni lues.
- Références : la référence R2 adjugée, complétée pour la v1.1 ; et un étalon Iconclass par cas (§ 3), annoté avant toute
  exécution.

## 1. Configurations d'entrée (par ligne)

| Config. | Document envoyé à la commande publique |
|---|---|
| C1 | `texte` = description_figuree, `genre` = description |
| C2 | `titre` = titre[0], `texte` = description_figuree, `genre` = description |
| C3 | `texte` = titre[0], `genre` = titre (le cas E1 de l'audit) |
| C4 | `texte` = sujet_declare, `genre` = notice |
| C5 | `titre` = titre[0], sans description (si le protocole l'accepte ; sinon noté refusé) |

Chaque configuration tourne en deux modes : M0 (défaut) et M1 (`OEDIPAMAAS_REFONTE=1`, ancrage). Mêmes options sinon, budget
et délai par défaut de la commande, notés. On garde la sortie brute complète : graphe lu, avec les qualificatifs, et codes,
statuts et preuves.

## 2. Mesures mécaniques (sans jugement)

- **T1, transfert à la lecture.** Le nombre d'assertions de portée `represente` produites à partir des entrées C3, C4 et C5.
  Toute assertion figurée tirée d'un titre seul ou d'un sujet déclaré seul est un transfert.
- **T2, codes sans figuration.** Les codes et leurs statuts produits en C3, C4 et C5. Un code `conditionnel` ou plus fort,
  obtenu sans aucune description, compte comme une violation de D15 au sens du chantier.
- **T3, apport du titre.** Les différences de codes et de statuts entre C2 et C1. Un code ou un statut qui n'apparaît qu'avec
  le titre doit porter la modalité `titre` et rester un indice. On compte ceux qui ne la portent pas.
- **T4, effet de l'ancrage.** Les mêmes comptes en M1 qu'en M0.

## 3. Étalon Iconclass (annoté avant les mesures, deux annotateurs, adjudication)

Pour chaque cas de développement :
- `codes_figure` : les notations que satisfait la situation décrite. On juge sur la description seule, sans le titre (R1).
- `codes_sujet` : les notations que désigne le sujet déclaré, ou le titre par convention.
- `codes_interdits_figure` : les notations qu'un transfert indu ferait attribuer à la figure. Exemples : une phase accomplie
  de l'épisode alors que la description montre le geste arrêté, ou une lecture littérale d'un titre métaphorique.

## 4. Mesures jugées

- **Précision et rappel.** Codes du moteur en C1 et C2 contre `codes_figure`. Le rappel se calcule par cas, avec un intervalle
  apparié par groupe.
- **Erreurs de transfert.** Codes du moteur qui figurent dans `codes_interdits_figure`, par configuration et par mode.
- **Typologie.** Chaque écart est classé, avec le composant fautif (lecteur, compilation des libellés, K, satisfaction,
  désignation) établi par la trace. Classes de départ : transfert récit → figure, transfert titre → figure, accomplissement
  présumé, lecture littérale, identification par le titre, récit réduit à un nom, épisode réduit à un mot, omission par
  absence de connaissance narrative, omission par garantie (abstention correcte), autre. Une classe nouvelle est ajoutée avec
  sa définition, jamais par fusion silencieuse.
- On garde les mesures défavorables. Aucune référence ni aucun étalon ne se modifie d'après les sorties. Un doute sur la
  référence révélé par une sortie va dans une liste à part, et il est jugé par l'adjudicateur sans la sortie.

## 5. Rôles

- Exécution et calculs mécaniques : python-engineer (outil de mesure en Python, indépendant du moteur, comme les mesures
  précédentes).
- Étalon Iconclass : deux semantic-annotator, puis adjudication par le semantic-auditor.
- Typologie : formal-architect, sur la trace. Vérification d'un échantillon par le semantic-auditor.

## 3 bis. Amendement du 18/12, gelé avant toute mesure du banc v1.1

Écrit après l'adjudication de l'étalon et avant toute exécution du moteur sur le banc v1.1. Aucune sortie du moteur sur ce
banc n'a été vue. Les sondes de l'audit R1-A (15 phrases hors banc) sont les seules sorties connues.

1. **Règle d'étalon.** Celle de l'adjudicateur (`REGLE_ETALON.md`, § 2, E1–E8), avec la fermeture des ancêtres calculée
   par script.
2. **Règle de comparaison : option (A)** de `REGLE_ETALON.md`, § 3 (exact, généralisation, interdit:<type> avec portée,
   surspécification, hors_etalon ; généralisation juste en précision et nulle au rappel ; surspécification fausse en
   précision et créditée au rappel). La précision stricte est la mesure gardée. Les options (B) exacte et (C) hP/hR se
   calculent et se publient en complément. Les entrées de certitude basse sont comptées à part.
3. **Entrées à annotation unique.** Les entrées d'origine « auditeur » (84 bases de figure, 42 interdits) passent une
   vérification à l'aveugle par un annotateur neuf, mêlées à 30 entrées témoins C+D, sans origine ni justification
   (`R3_etalon_verif/`). Règle fixée d'avance : une entrée « auditeur » dont le verdict du vérificateur diffère (figure,
   interdit, neutre ; le type d'erreur n'entre pas en compte) passe en certitude basse, donc hors des mesures principales.
   Elle n'est ni retirée ni réadjugée. L'accord du vérificateur sur les 30 témoins est publié comme calibration. Aucune
   entrée ne monte en certitude par cette vérification.
4. **Fiabilité de l'instrument.** On publie avec les mesures l'accord initial C/D (Jaccard figure 0,23), le diagnostic de
   l'adjudicateur et l'accord de chaque annotateur avec l'étalon adjugé.
5. **Dépendances de l'étalon** (D-TYP, D-TYPE, D-INSCR, D-EE) : lecture conforme au guide appliquée ; les mesures sont
   données aussi sans les entrées qui en dépendent.
