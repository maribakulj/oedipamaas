# Contre-annotation humaine P1 et c5 : dispositif prêt à remettre (préparation du 19/12)

> **LA CONTRE-ANNOTATION HUMAINE N'EST PAS RÉALISÉE.** Rien dans ce dossier n'a été annoté par un humain. Aucune mesure n'existe : la
> justesse des annotations des agents reste **non mesurée** (D-6). Ne citer aucun effectif de ce dossier comme un résultat : ce sont des tailles de plan.
> Spécification : `docs/CONTRE_ANNOTATION_HUMAINE.md` (dépôt). Décision de la propriétaire du 19/12 : « préparer le dispositif de contre-annotation
> humaine en commençant par P1 et c5 » ; les choix provisoires de l'orchestrateur sont au `JOURNAL.md`, non comme décisions de la propriétaire.

## Contenu

| dossier ou fichier | rôle | à remettre à l'annotateur ? |
|---|---|---|
| `consignes/CONSIGNE_P1.md`, `CONSIGNE_C5.md` | cadre de remise (§ 5.0) + consigne gelée des agents reproduite mot pour mot | **oui** |
| `feuilles/p1/`, `feuilles/c5/` | feuilles TSV vides, un fichier par lot (`cœur` = 10 %, `extension` = jusqu'à 15 %) | **oui**, lot par lot |
| `pilote/P1_pilote.tsv`, `C5_pilote.tsv` | pilote de 10 éléments, hors échantillon | **oui**, en premier |
| `cle/` | clés de tirage, clés du pilote, éléments en attente de texte | **jamais** |
| `population/` | populations gelées (`id, statut, étiquette finale, strates, grappe`), contenus, empreintes | non |
| `tirage/` | effectifs, poids, équilibrage, journaux de tirage et de remise, charge, contrôle | non |
| `scripts/` | `lancer.sh` (refait tout), 01 à 08, `test_cah.py` | non |
| `JOURNAL.md` | décisions, choix de mise en œuvre, écarts (ajout seulement) | non |
| `SHA256SUMS` | somme de contrôle de chaque fichier | non |

**Refaire tout depuis les sources :** `sh scripts/lancer.sh [SRC [OUT]]` (défaut : `…/sources_1412/` et ce dossier). Déterministe : deux exécutions donnent les mêmes
octets. **Tests :** `python3 -m pytest -q scripts/test_cah.py` (reproductibilité, emboîtement, colonnes interdites, comptes, allocation, retest, pilote, charge,
réception, dispositif A). **Contrôle seul :** `python3 -I scripts/06_controle.py .` ; à la réception d'une feuille remplie :
`python3 -I scripts/06_controle.py . --rempli P1 gabarit.tsv rempli.tsv`. **Feuilles de H2 (dispositif A), après retour de H1 :**
`python3 -I scripts/08_feuilles_h2.py . P1 DEST h1_lot*.tsv`.

## Effectifs réels et poids (recalculés par `scripts/02_tirage.py` ; détail dans `tirage/*_effectifs.tsv`)

| campagne | N | accords | adjudiqués | n à 10 % (adjudiqués) | n à 15 % (adjudiqués) | poids d'un accord à 10 % / 15 % | poids d'un adjudiqué à 10 % / 15 % |
|---|---|---|---|---|---|---|---|
| P1 | 915 | 823 | 92 | 92 (23) | 138 (35) | 11,93 / 7,99 | 4,00 / 2,63 |
| c5 (plancher de 40) | 200 | 194 | 6 | 40 (6) | 40 (6) | 5,71 / 5,71 | 1,00 / 1,00 |

Les 4 cellules de P1 (accord × oui, accord × non+indécidable, adjudiqué × oui, adjudiqué × non) et les 8 cellules de c5 sont dans les tableaux. Avec le plancher, c5 à 10 % et à 15 %
est le même échantillon de 40 (l'extension est vide) ; sans plancher, ce serait 20 et 30 (non tirés). Les 6 adjudiqués de c5 sont tous retenus (plafond du § 2.3). Les poids par
cellule (N_h / n_h) sont dans `tirage/*_effectifs.tsv`, avec le poids moyen 1/π de la formule et de la simulation (point ouvert CAH.Q14, `JOURNAL.md` entrée 2, point 1).

**Remise :** P1 cœur = 92 éléments + 10 doublons de retest en 2 lots de 51 ; extension = 46 + 5 doublons en 2 lots (26, 25) ; pilote 10. c5 cœur = 40 + 3 doublons en 2 lots (22, 21 lignes
réservées) ; pilote 10. Les lots sont de tailles égales à un élément près et inférieures aux plafonds du § 6 (60 pour P1, 25 pour c5).

## Charge humaine (formule du § 7 avec les effectifs réels ; `tirage/charge_p1_c5.md`)

Premier lecteur seul, central (bas–haut), coûts fixes exclus : P1 1,4 h (0,9–2,8) à 10 % et 2,1 h (1,4–4,1) à 15 % ; c5 2,4 h (1,6–4,0) avec le plancher de 40 (1,2 h à 20 et 1,8 h à 30 sans plancher).
Totaux P1 + c5 avec 4 h de coûts fixes par annotateur (2 h de prise en main + 1 h par consigne × 2 ; le § 7.1 en compte 9 pour 7 consignes) :

| dispositif | 10 % | 15 % | avec 9 h de coûts fixes par annotateur, 10 % / 15 % |
|---|---|---|---|
| C, un humain seul | 7,8 h (6,5–10,8) | 8,5 h (7,0–12,1) | 12,8 / 13,5 h |
| **A, humain + second lecteur ciblé** | **13,4 h (11,6–17,6)** | **14,3 h (12,2–19,5)** | 23,4 / 24,3 h |
| B, deux humains + discussion | 19,0 h (15,3–27,6) | 21,0 h (16,6–31,6) | 29,0 / 31,0 h |

Estimation de plan, non mesurée : les temps unitaires sont des hypothèses du § 7.1 ; le pilote les remplacera. Hors formule : le test-retest ajoute 0,23 h (P1, 15 doublons) et 0,18 h (c5, 3 doublons) au premier lecteur (central ; le pilote est déjà dans les coûts fixes du § 7.1).
La remarque rendue obligatoire pour `indecidable`, un doute et une gêne peut allonger le temps de P1 au-delà de 0,75 min.

## Ce qui manque ou reste ouvert avant la remise

1. **Textes manquants (c5 en).** 70 éléments en de la population c5 n'ont pas de texte dans la copie locale (positifs et négatifs ; la feuille `en.json` a été retenue hors branche) ;
   12 d'entre eux sont tirés (`cle/c5_attente_texte.tsv` : `id_feuille` réservé, cellule, lot). Aucun texte n'a été inventé ni reconstitué. **Sans eux, c5 en ne peut pas être contre-annoté** et les lots c5
   ne comptent aujourd'hui que 28 lignes + 3 doublons au lieu de 40 + 3. Les ajouter plus tard se fait sans changer l'échantillon ni les identifiants (les lignes se complètent dans les lots).
2. **Textes manquants (P1).** 11 éléments en accord complet n'ont pas de contenu dans la copie locale (`lot_04` série A et `lot_01` série B absents) ; 1 est tiré (`HP1-0124`, `cle/p1_attente_texte.tsv`).
3. **Variables d'équilibrage absentes des sources :** les 11 strates d'origine de P1, la source (DBnary, WOLF) et la polysémie du pivot. Seules la catégorie (P1) et le genre / la division du code (c5) sont contrôlées.
4. **Point ouvert CAH.Q14** : π est approchée (formule) ; une simulation sur 2 000 graines est fournie. Quelle probabilité sert aux poids reste à décider.
5. **Calendrier du test-retest** : livrer le dernier lot de chaque groupe au moins 7 jours après les lots précédents (§ 3.2) ; l'orchestrateur tient le calendrier.
6. **Outil de recherche Iconclass (§ 5.5)** : non fourni, non autorisé par la consigne c5 (le protocole gelé n'en prévoit pas). À décider.
7. **Consigne** : la justification d'une ligne, obligatoire pour les agents, devient `remarque` (obligatoire seulement pour `indecidable`, un doute, une gêne). La marque de spécificité de c5 n'est pas demandée. À valider.
8. **Format TSV** : à ouvrir sans traitement des guillemets (certaines gloses en contiennent) ; sinon utiliser un tableur configuré en texte pour toutes les colonnes.

## Ce que la propriétaire doit décider (rien n'est tranché ici)

- **CAH.Q1, qui annote ?** (a) la propriétaire (aveugle incomplet : elle connaît les chiffres attendus), (b) un ou deux annotateurs externes compétents (bilingue fr/en ; P1 lexicale ;
  c5 histoire de l'art et Iconclass), (c) un externe en H1 et la propriétaire en arbitre de dernier recours, (d) un humain par famille de compétence (lexicale pour P1, iconographique pour c5).
- **CAH.Q2, combien d'humains ?** A (H1 + second lecteur ciblé ; choix provisoire de l'orchestrateur, biais vers les agents déclaré au § 3.2), B (deux humains indépendants), C (un seul, premier passage).
  Les feuilles sont les mêmes pour H1 dans les trois cas ; seul H2 diffère (script 08 pour A).
- **CAH.Q4, rémunération et conditions :** bénévolat, forfait, convention ; **licence des textes** donnés à un tiers (descriptions de c5 : notices et cartels à vérifier avant la remise), confidentialité,
  statut des feuilles (données du projet), codes H1/H2/H3 jamais de noms.
- **CAH.Q10, que faire d'un taux d'erreur élevé ?** Fixer **avant** de voir les chiffres un seuil qui déclenche une réannotation ou une révision de la consigne (par exemple sur la borne haute de l'erreur sur les
  accords). Ce dossier ne propose pas de valeur.
- Également ouverts : **CAH.Q3** (fraction et plancher : 10 %, 15 %, plancher de 40 pour c5, ou couverture totale de c5 = 200 éléments, soit 12,0 h pour un lecteur à 3 min) ; **CAH.Q5** (outil : TSV retenu provisoirement) ;
  **CAH.Q7** (ordre : P1 et c5 d'abord, décision du 19/12) ; **CAH.Q13** (cas H1 = agents ≠ H2 : troisième lecteur à l'aveugle, ou étiquette des agents, ou H2) ; **CAH.Q14** (unité du tirage à deux degrés).
  Q6, Q8, Q9 et Q12 ne concernent pas P1 et c5.

## Garanties et limites

- Aucune feuille ne porte de colonne interdite (§ 6) ; les colonnes sont exactement celles de la liste blanche (écarts à l'annexe A au `JOURNAL.md` entrée 2, point 10) ; la clé est dans `cle/`,
  séparée ; `tirage/controle.md` donne les 8 contrôles du § 2.6 (0 échec).
- L'humain voit la catégorie du lemme (P1) et la langue du texte (c5), qui font partie de la question ; il ne voit ni statut, ni étiquette, ni motif, ni justification d'agent, ni strate, ni source, ni poids.
- Ce dossier ne mesure ni le rappel, ni la qualité de K, ni la fidélité de la compilation (§ 0). La population est celle des campagnes du 14/12, pas celle du moteur.
- Les sources sont des copies locales de la branche `donnees/banc-graphes` ; aucune annotation ni adjudication source n'a été modifiée.
